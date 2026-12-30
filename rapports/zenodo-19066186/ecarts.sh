#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp rapports/zenodo-19066186/ecarts_nombres.py rapports/zenodo-19066186/ecarts.sh sd-92569:work/z19066186/
#   bin/capture.sh rapports/zenodo-19066186/ecarts.log 'cd ~/work/z19066186 && sh ecarts.sh'
P=pkg/03-replication-package/data/paper_tables
R=run4/output/tables
for spec in ca_diag_table:1 sudan_diag_table:1 ca_ppa_summary_table:1 sudan_ppa_summary_table:1 ca_sens_table:6 sudan_sens_table:6; do
  n=${spec%%:*}
  k=${spec##*:}
  echo "--- $n (clé : $k cellule(s))"
  python3 -I ecarts_nombres.py "$P/$n.tex" "$R/$n.tex" "$k"
done
