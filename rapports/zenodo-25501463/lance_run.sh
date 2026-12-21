#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp rapports/zenodo-25501463/lance_run.sh sd-92569:work/z25501463/
#   bin/lance_detache.sh work/z25501463 lance_run.sh run_total.log
# Exécute la commande documentée du README (voir CRITERE.md) dans le conteneur verrouillé : copie propre du paquet
# (sma_oefa_replication_v1.7.1/ reste intact), sans réseau, sans capacité, racine en lecture seule, seule la copie
# montée en écriture. Deux exécutions successives sur deux copies (run1, run2) pour mesurer la variation d'une exécution
# à l'autre ; la première est celle du verdict. Sortie et code dans logs/.
cd ~/work/z25501463 || exit 1
echo "DEBUT $(date -u +%Y-%m-%dT%H:%M:%SZ)"
rm -rf run1 run2 logs && mkdir run1 run2 logs
for r in run1 run2; do
  cp -a sma_oefa_replication_v1.7.1/. $r/
  t0=$(date +%s)
  podman run --rm --network none --cap-drop all --security-opt no-new-privileges --read-only --tmpfs /tmp \
    -v "$HOME/work/z25501463/$r:/work:rw" -w /work -e HOME=/tmp -e MPLCONFIGDIR=/tmp -e JUPYTER_RUNTIME_DIR=/tmp/jr \
    localhost/replab-25501463 timeout 5400 jupyter nbconvert --to notebook --execute --inplace notebooks/sma_oefa_replication.ipynb > "logs/$r.log" 2>&1
  rc=$?
  echo "$r : code $rc durée $(( $(date +%s) - t0 )) s"
  echo "# code $rc" >> "logs/$r.log"
done
echo "FIN $(date -u +%Y-%m-%dT%H:%M:%SZ)"
