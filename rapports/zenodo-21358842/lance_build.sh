#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp rapports/zenodo-21358842/lance_build.sh rapports/zenodo-21358842/Containerfile sd-92569:work/z21358842/
#   bin/capture.sh rapports/zenodo-21358842/build.log 'cd ~/work/z21358842 && sh lance_build.sh'
# Contexte de construction = build/ : le Containerfile et le requirements.txt livré. Archive l'image, relève son empreinte
# et la liste complète des versions résolues (pip freeze).
rm -rf build && mkdir build
cp Containerfile build/
cp "pkg/Replication package/requirements.txt" build/
podman build -t replab-biasvar -f build/Containerfile build
echo "code de sortie build : $?"
podman run --rm --network none --cap-drop all --security-opt no-new-privileges --read-only replab-biasvar python -c "import sys; print(sys.version)"
podman run --rm --network none --cap-drop all --security-opt no-new-privileges --read-only replab-biasvar pip freeze
mkdir -p ~/images
rm -f ~/images/zenodo-21358842.tar
podman save -o ~/images/zenodo-21358842.tar localhost/replab-biasvar
echo "code de sortie save : $?"
sha256sum ~/images/zenodo-21358842.tar
podman image inspect --format '{{.Id}}' localhost/replab-biasvar
