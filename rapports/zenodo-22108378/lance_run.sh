#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp rapports/zenodo-22108378/lance_run.sh sd-92569:work/z22108378/
#   bash bin/lance_detache.sh work/z22108378 lance_run.sh run_total.log
# Exécute la commande documentée du README (voir CRITERE.md) dans le conteneur verrouillé : copie propre du paquet
# (pkg/Replication package reste intact), sans réseau, sans capacité, racine en lecture seule, seule la copie montée en
# écriture. Deux exécutions successives sur deux copies (run1, run2) ; la première est celle du verdict.
cd ~/work/z22108378 || exit 1
echo "DEBUT $(date -u +%Y-%m-%dT%H:%M:%SZ)"
rm -rf run1 run2 logs && mkdir run1 run2 logs
for r in run1 run2; do
  cp -a "pkg/Replication package/." $r/
  t0=$(date +%s)
  podman run --rm --network none --cap-drop all --security-opt no-new-privileges --read-only --tmpfs /tmp \
    -v "$HOME/work/z22108378/$r:/work:rw" -w /work -e HOME=/tmp \
    localhost/replab-22108378 timeout 5400 Rscript code_final/00_main.R > "logs/$r.log" 2>&1
  rc=$?
  echo "$r : code $rc durée $(( $(date +%s) - t0 )) s"
  echo "# code $rc" >> "logs/$r.log"
done
echo "FIN $(date -u +%Y-%m-%dT%H:%M:%SZ)"
