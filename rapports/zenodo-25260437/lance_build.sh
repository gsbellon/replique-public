#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp rapports/zenodo-25260437/lance_build.sh rapports/zenodo-25260437/Containerfile sd-92569:work/z25260437/
#   bin/capture.sh rapports/zenodo-25260437/build.log 'cd ~/work/z25260437 && sh lance_build.sh'
# Contexte de construction = build/ : le Containerfile et les Project.toml/Manifest.toml livrés. Relève les versions
# résolues (Pkg.status -m), archive l'image, relève son empreinte.
rm -rf build && mkdir build
cp Containerfile build/
cp "pkg/Replication package/Project.toml" "pkg/Replication package/Manifest.toml" build/
podman build -t replab-evpc -f build/Containerfile build
echo "code de sortie build : $?"
podman run --rm --network none --cap-drop all --security-opt no-new-privileges --read-only --tmpfs /tmp -e HOME=/tmp localhost/replab-evpc julia --project=/opt/proj -e 'import Pkg; println(VERSION); Pkg.status(mode=Pkg.PKGMODE_MANIFEST)'
mkdir -p ~/images
rm -f ~/images/zenodo-25260437.tar
podman save -o ~/images/zenodo-25260437.tar localhost/replab-evpc
echo "code de sortie save : $?"
sha256sum ~/images/zenodo-25260437.tar
podman image inspect --format '{{.Id}}' localhost/replab-evpc
