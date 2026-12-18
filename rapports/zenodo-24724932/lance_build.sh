#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp rapports/zenodo-24724932/lance_build.sh rapports/zenodo-24724932/Containerfile rapports/zenodo-24724932/requirements.txt sd-92569:work/z24724932/
#   bin/capture.sh rapports/zenodo-24724932/build.log 'cd ~/work/z24724932 && sh lance_build.sh'
# Contexte de construction = build/ : le Containerfile et requirements.txt. Relève les versions résolues, archive l'image, relève son empreinte.
rm -rf build && mkdir build
cp Containerfile requirements.txt build/
podman build -t replab-24724932 -f build/Containerfile build
echo "code de sortie build : $?"
podman run --rm --network none --cap-drop all --security-opt no-new-privileges --read-only --tmpfs /tmp -e HOME=/tmp localhost/replab-24724932 sh -c 'python3 --version; cat /opt/freeze.txt'
mkdir -p ~/images
rm -f ~/images/zenodo-24724932.tar
podman save -o ~/images/zenodo-24724932.tar localhost/replab-24724932
echo "code de sortie save : $?"
sha256sum ~/images/zenodo-24724932.tar
podman image inspect --format '{{.Id}}' localhost/replab-24724932
