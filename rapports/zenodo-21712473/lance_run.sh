#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp rapports/zenodo-21712473/lance_run.sh sd-92569:work/z21712473/
#   bash bin/lance_detache.sh work/z21712473 lance_run.sh run_total.log
# Exécute les commandes documentées du README (voir CRITERE.md) dans le conteneur verrouillé : copie propre du paquet
# (pkg/3-replication-package reste intact), sans réseau, sans capacité, racine en lecture seule, seule la copie montée en
# écriture. Une exécution (run1) : application, application --full-sample, simulation. Journal : run_total.log jusqu'à FIN.
cd ~/work/z21712473 || exit 1
echo "DEBUT $(date -u +%Y-%m-%dT%H:%M:%SZ)"
rm -rf run1 logs && mkdir run1 logs
cp -a pkg/3-replication-package/. run1/
for c in "application/run_application.py" "application/run_application.py --full-sample" "simulation/run_sim.py"; do
  n=$(echo "$c" | tr ' /' '__' | tr -d '-')
  t0=$(date +%s)
  podman run --rm --network none --cap-drop all --security-opt no-new-privileges --read-only --tmpfs /tmp \
    -v "$HOME/work/z21712473/run1:/work:rw" -w /work -e HOME=/tmp \
    localhost/replab-21712473 timeout 21600 python $c > "logs/$n.log" 2>&1
  rc=$?
  echo "python $c : code $rc durée $(( $(date +%s) - t0 )) s"
  echo "# code $rc" >> "logs/$n.log"
done
echo "FIN $(date -u +%Y-%m-%dT%H:%M:%SZ)"
