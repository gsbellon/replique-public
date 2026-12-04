#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp bin/compare_csv.py rapports/zenodo-24021488/compare.sh sd-92569:work/z24021488/
#   bin/capture.sh rapports/zenodo-24021488/compare.log 'cd ~/work/z24021488 && sh compare.sh'
# Livré = pkg/Replication package/expected_output ; régénéré = runA (route 1). Critère : CRITERE.md.
cd ~/work/z24021488 || exit 1
L="pkg/Replication package/expected_output"
echo "=== application_table.csv : comparateur commun, rtol 1e-6 atol 1e-9"
python3 -I compare_csv.py --rtol 1e-6 --atol 1e-9 "$L/Application/application_table.csv" runA/Application/application_table.csv
echo "=== application_table.csv : égalité exacte et octets"
python3 -I compare_csv.py "$L/Application/application_table.csv" runA/Application/application_table.csv | tail -2
cmp "$L/Application/application_table.csv" runA/Application/application_table.csv && echo "cmp : identique"
for f in rmse_table rej_prob_table acceptance_prob_table; do
  echo "=== $f.tex"
  cmp "$L/Simulations/$f.tex" runA/Simulations/$f.tex && echo "cmp : identique"
  diff -q --strip-trailing-cr "$L/Simulations/$f.tex" runA/Simulations/$f.tex && echo "diff --strip-trailing-cr : identique"
  sha256sum "$L/Simulations/$f.tex" runA/Simulations/$f.tex
done
for f in durables nondurables food engel_hist; do
  echo "=== $f.png (image, hors verdict, information)"
  cmp "$L/Application/$f.png" runA/Application/$f.png && echo "cmp : identique" || echo "cmp : octets différents"
  sha256sum "$L/Application/$f.png" runA/Application/$f.png
done
echo "=== expected_output intact dans runA (cmp récursif contre le livré)"
diff -rq "$L" runA/expected_output && echo "expected_output : identique au livré"
echo "=== fichiers nouveaux ou modifiés dans runA par rapport au livré"
diff -rq "pkg/Replication package" runA
