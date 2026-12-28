#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp rapports/zenodo-25165100/lance_build.sh rapports/zenodo-25165100/Containerfile rapports/zenodo-25165100/requirements.txt sd-92569:work/z25165100/
#   bin/capture.sh rapports/zenodo-25165100/build.log 'cd ~/work/z25165100 && sh lance_build.sh'
# requirements.txt : les versions du README du paquet (le paquet ne livre aucun fichier de dépendances).
# Contexte de construction = build/ : le Containerfile et requirements.txt. Relève les versions résolues (pip freeze),
# archive l'image et relève son empreinte.
rm -rf build && mkdir build
cp Containerfile requirements.txt build/
podman build -t replab-25165100 -f build/Containerfile build
echo "code de sortie build : $?"
podman run --rm --network none --cap-drop all --security-opt no-new-privileges --read-only --tmpfs /tmp -e HOME=/tmp localhost/replab-25165100 sh -c 'python3 --version; cat /opt/freeze.txt'
mkdir -p ~/images
rm -f ~/images/zenodo-25165100.tar
podman save -o ~/images/zenodo-25165100.tar localhost/replab-25165100
echo "code de sortie save : $?"
sha256sum ~/images/zenodo-25165100.tar
podman image inspect --format '{{.Id}}' localhost/replab-25165100
