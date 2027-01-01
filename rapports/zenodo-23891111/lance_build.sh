#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp rapports/zenodo-23891111/lance_build.sh rapports/zenodo-23891111/Containerfile sd-92569:work/z23891111/
#   bash bin/lance_detache.sh work/z23891111 lance_build.sh build_total.log
# Contexte de construction = build/ : le Containerfile et les Project.toml/Manifest.toml livrés de monetary_policy/. Relève les
# versions résolues (Pkg.status -m), archive l'image, relève son empreinte. `FIN` en dernière ligne.
cd ~/work/z23891111 || exit 1
echo "DEBUT $(date -u +%Y-%m-%dT%H:%M:%SZ)"
rm -rf build && mkdir build
cp Containerfile build/
cp zip/Replication_Package/All/monetary_policy/Project.toml zip/Replication_Package/All/monetary_policy/Manifest.toml build/
podman build -t replab-mrr -f build/Containerfile build
echo "code de sortie build : $?"
podman run --rm --network none --cap-drop all --security-opt no-new-privileges --read-only --tmpfs /tmp --tmpfs /opt/depot/logs -e HOME=/tmp localhost/replab-mrr julia --project=/opt/proj -e 'import Pkg; println(VERSION); Pkg.status(mode=Pkg.PKGMODE_MANIFEST)'
mkdir -p ~/images
rm -f ~/images/zenodo-23891111.tar
podman save -o ~/images/zenodo-23891111.tar localhost/replab-mrr
echo "code de sortie save : $?"
sha256sum ~/images/zenodo-23891111.tar
podman image inspect --format '{{.Id}}' localhost/replab-mrr
echo "FIN $(date -u +%Y-%m-%dT%H:%M:%SZ)"
