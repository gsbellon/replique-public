#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp rapports/zenodo-24021488/lance_build.sh rapports/zenodo-24021488/Containerfile sd-92569:work/z24021488/
#   bin/capture.sh rapports/zenodo-24021488/build.log 'cd ~/work/z24021488 && sh lance_build.sh'
# Contexte de construction = build/ : le Containerfile seul. Relève les versions résolues, archive l'image et relève son empreinte.
rm -rf build && mkdir build
cp Containerfile build/
podman build -t replab-npiv -f build/Containerfile build
echo "code de sortie build : $?"
podman run --rm --network none --cap-drop all --security-opt no-new-privileges --read-only replab-npiv python -c "import sys, numpy, pandas, scipy, matplotlib, statsmodels, torch; print(sys.version); [print(m.__name__, m.__version__) for m in (numpy, pandas, scipy, matplotlib, statsmodels, torch)]"
mkdir -p ~/images
rm -f ~/images/zenodo-24021488.tar
podman save -o ~/images/zenodo-24021488.tar localhost/replab-npiv
echo "code de sortie save : $?"
sha256sum ~/images/zenodo-24021488.tar
podman image inspect --format '{{.Id}}' localhost/replab-npiv
