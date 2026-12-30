#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp rapports/zenodo-19066186/lance_run4.sh sd-92569:work/z19066186/
#   bash bin/lance_detache.sh work/z19066186 lance_run4.sh run4_total.log
# Reprise de run3 (code 124 à 28 800 s, exécuteur saturé) : même image -corr2 (déjà construite et archivée), même commande
# (`Rscript code/99_run_all.R full main`), copie propre run4, plafond porté à 24 h.
cd ~/work/z19066186 || exit 1
echo "DEBUT $(date -u +%Y-%m-%dT%H:%M:%SZ)"
rm -rf run4 && mkdir run4
cp -a pkg/03-replication-package/. run4/
t0=$(date +%s)
podman run --rm --network none --cap-drop all --security-opt no-new-privileges --read-only --tmpfs /tmp:size=4g \
  -v "$HOME/work/z19066186/run4:/work:rw" -w /work -e HOME=/tmp \
  localhost/replab-19066186-corr2 timeout 86400 Rscript code/99_run_all.R full main > logs/run4.log 2>&1
rc=$?
echo "run4 : code $rc durée $(( $(date +%s) - t0 )) s"
echo "# code $rc" >> logs/run4.log
echo "FIN $(date -u +%Y-%m-%dT%H:%M:%SZ)"
