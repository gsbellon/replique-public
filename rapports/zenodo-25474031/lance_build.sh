#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp rapports/zenodo-25474031/lance_build.sh rapports/zenodo-25474031/Containerfile sd-92569:work/z25474031/
#   bin/capture.sh rapports/zenodo-25474031/build.log 'cd ~/work/z25474031 && sh lance_build.sh'
# Contexte de construction = build/ : Containerfile et requirements.txt du paquet (copie intacte).
# Construit l'image, relève les versions résolues (pip freeze), archive l'image et relève son empreinte.
rm -rf build && mkdir build
cp Containerfile build/
cp pkg/replication_package/requirements.txt build/
podman build -t replab-25474031 -f build/Containerfile build
echo "code de sortie build : $?"
podman run --rm --network none --cap-drop all --security-opt no-new-privileges --read-only --tmpfs /tmp -e HOME=/tmp localhost/replab-25474031 sh -c 'python3 --version; cat /opt/freeze.txt'
mkdir -p ~/images
rm -f ~/images/zenodo-25474031.tar
podman save -o ~/images/zenodo-25474031.tar localhost/replab-25474031
echo "code de sortie save : $?"
sha256sum ~/images/zenodo-25474031.tar
podman image inspect --format '{{.Id}}' localhost/replab-25474031
