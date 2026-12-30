#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp rapports/zenodo-19066186/lance_run.sh sd-92569:work/z19066186/
#   bash bin/lance_detache.sh work/z19066186 lance_run.sh run_total.log
# Exécute `Rscript code/99_run_all.R full main` (README section 3, cible `main` ; voir CRITERE.md) dans le conteneur verrouillé :
# copie propre du paquet (pkg/03-replication-package reste intact), sans réseau, sans capacité, racine en lecture seule,
# seule la copie (run1) montée en écriture, /tmp en tmpfs. Une exécution ; plafond de 8 h par `timeout`.
cd ~/work/z19066186 || exit 1
echo "DEBUT $(date -u +%Y-%m-%dT%H:%M:%SZ)"
rm -rf run1 logs && mkdir run1 logs
cp -a pkg/03-replication-package/. run1/
t0=$(date +%s)
podman run --rm --network none --cap-drop all --security-opt no-new-privileges --read-only --tmpfs /tmp:size=4g \
  -v "$HOME/work/z19066186/run1:/work:rw" -w /work -e HOME=/tmp \
  localhost/replab-19066186 timeout 28800 Rscript code/99_run_all.R full main > logs/run1.log 2>&1
rc=$?
echo "run1 : code $rc durée $(( $(date +%s) - t0 )) s"
echo "# code $rc" >> logs/run1.log
echo "FIN $(date -u +%Y-%m-%dT%H:%M:%SZ)"
