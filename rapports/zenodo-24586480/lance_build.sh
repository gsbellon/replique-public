#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp rapports/zenodo-24586480/lance_build.sh rapports/zenodo-24586480/Containerfile rapports/zenodo-24586480/pin_versions.R sd-92569:work/z24586480/
#   bin/capture.sh rapports/zenodo-24586480/build_v3.log 'cd ~/work/z24586480 && sh lance_build.sh'
# (build.log : première construction, sans épinglage des versions R ; build_v2.log : épinglage arrêté sur tibble ; build_v3.log : image d'exécution.)
# Contexte de construction = build/ : Containerfile, install_dependencies.R, requirements.txt et R_packages_tested.csv du paquet (copie intacte).
# Construit l'image, relève les versions résolues, archive l'image et relève son empreinte.
cd ~/work/z24586480 || exit 1
rm -rf build && mkdir build
cp Containerfile build/
cp pkg/Delayed_Retirement_Spain_Replication_v1.0.0/install_dependencies.R build/
cp pkg/Delayed_Retirement_Spain_Replication_v1.0.0/requirements.txt build/
cp pkg/Delayed_Retirement_Spain_Replication_v1.0.0/environment/R_packages_tested.csv build/
cp pin_versions.R build/
podman build -t replab-24586480 -f build/Containerfile build
echo "code de sortie build : $?"
podman run --rm --network none --cap-drop all --security-opt no-new-privileges --read-only --tmpfs /tmp -e HOME=/tmp localhost/replab-24586480 sh -c 'Rscript --version; python3 --version; cat /opt/freeze.txt; echo "--- écarts aux versions testées"; cat /opt/ecarts_versions.txt; echo "--- r_packages"; cat /opt/r_packages.txt'
mkdir -p ~/images
rm -f ~/images/zenodo-24586480.tar
podman save -o ~/images/zenodo-24586480.tar localhost/replab-24586480
echo "code de sortie save : $?"
sha256sum ~/images/zenodo-24586480.tar
podman image inspect --format '{{.Id}}' localhost/replab-24586480
