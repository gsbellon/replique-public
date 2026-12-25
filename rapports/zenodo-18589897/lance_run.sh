#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp rapports/zenodo-18589897/lance_run.sh rapports/zenodo-18589897/fabrique_sous_ensemble.py sd-92569:work/z18589897/
#   bin/lance_detache.sh work/z18589897 lance_run.sh run_total.log
# Fabrique la copie réduite du script livré (voir fabrique_sous_ensemble.py), puis l'exécute une fois dans un dossier propre
# (pkg/ reste intact). Conteneur : sans réseau, sans capacité, racine en lecture seule, seul run/ monté en écriture.
cd ~/work/z18589897 || exit 1
echo "DEBUT $(date -u +%Y-%m-%dT%H:%M:%SZ)"
rm -rf run && mkdir run
python3 -I fabrique_sous_ensemble.py pkg/simulations_manytoone.R run/simulations_sous_ensemble.R || { echo "ECHEC fabrique"; exit 1; }
t0=$(date +%s)
podman run --rm --network none --cap-drop all --security-opt no-new-privileges --read-only --tmpfs /tmp \
  -v "$PWD/run:/work:rw" -w /work -e HOME=/tmp localhost/replab-ederer timeout 40000 Rscript simulations_sous_ensemble.R > run/stdout.log 2> run/stderr.log
echo "code : $? ; durée (s) : $(( $(date +%s) - t0 ))"
tail -n 5 run/stderr.log
ls -l run
echo "FIN $(date -u +%Y-%m-%dT%H:%M:%SZ)"
