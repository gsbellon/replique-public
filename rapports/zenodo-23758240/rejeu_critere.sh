#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp bin/compare_csv.py sd-92569:work/z23758240/compare_csv_commun.py
#   scp rapports/zenodo-23758240/rejeu_critere.sh sd-92569:work/z23758240/
#   bin/capture.sh rapports/zenodo-23758240/rejeu_critere.log 'cd ~/work/z23758240 && sh rejeu_critere.sh'
# Critère par défaut de l'article 6 ter : --rtol 1e-6 --atol 1e-9, sur les cinq CSV de results/.
P=pkg/autoscaling-sensitivity-study/results
R=run/results
for f in overall_means_bursty overall_means_control paired_vs_reactive raw_results summary_medians; do
  echo "== $f.csv"
  python3 -I compare_csv_commun.py --rtol 1e-6 --atol 1e-9 $P/$f.csv $R/$f.csv
  echo "code $?"
done
