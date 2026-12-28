#!/bin/sh
# Exécuté DANS le conteneur par lance_run.sh (monté en /scripts, lecture seule) ; répertoire courant : /work (copie du paquet).
# Chaque étape : code de sortie et durée au journal. Étapes et ordre fixés dans CRITERE.md avant exécution.
export PYTHONDONTWRITEBYTECODE=1 MPLCONFIGDIR=/tmp FAST=1 OMP_NUM_THREADS=2 OPENBLAS_NUM_THREADS=2 MKL_NUM_THREADS=2 NPROC=6
step() {  # step <délai s> <nom> <commande...>
  t=$1; n=$2; shift 2
  s=$(date +%s)
  echo "== ETAPE $n : $* (DEBUT $(date -u +%Y-%m-%dT%H:%M:%SZ))"
  timeout "$t" "$@" > "/tmp/$n.out" 2>&1
  rc=$?
  echo "-- ETAPE $n code $rc durée $(( $(date +%s) - s )) s"
  tail -n 15 "/tmp/$n.out"
}
touch /tmp/repere
sleep 2
export OMP_NUM_THREADS=8 OPENBLAS_NUM_THREADS=8
step 3600 main python -X utf8 code/main_analysis_v1.py main 0 results/main_estimates_v1.csv
step 3600 event python -X utf8 code/event_study_v1.py
O=results/expansion/ext_v1
C=data/pull/flex_country_hour_expansion_v1.csv
rm -f $O/main_estimates.csv $O/event_study.csv $O/wild.csv $O/split.csv
step 3600 x_main python -X utf8 code/ext_analysis_v1.py main $C $O
step 3600 x_event python -X utf8 code/ext_analysis_v1.py event $C $O
step 7200 x_wild python -X utf8 code/ext_analysis_v1.py wild $C $O
step 7200 x_split python -X utf8 code/ext_analysis_v1.py split $C $O
export OMP_NUM_THREADS=2 OPENBLAS_NUM_THREADS=2
for s in fresh_r1_numbers fresh_r2_checks fresh_r2_numbers fresh_r3_numbers fresh_r4_numbers fresh_r5_text_numbers fresh_r6_numbers fresh_close_numbers fresh_ext_numbers fresh1209_support_v1 fresh1209_numbers fresh1209_r2_ties fresh1209_r4_holm ext1210_numbers eb71_numbers; do
  step 1800 "n_$s" python -X utf8 code/$s.py
done
step 1800 verify python -X utf8 code/eb71_verify.py tables.md
step 1800 fig python -X utf8 code/fig_event_study_EB_v7_1.py results
echo "FIN_IN $(date -u +%Y-%m-%dT%H:%M:%SZ)"
find . -type f -newer /tmp/repere -not -path '*/__pycache__/*' | sort > /work/.ecrits.txt
wc -l /work/.ecrits.txt
