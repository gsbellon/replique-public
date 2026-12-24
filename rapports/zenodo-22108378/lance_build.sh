#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp rapports/zenodo-22108378/lance_build.sh rapports/zenodo-22108378/Containerfile sd-92569:work/z22108378/
#   bin/lance_detache.sh work/z22108378 lance_build.sh build_total.log
# Contexte de construction = build/ : Containerfile et renv.lock du paquet (copie du paquet livré, intact).
# Relève les versions résolues, archive l'image et relève son empreinte. Détaché : la construction compile des paquets R.
cd ~/work/z22108378 || exit 1
echo "DEBUT $(date -u +%Y-%m-%dT%H:%M:%SZ)"
rm -rf build && mkdir build
cp Containerfile build/
cp "pkg/Replication package/renv.lock" build/
podman build -t replab-22108378 -f build/Containerfile build
echo "code de sortie build : $?"
podman run --rm --network none --cap-drop all --security-opt no-new-privileges --read-only replab-22108378 Rscript -e 'print(R.version.string); ip <- installed.packages(); print(ip[order(ip[, "Package"]), c("Package", "Version")], quote = FALSE)'
mkdir -p ~/images
rm -f ~/images/zenodo-22108378.tar
podman save -o ~/images/zenodo-22108378.tar localhost/replab-22108378
echo "code de sortie save : $?"
sha256sum ~/images/zenodo-22108378.tar
podman image inspect --format '{{.Id}}' localhost/replab-22108378
echo "FIN $(date -u +%Y-%m-%dT%H:%M:%SZ)"
