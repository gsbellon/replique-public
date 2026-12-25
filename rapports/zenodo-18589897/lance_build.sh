#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp rapports/zenodo-18589897/lance_build.sh rapports/zenodo-18589897/Containerfile sd-92569:work/z18589897/
#   bin/capture.sh rapports/zenodo-18589897/build.log 'cd ~/work/z18589897 && sh lance_build.sh'
# Contexte de construction = build/ : le Containerfile seul. Relève les versions résolues, archive l'image et relève son empreinte.
rm -rf build && mkdir build
cp Containerfile build/
podman build -t replab-ederer -f build/Containerfile build
echo "code de sortie build : $?"
podman run --rm --network none --cap-drop all --security-opt no-new-privileges --read-only replab-ederer Rscript -e 'print(R.version.string); for (p in c("data.table","evd","parallel","randtoolbox","xtable")) cat(p, as.character(packageVersion(p)), "\n")'
mkdir -p ~/images
rm -f ~/images/zenodo-18589897.tar
podman save -o ~/images/zenodo-18589897.tar localhost/replab-ederer
echo "code de sortie save : $?"
sha256sum ~/images/zenodo-18589897.tar
podman image inspect --format '{{.Id}}' localhost/replab-ederer
