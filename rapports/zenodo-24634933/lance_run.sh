#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp rapports/zenodo-24634933/lance_run.sh rapports/zenodo-24634933/run_in.sh rapports/zenodo-24634933/compare.sh bin/compare_csv.py bin/compare_json.py sd-92569:work/z24634933/
#   bash bin/lance_detache.sh work/z24634933 lance_run.sh run_total.log
# Exécute run_in.sh dans le conteneur verrouillé (sans réseau, sans capacité, racine en lecture seule, seule la copie du
# paquet montée en écriture, scripts en lecture seule) sur une copie propre de pkg/ ; puis compare.sh.
cd ~/work/z24634933 || exit 1
echo "DEBUT $(date -u +%Y-%m-%dT%H:%M:%SZ)"
nproc
rm -rf run scripts && mkdir run scripts
cp -a pkg/AI_Evaluation_Transfer_Replication/. run/
cp run_in.sh scripts/
t0=$(date +%s)
podman run --rm --network none --cap-drop all --security-opt no-new-privileges --read-only --tmpfs /tmp --shm-size 512m \
  -v "$HOME/work/z24634933/run:/work:rw" -v "$HOME/work/z24634933/scripts:/scripts:ro" -w /work -e HOME=/tmp \
  localhost/replab-24634933 timeout 11000 sh /scripts/run_in.sh
echo "conteneur code $? durée $(( $(date +%s) - t0 )) s fin $(date -u +%Y-%m-%dT%H:%M:%SZ)"
sh compare.sh > compare.log 2>&1
tail -n 5 compare.log
echo "FIN $(date -u +%Y-%m-%dT%H:%M:%SZ)"
