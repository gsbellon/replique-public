#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp rapports/zenodo-25537437/lance_run.sh sd-92569:work/z25537437/
#   bin/capture.sh rapports/zenodo-25537437/run_total.log 'cd ~/work/z25537437 && sh lance_run.sh'
# Image : rocker/r-ver par empreinte (R 4.3.2), sans paquet ajouté. Archive de l'image : ~/images/zenodo-25537437.tar.
# Exécute `Rscript R/run_all.R` (README) sur deux copies propres du paquet (run1, run2), sans réseau, sans capacité,
# racine en lecture seule, seule la copie montée en écriture. pkg/ reste intact. Deux exécutions successives.
IMG=docker.io/rocker/r-ver@sha256:8b25859fbf21a7075bbc2285ebfe06bb8a14dd83e4576df11ff46f14a8620636
cd ~/work/z25537437 || exit 1
echo "DEBUT $(date -u +%Y-%m-%dT%H:%M:%SZ)"
podman image exists "$IMG" || podman pull "$IMG"
echo "code pull/exists : $?"
podman run --rm --network none --cap-drop all --security-opt no-new-privileges --read-only "$IMG" Rscript -e 'print(R.version.string); print(rownames(installed.packages()))'
mkdir -p ~/images
rm -f ~/images/zenodo-25537437.tar
podman save -o ~/images/zenodo-25537437.tar "$IMG"
echo "code save : $?"
sha256sum ~/images/zenodo-25537437.tar
podman image inspect --format '{{.Id}}' "$IMG"
rm -rf run1 run2 && mkdir run1 run2
for r in run1 run2; do
  cp -a pkg/Replication_package_WEM/. $r/
  t0=$(date +%s)
  podman run --rm --network none --cap-drop all --security-opt no-new-privileges --read-only --tmpfs /tmp -v $HOME/work/z25537437/$r:/work:rw -w /work -e HOME=/tmp "$IMG" timeout 3000 Rscript R/run_all.R > $r.out.log 2>&1
  echo "$r : code $?  durée $(( $(date +%s) - t0 )) s"
  tail -n 25 $r.out.log
done
echo "FIN $(date -u +%Y-%m-%dT%H:%M:%SZ)"
