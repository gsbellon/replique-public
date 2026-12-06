#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp rapports/zenodo-19182002/job.sh rapports/zenodo-19182002/lance_B.sh sd-92569:work/z19182002/
#   bin/capture.sh rapports/zenodo-19182002/run_B.log 'cd ~/work/z19182002 && sh lance_B.sh'
# Exécution B (courte) : copie propre du paquet (pkg/ reste intact), puis dans l'ordre du README, sur les CSV livrés :
# Main_figs_tables.sh, Supplement_figs_tables.sh, Numerical-illustration.R (image r-base:4.5.2 par empreinte).
cd ~/work/z19182002 || exit 1
echo "DEBUT B $(date -u +%Y-%m-%dT%H:%M:%SZ)"
rm -rf runB logs/runB && mkdir runB
cp -a pkg/. runB/
M=replication_package_main_paper
S=replication_package_supplement
for f in Figure3 Figure4 Figure5 Figure6 Figure7 Table1; do
  sh job.sh runB $M 3600 $f julia $f.jl
done
for f in Figure1S TableS1andS2; do
  sh job.sh runB $S 3600 $f julia $f.jl
done
t0=$(date +%s)
podman run --rm --network none --cap-drop all --security-opt no-new-privileges --read-only --tmpfs /tmp \
  -v "$HOME/work/z19182002/runB:/work:rw" -w "/work/$M" -e HOME=/tmp \
  docker.io/library/r-base@sha256:fe0a52868f4f0eef7808fd8ea226368c556a6af1357867dec355682e279b716b \
  timeout 600 Rscript Numerical-illustration.R > logs/runB/R.out 2> logs/runB/R.err
echo "runB R code $? durée $(( $(date +%s) - t0 )) s"
echo "FIN B $(date -u +%Y-%m-%dT%H:%M:%SZ)"
