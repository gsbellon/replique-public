#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp rapports/zenodo-21358842/lance_build_corr.sh rapports/zenodo-21358842/Containerfile.corr sd-92569:work/z21358842/
#   bin/capture.sh rapports/zenodo-21358842/build_corr.log 'cd ~/work/z21358842 && sh lance_build_corr.sh'
# Image corrigée = replab-biasvar + matplotlib-inline 0.1.6 (Containerfile.corr). Archive l'image, relève l'empreinte et pip freeze.
rm -rf buildc && mkdir buildc
cp Containerfile.corr buildc/Containerfile
podman build -t replab-biasvar-corr -f buildc/Containerfile buildc
echo "code de sortie build : $?"
podman run --rm --network none --cap-drop all --security-opt no-new-privileges --read-only replab-biasvar-corr pip freeze
rm -f ~/images/zenodo-21358842-corr.tar
podman save -o ~/images/zenodo-21358842-corr.tar localhost/replab-biasvar-corr
echo "code de sortie save : $?"
sha256sum ~/images/zenodo-21358842-corr.tar
podman image inspect --format '{{.Id}}' localhost/replab-biasvar-corr
