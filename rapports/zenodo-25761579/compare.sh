#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp bin/compare_json.py rapports/zenodo-25761579/compare.sh sd-92569:work/z25761579/
#   bin/capture.sh rapports/zenodo-25761579/compare.log 'cd ~/work/z25761579 && sh compare.sh'
# Compare, par le comparateur commun (--rtol 1e-6 --atol 1e-9, critère de CRITERE.md écrit avant l'exécution), chaque JSON régénéré
# (run1/, puis run2/) à son homologue livré (zip/code/, intact), puis run1 contre run2 (tolérance nulle) et sha256sum.
P=zip/code
for R in run1 run2; do
  echo "################ $R contre le livré"
  for n in results_table1 results_table2 results_table3; do
    echo "--- $n.json"
    python3 -I compare_json.py --rtol 1e-6 --atol 1e-9 "$P/$n.json" "$R/$n.json"
    echo "code compare_json : $?"
    cmp "$P/$n.json" "$R/$n.json"
    echo "code cmp : $?"
  done
done
echo "################ run1 contre run2 (tolérance nulle)"
for n in results_table1 results_table2 results_table3; do
  python3 -I compare_json.py --rtol 0 --atol 0 run1/$n.json run2/$n.json
  echo "$n : code compare_json $?"
done
sha256sum $P/results_table*.json run1/results_table*.json run2/results_table*.json
echo "=== journaux"
ls -l logs
