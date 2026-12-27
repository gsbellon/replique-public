#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp rapports/zenodo-17552893/lance_build.sh rapports/zenodo-17552893/Containerfile rapports/zenodo-17552893/requirements.txt sd-92569:work/z17552893/
#   bin/capture.sh rapports/zenodo-17552893/build.log 'cd ~/work/z17552893 && sh lance_build.sh'
# Contexte de construction = build/ : le Containerfile et requirements.txt. Relève les versions résolues (pip freeze),
# archive l'image et relève son empreinte.
rm -rf build && mkdir build
cp Containerfile requirements.txt build/
podman build -t replab-17552893 -f build/Containerfile build
echo "code de sortie build : $?"
podman run --rm --network none --cap-drop all --security-opt no-new-privileges --read-only --tmpfs /tmp -e HOME=/tmp localhost/replab-17552893 sh -c 'python3 --version; cat /opt/freeze.txt'
mkdir -p ~/images
rm -f ~/images/zenodo-17552893.tar
podman save -o ~/images/zenodo-17552893.tar localhost/replab-17552893
echo "code de sortie save : $?"
sha256sum ~/images/zenodo-17552893.tar
podman image inspect --format '{{.Id}}' localhost/replab-17552893
