#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp bin/compare_csv.py rapports/zenodo-25408581/compare.sh sd-92569:work/z25408581/
#   bin/capture.sh rapports/zenodo-25408581/compare.log 'cd ~/work/z25408581 && sh compare.sh'
# Compare, par le comparateur commun (--rtol 1e-6 --atol 1e-9, critère de CRITERE.md écrit avant l'exécution),
# chaque fichier régénéré (run1/, puis run2/) à son homologue livré (pkg/AEL_Replication/, intact) ;
# table_rows.tex et le PDF (information) par cmp. Puis run1 contre run2 (tolérance nulle). Contrôles de somme du paquet : logs/.
P=pkg/AEL_Replication
for R in run1 run2; do
  echo "################ $R contre le livré"
  echo "--- release_panel.csv (livré) contre rebuilt_panel.csv (régénéré, étape 2)"
  python3 -I compare_csv.py --rtol 1e-6 --atol 1e-9 "$P/release_panel.csv" "$R/rebuilt_panel.csv" | tail -n 12
  cmp "$P/release_panel.csv" "$R/rebuilt_panel.csv"; echo "cmp panel : code $?"
  for rel in Results/estimates.csv Results/headline_decomposition.csv; do
    echo "--- $rel"
    python3 -I compare_csv.py --rtol 1e-6 --atol 1e-9 "$P/$rel" "$R/$rel" | tail -n 12
    cmp "$P/$rel" "$R/$rel"; echo "cmp $rel : code $?"
  done
  echo "--- Results/table_rows.tex"
  cmp "$P/Results/table_rows.tex" "$R/Results/table_rows.tex"; echo "cmp table_rows.tex : code $?"
  echo "--- Results/cpi_yield_sensitivity.pdf (hors verdict, information)"
  cmp "$P/Results/cpi_yield_sensitivity.pdf" "$R/Results/cpi_yield_sensitivity.pdf"; echo "cmp pdf : code $?"
  sha256sum "$P/Results/cpi_yield_sensitivity.pdf" "$R/Results/cpi_yield_sensitivity.pdf"
  echo "=== Fichiers livrés absents ou ajoutés après exécution"
  (cd "$P" && find . -type f | sort) > /tmp/livres_$R.txt
  (cd "$R" && find . -type f | sort) > /tmp/regen_$R.txt
  diff /tmp/livres_$R.txt /tmp/regen_$R.txt
  echo "code diff listes : $?"
done
echo "################ run1 contre run2 (tolérance nulle)"
for rel in rebuilt_panel.csv Results/estimates.csv Results/headline_decomposition.csv; do
  echo "--- $rel"
  python3 -I compare_csv.py --rtol 0 --atol 0 run1/"$rel" run2/"$rel" | tail -n 2
done
cmp run1/Results/table_rows.tex run2/Results/table_rows.tex; echo "cmp table_rows run1/run2 : code $?"
cmp run1/Results/cpi_yield_sensitivity.pdf run2/Results/cpi_yield_sensitivity.pdf; echo "cmp pdf run1/run2 : code $?"
echo "=== Contrôles de somme du paquet (logs/)"
for f in logs/*.log; do echo "--- $f"; cat "$f"; done
