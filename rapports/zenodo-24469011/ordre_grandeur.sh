#!/bin/bash
# Ordre de grandeur des écarts d'octets (information, hors critère) : pour une grille de tolérances relatives (atol 0),
# nombre de CSV (39) et JSON (1) que les comparateurs communs déclarent identiques ; puis la nature des écarts du run_log.
# Lignes d'appel (depuis la racine du dépôt) :
#   scp rapports/zenodo-24469011/ordre_grandeur.sh sd-92569:work/z24469011/
#   bash bin/capture.sh rapports/zenodo-24469011/ordre_grandeur.log 'cd ~/work/z24469011 && bash ordre_grandeur.sh'
cd "$HOME/work/z24469011" || exit 2
P=pkg/src/data_and_code_v8
R=run/data_and_code_v8
for tol in 0 1e-15 1e-13 1e-12 1e-11 1e-9 1e-6; do
  ok=0; n=0; pires=""
  for f in $(cd $P && find main_results timing_reanalysis revision_analyses -name '*.csv' | sort); do
    n=$((n+1))
    if python3 -I compare_csv.py --rtol $tol --atol 0 "$P/$f" "$R/$f" > /tmp/og.txt 2>&1; then ok=$((ok+1)); else pires="$pires $(basename $f)"; fi
  done
  python3 -I compare_json.py --rtol $tol --atol 0 --max-detail 0 $P/main_results/analysis_summary_final.json $R/main_results/analysis_summary_final.json > /tmp/ogj.txt 2>&1 && j=identique || j=differe
  echo "rtol $tol atol 0 : CSV $ok/$n identiques ; JSON $j"
  [ "$tol" = 1e-11 ] && echo "   CSV encore différents à 1e-11 :$pires"
done
echo "== détail à rtol 0 : Table_1 (50 premières différences au plus)"
python3 -I compare_csv.py --rtol 0 --atol 0 $P/main_results/Table_1_predictive_feedback_results.csv $R/main_results/Table_1_predictive_feedback_results.csv | head -n 12
echo "== run_log.txt (CR retirés) : diff livré / sortie standard de 02"
diff <(tr -d '\r' < $P/main_results/run_log.txt) <(tr -d '\r' < run/s02.stdout) | head -n 20
