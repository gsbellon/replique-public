#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp rapports/zenodo-25537437/lance_run_corrige.sh rapports/zenodo-25537437/test_coerenza_stub.R sd-92569:work/z25537437/
#   bin/capture.sh rapports/zenodo-25537437/run_corrige.log 'cd ~/work/z25537437 && sh lance_run_corrige.sh'
# Section « Hors paquet » : même image, mêmes options que lance_run.sh ; copie propre du paquet (corr1, corr2) à laquelle
# on ajoute seulement tests/test_coerenza.R (test_coerenza_stub.R, fonctions de test sans effet). Le reste du paquet est intact.
IMG=docker.io/rocker/r-ver@sha256:8b25859fbf21a7075bbc2285ebfe06bb8a14dd83e4576df11ff46f14a8620636
cd ~/work/z25537437 || exit 1
echo "DEBUT $(date -u +%Y-%m-%dT%H:%M:%SZ)"
rm -rf corr1 corr2 && mkdir corr1 corr2
for r in corr1 corr2; do
  cp -a pkg/Replication_package_WEM/. $r/
  mkdir $r/tests
  cp test_coerenza_stub.R $r/tests/test_coerenza.R
  t0=$(date +%s)
  podman run --rm --network none --cap-drop all --security-opt no-new-privileges --read-only --tmpfs /tmp -v $HOME/work/z25537437/$r:/work:rw -w /work -e HOME=/tmp "$IMG" timeout 3000 Rscript R/run_all.R > $r.out.log 2>&1
  echo "$r : code $?  durée $(( $(date +%s) - t0 )) s"
  tail -n 40 $r.out.log
done
echo "FIN $(date -u +%Y-%m-%dT%H:%M:%SZ)"
