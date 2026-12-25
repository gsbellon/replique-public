#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp rapports/zenodo-22832796/lance_build.sh rapports/zenodo-22832796/Containerfile sd-92569:work/z22832796/
#   bash bin/capture.sh rapports/zenodo-22832796/build.log 'cd ~/work/z22832796 && sh lance_build.sh'
# Contexte de construction = build/ : le Containerfile et les deux fichiers d'environnement livrés. Relève les versions résolues,
# archive l'image et relève son empreinte.
rm -rf build && mkdir build
cp Containerfile build/
cp pkg/replication_package/code/model/Project.toml pkg/replication_package/code/model/Manifest.toml build/
podman build -t replab-joblevels -f build/Containerfile build
echo "code de sortie build : $?"
podman run --rm --network none --cap-drop all --security-opt no-new-privileges --read-only --tmpfs /tmp replab-joblevels julia --version
podman run --rm --network none --cap-drop all --security-opt no-new-privileges --read-only --tmpfs /tmp replab-joblevels julia --project=/opt/env -e 'using Pkg; Pkg.status()'
mkdir -p ~/images
rm -f ~/images/zenodo-22832796.tar
podman save -o ~/images/zenodo-22832796.tar localhost/replab-joblevels
echo "code de sortie save : $?"
sha256sum ~/images/zenodo-22832796.tar
podman image inspect --format '{{.Id}}' localhost/replab-joblevels
