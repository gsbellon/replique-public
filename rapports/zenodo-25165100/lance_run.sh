#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp rapports/zenodo-25165100/lance_run.sh rapports/zenodo-25165100/run_in.sh rapports/zenodo-25165100/compare.sh bin/compare_csv.py bin/compare_json.py sd-92569:work/z25165100/
#   bin/lance_detache.sh work/z25165100 lance_run.sh run_total.log
# Exécute run_in.sh dans le conteneur verrouillé (sans réseau, sans capacité, racine en lecture seule, seule la copie du
# paquet montée en écriture, scripts en lecture seule) sur une copie propre de pkg/ ; puis compare.sh.
cd ~/work/z25165100 || exit 1
echo "DEBUT $(date -u +%Y-%m-%dT%H:%M:%SZ)"
nproc
rm -rf run scripts && mkdir run scripts
cp -a pkg/national_team_matches_codeforces_practice_v1.4.3/. run/
cp run_in.sh scripts/
t0=$(date +%s)
podman run --rm --network none --cap-drop all --security-opt no-new-privileges --read-only --tmpfs /tmp --shm-size 512m \
  -v "$HOME/work/z25165100/run:/work:rw" -v "$HOME/work/z25165100/scripts:/scripts:ro" -w /work -e HOME=/tmp \
  localhost/replab-25165100 timeout 28000 sh /scripts/run_in.sh
echo "conteneur code $? durée $(( $(date +%s) - t0 )) s fin $(date -u +%Y-%m-%dT%H:%M:%SZ)"
sh compare.sh > compare.log 2>&1
tail -n 5 compare.log
echo "FIN $(date -u +%Y-%m-%dT%H:%M:%SZ)"
