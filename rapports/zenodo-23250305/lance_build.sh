#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp rapports/zenodo-23250305/lance_build.sh rapports/zenodo-23250305/Containerfile rapports/zenodo-23250305/requirements.txt sd-92569:work/z23250305/
#   bin/capture.sh rapports/zenodo-23250305/build.log 'cd ~/work/z23250305 && sh lance_build.sh'
# Contexte de construction = build/ : le Containerfile et requirements.txt. Relève les versions résolues (pip freeze),
# archive l'image et relève son empreinte.
rm -rf build && mkdir build
cp Containerfile requirements.txt build/
podman build -t replab-23250305 -f build/Containerfile build
echo "code de sortie build : $?"
podman run --rm --network none --cap-drop all --security-opt no-new-privileges --read-only --tmpfs /tmp -e HOME=/tmp localhost/replab-23250305 sh -c 'python3 --version; cat /opt/freeze.txt'
mkdir -p ~/images
rm -f ~/images/zenodo-23250305.tar
podman save -o ~/images/zenodo-23250305.tar localhost/replab-23250305
echo "code de sortie save : $?"
sha256sum ~/images/zenodo-23250305.tar
podman image inspect --format '{{.Id}}' localhost/replab-23250305
