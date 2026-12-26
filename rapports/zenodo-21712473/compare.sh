#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp bin/compare_csv.py bin/compare_json.py bin/compare_txt.py rapports/zenodo-21712473/compare.sh sd-92569:work/z21712473/
#   bin/capture.sh rapports/zenodo-21712473/compare.log 'cd ~/work/z21712473 && sh compare.sh'
# Compare, par les comparateurs communs (--rtol 1e-6 --atol 1e-9, critère de CRITERE.md écrit avant l'exécution),
# chaque fichier régénéré (run1/) à son homologue livré (pkg/3-replication-package/, intact) ; binaires par cmp.
P=pkg/3-replication-package
R=run1
echo "=== CSV"
for rel in outputs/simulation/final_table_simulation.csv outputs/application/final_table_application.csv \
  outputs/application/final_table_application_fullsample.csv data/simulation/simulation_fixed_populations.csv \
  data/simulation/simulation_fixed_populations_codebook.csv data/application/intermediate_analysis_ready/selected_schools_drawS100.csv; do
  echo "--- $rel"
  python3 -I compare_csv.py --rtol 1e-6 --atol 1e-9 "$P/$rel" "$R/$rel" | tail -n 14
  cmp "$P/$rel" "$R/$rel"; echo "cmp : code $?"
done
echo "=== JSON"
rel=outputs/simulation/simulation_run_metadata.json
python3 -I compare_json.py --rtol 1e-6 --atol 1e-9 "$P/$rel" "$R/$rel" | tail -n 14
cmp "$P/$rel" "$R/$rel"; echo "cmp : code $?"
echo "=== Texte"
for rel in outputs/simulation/final_table_simulation.tex outputs/application/final_table_application.tex \
  outputs/application/final_table_application_fullsample.tex outputs/application/application_design_metadata_drawS100.txt; do
  echo "--- $rel"
  python3 -I compare_txt.py --rtol 1e-6 --atol 1e-9 "$P/$rel" "$R/$rel" | tail -n 14
  cmp "$P/$rel" "$R/$rel"; echo "cmp : code $?"
done
echo "=== Binaires (octet par octet)"
for rel in outputs/simulation/simulation_results.pkl outputs/simulation/simulation_run_metadata.pkl \
  data/simulation/simulation_fixed_populations.dta data/application/intermediate_analysis_ready/selected_schools_drawS100.dta; do
  echo "--- $rel"
  cmp "$P/$rel" "$R/$rel"; echo "cmp : code $?"
  sha256sum "$P/$rel" "$R/$rel"
done
echo "=== Fichiers livrés absents ou ajoutés après exécution"
(cd "$P" && find . -type f | sort) > /tmp/livres_21712473.txt
(cd "$R" && find . -type f | sort) > /tmp/regen_21712473.txt
diff /tmp/livres_21712473.txt /tmp/regen_21712473.txt
echo "code diff listes : $?"
echo "=== Journaux d'exécution"
for f in logs/*.log; do echo "--- $f"; tail -n 8 "$f"; done
