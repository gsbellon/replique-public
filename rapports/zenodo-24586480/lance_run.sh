#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp rapports/zenodo-24586480/lance_run.sh sd-92569:work/z24586480/
#   bash bin/lance_detache.sh work/z24586480 lance_run.sh run_total.log
# Exécute la commande documentée du README (`python REPRODUCE.py`, voir CRITERE.md) dans le conteneur verrouillé : copie propre du paquet
# (pkg/Delayed_Retirement_Spain_Replication_v1.0.0 reste intact), sans réseau, sans capacité, racine en lecture seule, seule la copie
# montée en écriture. Deux exécutions successives sur deux copies (run1, run2) ; la première est celle du verdict.
cd ~/work/z24586480 || exit 1
echo "DEBUT $(date -u +%Y-%m-%dT%H:%M:%SZ)"
rm -rf run1 run2 logs && mkdir run1 run2 logs
for r in run1 run2; do
  cp -a pkg/Delayed_Retirement_Spain_Replication_v1.0.0/. $r/
  t0=$(date +%s)
  podman run --rm --network none --cap-drop all --security-opt no-new-privileges --read-only --tmpfs /tmp \
    -v "$HOME/work/z24586480/$r:/work:rw" -w /work -e HOME=/tmp -e PYTHONDONTWRITEBYTECODE=1 \
    localhost/replab-24586480 timeout 10800 python REPRODUCE.py > "logs/$r.log" 2>&1
  rc=$?
  echo "$r : code $rc durée $(( $(date +%s) - t0 )) s"
  echo "# code $rc" >> "logs/$r.log"
done
echo "FIN $(date -u +%Y-%m-%dT%H:%M:%SZ)"
