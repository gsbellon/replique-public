#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp bin/compare_txt.py rapports/zenodo-19066186/compare.sh sd-92569:work/z19066186/
#   bin/capture.sh rapports/zenodo-19066186/compare.log 'cd ~/work/z19066186 && sh compare.sh'
# Compare, par le comparateur commun (--rtol 1e-6 --atol 1e-9, critère du contrat écrit dans CRITERE.md avant l'exécution),
# chaque table .tex livrée (pkg/03-replication-package/data/paper_tables/) à son homologue régénéré (run4/output/tables/,
# run4 = exécution dans l'image corrigée -corr2, voir lance_run4.sh ; run1 = paquet tel que livré, échec, run1_livre.log),
# puis cmp à titre d'information. Figures et journaux hors verdict (CRITERE.md) : sha256sum des figures seulement.
P=pkg/03-replication-package
for n in ca_diag_table ca_sens_table ca_ppa_summary_table sudan_diag_table sudan_sens_table sudan_ppa_summary_table; do
  echo "--- $n.tex (compare_txt.py --rtol 1e-6 --atol 1e-9)"
  python3 -I compare_txt.py --rtol 1e-6 --atol 1e-9 "$P/data/paper_tables/$n.tex" "run4/output/tables/$n.tex"
  echo "code compare_txt : $?"
  cmp "$P/data/paper_tables/$n.tex" "run4/output/tables/$n.tex"
  echo "code cmp : $?"
done
echo "=== fichiers de output/tables régénérés"
ls -l run4/output/tables
echo "=== figures régénérées (sha256sum, information ; hors verdict)"
sha256sum run4/output/figures/*
echo "=== journaux régénérés"
ls -l run4/output/logs
