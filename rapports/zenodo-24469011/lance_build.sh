#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp rapports/zenodo-24469011/lance_build.sh rapports/zenodo-24469011/Containerfile sd-92569:work/z24469011/
#   bin/capture.sh rapports/zenodo-24469011/build.log 'cd ~/work/z24469011 && sh lance_build.sh'
# Contexte de construction = build/ : le Containerfile seul (aucun fichier du paquet). Archive l'image et relève son empreinte.
rm -rf build && mkdir build
cp Containerfile build/
podman build -t replab-frl -f build/Containerfile build
echo "code de sortie build : $?"
podman run --rm --network none --cap-drop all --security-opt no-new-privileges --read-only replab-frl python -c "import sys, numpy, pandas, scipy, statsmodels, matplotlib; print(sys.version); print('numpy', numpy.__version__, 'pandas', pandas.__version__, 'scipy', scipy.__version__, 'statsmodels', statsmodels.__version__, 'matplotlib', matplotlib.__version__)"
mkdir -p ~/images
rm -f ~/images/zenodo-24469011.tar
podman save -o ~/images/zenodo-24469011.tar localhost/replab-frl
echo "code de sortie save : $?"
sha256sum ~/images/zenodo-24469011.tar
podman image inspect --format '{{.Id}}' localhost/replab-frl
