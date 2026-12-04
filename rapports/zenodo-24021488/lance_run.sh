#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp rapports/zenodo-24021488/lance_run.sh rapports/zenodo-24021488/etapes.sh sd-92569:work/z24021488/
#   bin/capture.sh rapports/zenodo-24021488/run.log 'cd ~/work/z24021488 && sh lance_run.sh'
# Route 1 du README.txt dans une copie propre du paquet (pkg/ reste intact : c'est le livré), image verrouillée,
# sans réseau, sans capacité, racine en lecture seule, seul le dossier de la copie monté en écriture. Durée prévue : minutes.
cd ~/work/z24021488 || exit 1
echo "DEBUT $(date -u +%Y-%m-%dT%H:%M:%SZ)"
rm -rf runA && mkdir runA
cp -a "pkg/Replication package/." runA/
cp etapes.sh runA/etapes.sh
podman run --rm --network none --cap-drop all --security-opt no-new-privileges --read-only --tmpfs /tmp \
  -v "$PWD/runA:/work:rw" -w /work -e HOME=/tmp localhost/replab-npiv timeout 3000 sh /work/etapes.sh
echo "code conteneur : $?"
echo "FIN $(date -u +%Y-%m-%dT%H:%M:%SZ)"
