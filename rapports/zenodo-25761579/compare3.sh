#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp bin/compare_json.py rapports/zenodo-25761579/compare3.sh sd-92569:work/z25761579/
#   bin/capture.sh rapports/zenodo-25761579/compare3.log 'cd ~/work/z25761579 && sh compare3.sh'
# Compare, par le comparateur commun (--rtol 1e-6 --atol 1e-9, critère de CRITERE.md et son addendum du 2026-12-30),
# chaque JSON écrit par la troisième exécution (run3/, JSON livrés supprimés avant) à son homologue livré (zip/code/, intact).
P=zip/code
R=run3
for n in results_table1 results_table2 results_table3; do
  echo "--- $n.json"
  python3 -I compare_json.py --rtol 1e-6 --atol 1e-9 "$P/$n.json" "$R/$n.json"
  echo "code compare_json : $?"
  cmp "$P/$n.json" "$R/$n.json"
  echo "code cmp : $?"
done
sha256sum $P/results_table*.json $R/results_table*.json
ls -l --time-style=full-iso $R/results_table*.json
