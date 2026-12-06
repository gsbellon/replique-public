#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp rapports/zenodo-19182002/lance_build.sh rapports/zenodo-19182002/Containerfile sd-92569:work/z19182002/
#   bin/capture.sh rapports/zenodo-19182002/build.log 'cd ~/work/z19182002 && sh lance_build.sh'
# Contexte de construction = build/ : le Containerfile et les Project.toml/Manifest.toml livrés. Relève les versions
# résolues (Pkg.status -m), archive l'image Julia et l'image R de base, relève leurs empreintes.
rm -rf build && mkdir build
cp Containerfile build/
cp pkg/replication_package_main_paper/Project.toml pkg/replication_package_main_paper/Manifest.toml build/
cmp pkg/replication_package_main_paper/Manifest.toml pkg/replication_package_supplement/Manifest.toml && echo "Manifest main = supplement"
podman build -t replab-ptmed -f build/Containerfile build
echo "code de sortie build : $?"
podman run --rm --network none --cap-drop all --security-opt no-new-privileges --read-only --tmpfs /tmp -e HOME=/tmp localhost/replab-ptmed julia --project=/opt/proj -e 'import Pkg; println(VERSION); Pkg.status(mode=Pkg.PKGMODE_MANIFEST)'
mkdir -p ~/images
rm -f ~/images/zenodo-19182002.tar ~/images/zenodo-19182002-r.tar
podman save -o ~/images/zenodo-19182002.tar localhost/replab-ptmed
echo "code de sortie save julia : $?"
podman save -o ~/images/zenodo-19182002-r.tar docker.io/library/r-base:4.5.2
echo "code de sortie save R : $?"
sha256sum ~/images/zenodo-19182002.tar ~/images/zenodo-19182002-r.tar
podman image inspect --format '{{.Id}}' localhost/replab-ptmed
