#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp rapports/zenodo-23377524/lance_build.sh rapports/zenodo-23377524/Containerfile sd-92569:work/z23377524/
#   bash bin/capture.sh rapports/zenodo-23377524/build.log 'cd ~/work/z23377524 && sh lance_build.sh'
# Contexte de construction = build/ : le Containerfile seul. Relève les versions résolues, archive l'image et relève son empreinte.
rm -rf build && mkdir build
cp Containerfile build/
podman build -t replab-viral -f build/Containerfile build
echo "code de sortie build : $?"
podman run --rm --network none --cap-drop all --security-opt no-new-privileges --read-only replab-viral Rscript -e 'print(R.version.string); for (p in c("rootSolve","ggplot2","patchwork","cowplot")) cat(p, as.character(packageVersion(p)), "\n"); print(capabilities("cairo")); print(l10n_info()[["UTF-8"]])'
mkdir -p ~/images
rm -f ~/images/zenodo-23377524.tar
podman save -o ~/images/zenodo-23377524.tar localhost/replab-viral
echo "code de sortie save : $?"
sha256sum ~/images/zenodo-23377524.tar
podman image inspect --format '{{.Id}}' localhost/replab-viral
