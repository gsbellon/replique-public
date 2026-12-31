#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp rapports/zenodo-25761579/lance_build.sh rapports/zenodo-25761579/Containerfile sd-92569:work/z25761579/
#   bin/capture.sh rapports/zenodo-25761579/build.log 'cd ~/work/z25761579 && sh lance_build.sh'
# Construit l'image, relève les versions résolues (pip freeze), archive l'image et relève son empreinte.
cd ~/work/z25761579 || exit 1
rm -rf build && mkdir build
cp Containerfile build/
podman build -t replab-25761579 -f build/Containerfile build
echo "code de sortie build : $?"
podman run --rm --network none --cap-drop all --security-opt no-new-privileges --read-only --tmpfs /tmp -e HOME=/tmp localhost/replab-25761579 sh -c 'python3 --version; cat /opt/freeze.txt'
mkdir -p ~/images
rm -f ~/images/zenodo-25761579.tar
podman save -o ~/images/zenodo-25761579.tar localhost/replab-25761579
echo "code de sortie save : $?"
sha256sum ~/images/zenodo-25761579.tar
podman image inspect --format '{{.Id}}' localhost/replab-25761579
