#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp rapports/zenodo-19066186/lance_run2.sh sd-92569:work/z19066186/
#   bash bin/lance_detache.sh work/z19066186 lance_run2.sh run2_total.log
# Comme lance_run.sh (même commande `Rscript code/99_run_all.R full main`, mêmes options), dans l'image corrigée (Hors paquet : limSolve,
# nloptr, quadprog, e1071, bayesplot ajoutés), copie propre run2 ; plafond de 8 h.
cd ~/work/z19066186 || exit 1
echo "DEBUT $(date -u +%Y-%m-%dT%H:%M:%SZ)"
rm -rf run2 && mkdir run2
cp -a pkg/03-replication-package/. run2/
t0=$(date +%s)
podman run --rm --network none --cap-drop all --security-opt no-new-privileges --read-only --tmpfs /tmp:size=4g \
  -v "$HOME/work/z19066186/run2:/work:rw" -w /work -e HOME=/tmp \
  localhost/replab-19066186-corr timeout 28800 Rscript code/99_run_all.R full main > logs/run2.log 2>&1
rc=$?
echo "run2 : code $rc durée $(( $(date +%s) - t0 )) s"
echo "# code $rc" >> logs/run2.log
echo "FIN $(date -u +%Y-%m-%dT%H:%M:%SZ)"
