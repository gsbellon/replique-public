#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp rapports/zenodo-25846776/lance_tout.sh rapports/zenodo-25846776/Containerfile sd-92569:work/z25846776/
#   bash bin/lance_detache.sh work/z25846776 lance_tout.sh run_total.log
# Construit l'image (requirements.txt du paquet, recopié), relève les versions, l'archive, puis exécute dans le conteneur verrouillé
# (sans réseau, sans capacité, racine en lecture seule, copie du paquet seule montée en écriture) les trois commandes du README
# qui n'exigent pas les archives UCI : check, validation, render.
cd ~/work/z25846776 || exit 1
echo "DEBUT $(date -u +%Y-%m-%dT%H:%M:%SZ)"
rm -rf build && mkdir build
cp Containerfile build/
cp pkg/code/requirements.txt build/
podman build -t replab-25846776 -f build/Containerfile build
echo "code build : $?"
podman run --rm --network none --cap-drop all --security-opt no-new-privileges --read-only --tmpfs /tmp -e HOME=/tmp localhost/replab-25846776 cat /opt/versions.txt
mkdir -p ~/images
rm -f ~/images/zenodo-25846776.tar
podman save -o ~/images/zenodo-25846776.tar localhost/replab-25846776
sha256sum ~/images/zenodo-25846776.tar
podman image inspect --format '{{.Id}}' localhost/replab-25846776
rm -rf run logs && mkdir logs
cp -a pkg run
P="podman run --rm --network none --cap-drop all --security-opt no-new-privileges --read-only --tmpfs /tmp -v $HOME/work/z25846776/run:/work:rw -w /work -e HOME=/tmp localhost/replab-25846776"
(cd run && sha256sum -c SHA256SUMS > ../logs/0_sha256_avant.log 2>&1)
echo "sha256sum -c avant : code $?"
t0=$(date +%s)
$P timeout 3600 python reproduce.py check > logs/1_check.log 2>&1
echo "check : code $? ; durée $(( $(date +%s) - t0 )) s"
t0=$(date +%s)
$P timeout 14400 python reproduce.py validation --output independent > logs/2_validation.log 2>&1
echo "validation : code $? ; durée $(( $(date +%s) - t0 )) s"
t0=$(date +%s)
$P timeout 7200 python reproduce.py render --output figures > logs/3_render.log 2>&1
echo "render : code $? ; durée $(( $(date +%s) - t0 )) s"
(cd run && sha256sum -c SHA256SUMS > ../logs/4_sha256_apres.log 2>&1)
echo "sha256sum -c après : code $?"
echo "FIN $(date -u +%Y-%m-%dT%H:%M:%SZ)"
