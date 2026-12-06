#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp rapports/zenodo-19182002/job.sh rapports/zenodo-19182002/lance_A.sh sd-92569:work/z19182002/
#   bin/lance_detache.sh work/z19182002 lance_A.sh run_A_total.log
# Exécution A (complète) : copie propre du paquet (pkg/ reste intact). Les seize programmes de Main.sh (README), dans
# un ordre qui met les plus longs en tête, sept à la fois (xargs -P 7 sur 8 coeurs, un fil Julia chacun, comme les
# Main-a…Main-f du paquet) ; puis, dans l'ordre du README, Main_figs_tables.sh, Supplement_figs_tables.sh et
# Numerical-illustration.R (image r-base:4.5.2 par empreinte) sur les CSV régénérés. Délai par programme : 5 h.
cd ~/work/z19182002 || exit 1
echo "DEBUT A $(date -u +%Y-%m-%dT%H:%M:%SZ)"
rm -rf runA logs/runA && mkdir runA
cp -a pkg/. runA/
M=replication_package_main_paper
S=replication_package_supplement
cat > jobs_A.txt <<EOF
opt11 NoncentralT-opt.jl --df1 11 --df2 10
opt26 NoncentralT-opt.jl --df1 26 --df2 25
opt51 NoncentralT-opt.jl --df1 51 --df2 50
sim2 Simulation-NonNormal.jl --d 2
sim3 Simulation-NonNormal.jl --d 3
sim4 Simulation-NonNormal.jl --d 4
opt101 NoncentralT-opt.jl --df1 101 --df2 100
sim1 Simulation-NonNormal.jl --d 1
pow2 Simulation-NonNormal-Power.jl --d 2
pow3 Simulation-NonNormal-Power.jl --d 3
pow4 Simulation-NonNormal-Power.jl --d 4
pow1 Simulation-NonNormal-Power.jl --d 1
opt251 NoncentralT-opt.jl --df1 251 --df2 250
opt501 NoncentralT-opt.jl --df1 501 --df2 500
opt1001 NoncentralT-opt.jl --df1 1001 --df2 1000
optInf NoncentralT-opt-Normal.jl
EOF
wc -l jobs_A.txt
xargs -P 7 -L 1 sh -c 'n=$1; shift; sh job.sh runA replication_package_main_paper 18000 $n julia "$@"' sh < jobs_A.txt
echo "MAIN FINI $(date -u +%Y-%m-%dT%H:%M:%SZ)"
for f in Figure3 Figure4 Figure5 Figure6 Figure7 Table1; do
  sh job.sh runA $M 3600 $f julia $f.jl
done
for f in Figure1S TableS1andS2; do
  sh job.sh runA $S 3600 $f julia $f.jl
done
t0=$(date +%s)
podman run --rm --network none --cap-drop all --security-opt no-new-privileges --read-only --tmpfs /tmp \
  -v "$HOME/work/z19182002/runA:/work:rw" -w "/work/$M" -e HOME=/tmp \
  docker.io/library/r-base@sha256:fe0a52868f4f0eef7808fd8ea226368c556a6af1357867dec355682e279b716b \
  timeout 600 Rscript Numerical-illustration.R > logs/runA/R.out 2> logs/runA/R.err
echo "runA R code $? durée $(( $(date +%s) - t0 )) s"
echo "FIN A $(date -u +%Y-%m-%dT%H:%M:%SZ)"
