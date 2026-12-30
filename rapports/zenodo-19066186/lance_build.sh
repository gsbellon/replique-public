#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp rapports/zenodo-19066186/lance_build.sh rapports/zenodo-19066186/Containerfile rapports/zenodo-19066186/installe.R sd-92569:work/z19066186/
#   bin/lance_detache.sh work/z19066186 lance_build.sh build_total.log
# Contexte de construction = build/ : Containerfile et installe.R. Relève les versions résolues, archive l'image et relève son empreinte.
cd ~/work/z19066186 || exit 1
echo "DEBUT $(date -u +%Y-%m-%dT%H:%M:%SZ)"
rm -rf build && mkdir build
cp Containerfile installe.R build/
podman build -t replab-19066186 -f build/Containerfile build
echo "code de sortie build : $?"
podman run --rm --network none --cap-drop all --security-opt no-new-privileges --read-only replab-19066186 Rscript -e 'print(R.version.string); ip <- installed.packages(); print(ip[order(ip[, "Package"]), c("Package", "Version")], quote = FALSE)'
mkdir -p ~/images
rm -f ~/images/zenodo-19066186.tar
podman save -o ~/images/zenodo-19066186.tar localhost/replab-19066186
echo "code de sortie save : $?"
sha256sum ~/images/zenodo-19066186.tar
podman image inspect --format '{{.Id}}' localhost/replab-19066186
echo "FIN $(date -u +%Y-%m-%dT%H:%M:%SZ)"
