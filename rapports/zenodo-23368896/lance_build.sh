#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp rapports/zenodo-23368896/lance_build.sh rapports/zenodo-23368896/Containerfile sd-92569:work/z23368896/
#   bin/capture.sh rapports/zenodo-23368896/build.log 'cd ~/work/z23368896 && sh lance_build.sh'
# Construit l'image (contexte = build/, Containerfile seul), relève les versions résolues, archive l'image et relève son empreinte.
rm -rf build && mkdir build
cp Containerfile build/
podman build -t replab-23368896 -f build/Containerfile build
echo "code de sortie build : $?"
podman run --rm --network none --cap-drop all --security-opt no-new-privileges --read-only --tmpfs /tmp -e HOME=/tmp localhost/replab-23368896 sh -c 'python3 --version; cat /opt/freeze.txt'
mkdir -p ~/images
rm -f ~/images/zenodo-23368896.tar
podman save -o ~/images/zenodo-23368896.tar localhost/replab-23368896
echo "code de sortie save : $?"
sha256sum ~/images/zenodo-23368896.tar
podman image inspect --format '{{.Id}}' localhost/replab-23368896
