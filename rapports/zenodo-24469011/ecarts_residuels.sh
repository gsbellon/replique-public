#!/bin/bash
# Quels CSV restent différents à rtol 1e-9 puis 1e-6 quand atol vaut 0 (information : le critère du 6 ter ajoute atol 1e-9) ; détail des cellules.
# Lignes d'appel (depuis la racine du dépôt) :
#   scp rapports/zenodo-24469011/ecarts_residuels.sh sd-92569:work/z24469011/
#   bash bin/capture.sh rapports/zenodo-24469011/ecarts_residuels.log 'cd ~/work/z24469011 && bash ecarts_residuels.sh'
cd "$HOME/work/z24469011" || exit 2
P=pkg/src/data_and_code_v8
R=run/data_and_code_v8
for tol in 1e-9 1e-6; do
  for f in $(cd $P && find main_results timing_reanalysis revision_analyses -name '*.csv' | sort); do
    if ! python3 -I compare_csv.py --rtol $tol --atol 0 "$P/$f" "$R/$f" > /tmp/er.txt 2>&1; then
      echo "== rtol $tol atol 0 : $f"
      head -n 8 /tmp/er.txt
    fi
  done
done
