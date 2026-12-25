#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp rapports/zenodo-22832796/lance_run.sh sd-92569:work/z22832796/
#   bash bin/lance_detache.sh work/z22832796 lance_run.sh run_total.log
# pkg/ reste intact (c'est le livré, avec output/ de référence). run/ est une copie où output/figures/model/ est retiré :
# aucune sortie livrée de la piste E n'est relue. Dans l'ordre du README (étapes 3-4 de « Instructions to replicators », telles
# que run_all.do les lance pour la piste E) : Pkg.instantiate, StaticModelGraphs.jl, StaticModelOutputByM.jl, CareerDynamicsModel.jl.
# Conteneur : sans réseau, sans capacité, racine en lecture seule, seul le dossier de la copie monté en écriture ;
# dépôt Julia inscriptible /tmp/depot en tête, dépôt de l'image /opt/depot (lecture seule) ensuite.
cd ~/work/z22832796 || exit 1
echo "DEBUT $(date -u +%Y-%m-%dT%H:%M:%SZ)"
rm -rf run && mkdir run
cp -a pkg/replication_package/. run/
rm -rf run/output/figures/model
P="podman run --rm --network none --cap-drop all --security-opt no-new-privileges --read-only --tmpfs /tmp:size=4g"
E="-e HOME=/tmp -e JULIA_DEPOT_PATH=/tmp/depot:/opt/depot -e GKSwstype=100 -e LC_ALL=C.UTF-8"
J="julia --project=/work/code/model"
t0=$(date +%s)
echo "=== instantiate début : $(date -u +%Y-%m-%dT%H:%M:%SZ)"
$P -v "$PWD/run:/work:rw" -w /work $E localhost/replab-joblevels $J -e 'using Pkg; Pkg.instantiate()' > run_inst.stdout 2> run_inst.stderr
echo "=== instantiate code : $? ; durée (s) : $(( $(date +%s) - t0 ))"
tail -n 5 run_inst.stderr
for s in StaticModelGraphs StaticModelOutputByM CareerDynamicsModel; do
  t0=$(date +%s)
  echo "=== $s début : $(date -u +%Y-%m-%dT%H:%M:%SZ)"
  $P -v "$PWD/run:/work:rw" -w /work $E localhost/replab-joblevels timeout 20000 $J /work/code/model/$s.jl > run_$s.stdout 2> run_$s.stderr
  echo "=== $s code : $? ; durée (s) : $(( $(date +%s) - t0 ))"
  tail -n 5 run_$s.stderr
done
echo "FIN $(date -u +%Y-%m-%dT%H:%M:%SZ)"
