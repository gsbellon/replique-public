#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp rapports/zenodo-24498719/lance_run.sh sd-92569:work/z24498719/
#   bash bin/lance_detache.sh work/z24498719 lance_run.sh run_total.log
# Relevé : bash bin/capture.sh rapports/zenodo-24498719/run.log 'cat ~/work/z24498719/run_total.log'
# Commandes documentées par le README du paquet, variante (b) (données dérivées livrées), dans deux copies du paquet :
#   runA : run_ijpas_r2 all (environ 3 h), puis clipgrid indpooled, puis r2_crosscheck (lit docs/ijpas_r2.json régénéré) ;
#   runB : r1_passes analyse, r1_heldout analyse, run_tracka_tables, pytest tests.
# Image replab-ijpas, sans réseau, sans capacité, racine en lecture seule, deux fils (le README dit « two cores »).
# L'original reste intact dans pkg/ pour la comparaison. Chaque étape est bornée à 5 h.
P=beatsbywoni-post-goal-technical-performance-499b4bc
prepare() {
  rm -rf "$1" && mkdir "$1"
  cp -a "pkg/$P/." "$1/"
  mkdir -p "$1/data/features" "$1/data/interim" "$1/data/raw" "$1/docs"
  cp "$1"/data/derived/*football*_long.parquet "$1/data/features/"
  cp "$1"/data/derived/goal_ledger*.parquet "$1"/data/derived/match_stage*.json "$1"/data/derived/passes_unpressured_short.parquet "$1"/data/derived/football_venue.json "$1"/data/derived/match_list.json "$1/data/interim/"
  cp "$1/results/R1/ijpas_r1_goals.json" "$1/docs/"
}
pod() {
  # pod <répertoire> <commande...>
  D="$1"; shift
  podman run --rm --network none --cap-drop all --security-opt no-new-privileges --read-only --tmpfs /tmp \
    -v "$PWD/$D:/work:rw" -w /work -e HOME=/tmp -e MPLCONFIGDIR=/tmp -e PYTHONDONTWRITEBYTECODE=1 \
    -e OPENBLAS_NUM_THREADS=2 -e OMP_NUM_THREADS=2 -e MKL_NUM_THREADS=2 \
    localhost/replab-ijpas timeout 18000 "$@"
}
etape() {
  # etape <répertoire> <nom> <commande...> : mesure la durée et le code de chaque étape
  D="$1"; N="$2"; shift; shift
  t0=$(date +%s)
  echo "[$D] début $N : $(date -u +%Y-%m-%dT%H:%M:%SZ)"
  pod "$D" "$@" > "$D.$N.out" 2>&1
  echo "[$D] code $N : $? ; durée (s) : $(( $(date +%s) - t0 ))"
  tail -c 600 "$D.$N.out"
}
date -u +%Y-%m-%dT%H:%M:%SZ
nproc
prepare runA
prepare runB
(
  etape runA all python3 -m analysis.momentum.run_ijpas_r2 all
  etape runA clipgrid_indpooled python3 -m analysis.momentum.run_ijpas_r2 clipgrid indpooled
  etape runA crosscheck python3 -m analysis.momentum.r2_crosscheck
  echo "FIN runA"
) > suiteA.log 2>&1 &
(
  etape runB passes python3 -m analysis.momentum.r1_passes analyse
  etape runB heldout python3 -m analysis.momentum.r1_heldout analyse
  etape runB tracka python3 -m analysis.momentum.run_tracka_tables
  etape runB pytest python3 -m pytest -p no:cacheprovider tests
  echo "FIN runB"
) > suiteB.log 2>&1 &
wait
cat suiteA.log suiteB.log
date -u +%Y-%m-%dT%H:%M:%SZ
echo "FIN"
