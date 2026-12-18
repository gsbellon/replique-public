#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp rapports/zenodo-24724932/lance_run.sh rapports/zenodo-24724932/run_in.sh rapports/zenodo-24724932/compare.sh bin/compare_csv.py bin/compare_json.py sd-92569:work/z24724932/
#   bin/lance_detache.sh work/z24724932 lance_run.sh run_total.log
# Copie propre du paquet livré dans run/ (empreintes sha256 des fichiers livrés dans livre.sha256), exécution dans le conteneur
# verrouillé (sans réseau, sans capacité, racine en lecture seule, seule la copie montée en écriture), puis compare.sh.
cd ~/work/z24724932 || exit 1
echo "DEBUT $(date -u +%Y-%m-%dT%H:%M:%SZ)"
nproc
rm -rf run scripts && mkdir run scripts
cp -a replication_package/. run/
cp run_in.sh scripts/
(cd replication_package && find . -type f | sort | xargs sha256sum) > livre.sha256
wc -l livre.sha256
t0=$(date +%s)
podman run --rm --network none --cap-drop all --security-opt no-new-privileges --read-only --tmpfs /tmp \
  -v "$HOME/work/z24724932/run:/work:rw" -v "$HOME/work/z24724932/scripts:/scripts:ro" -w /work -e HOME=/tmp \
  localhost/replab-24724932 timeout 7000 sh /scripts/run_in.sh
echo "conteneur code $? durée $(( $(date +%s) - t0 )) s fin $(date -u +%Y-%m-%dT%H:%M:%SZ)"
sh compare.sh > compare.log 2>&1
tail -n 5 compare.log
echo "FIN $(date -u +%Y-%m-%dT%H:%M:%SZ)"
