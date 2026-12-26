#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp rapports/zenodo-21712473/lance_build.sh rapports/zenodo-21712473/Containerfile sd-92569:work/z21712473/
#   bin/capture.sh rapports/zenodo-21712473/build.log 'cd ~/work/z21712473 && sh lance_build.sh'
# Contexte de construction = build/ : Containerfile et requirements.txt du paquet (copie intacte).
# Construit l'image, relève les versions résolues (pip freeze), archive l'image et relève son empreinte.
rm -rf build && mkdir build
cp Containerfile build/
cp pkg/3-replication-package/requirements.txt build/
podman build -t replab-21712473 -f build/Containerfile build
echo "code de sortie build : $?"
podman run --rm --network none --cap-drop all --security-opt no-new-privileges --read-only --tmpfs /tmp -e HOME=/tmp localhost/replab-21712473 sh -c 'python3 --version; cat /opt/freeze.txt'
mkdir -p ~/images
rm -f ~/images/zenodo-21712473.tar
podman save -o ~/images/zenodo-21712473.tar localhost/replab-21712473
echo "code de sortie save : $?"
sha256sum ~/images/zenodo-21712473.tar
podman image inspect --format '{{.Id}}' localhost/replab-21712473
