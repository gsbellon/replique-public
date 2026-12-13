#!/bin/bash
# Compare les JSON régénérés (runA/docs, runB/docs) aux JSON livrés (pkg/.../results) par bin/compare_json.py sous le
# critère du 6 ter (CRITERE.md) : --rtol 1e-6 --atol 1e-9, toutes les différences détaillées, un fichier par paire dans cmp/.
# Rien n'est ignoré : `date` et `versions` sortent comme différences, le rapport les nomme.
# Lignes d'appel (depuis la racine du dépôt) :
#   scp bin/compare_json.py rapports/zenodo-24498719/compare.sh sd-92569:work/z24498719/
#   bash bin/capture.sh rapports/zenodo-24498719/compare.log 'cd ~/work/z24498719 && bash compare.sh'
B="$HOME/work/z24498719"
R="$B/pkg/beatsbywoni-post-goal-technical-performance-499b4bc/results"
rm -rf "$B/cmp" && mkdir -p "$B/cmp"
cd "$B" || exit 2
cmpj() {
  # cmpj <livré> <régénéré> <nom>
  python3 -I "$B/compare_json.py" --rtol 1e-6 --atol 1e-9 --max-detail 0 "$1" "$2" > "$B/cmp/$3.txt" 2>&1
  echo "$3 : $(tail -n 1 "$B/cmp/$3.txt") ; $(wc -l < "$B/cmp/$3.txt") lignes"
}
cmpj "$R/R2/ijpas_r2.json" runA/docs/ijpas_r2.json ijpas_r2
cmpj "$R/R1/ijpas_r2_crosscheck.json" runA/docs/ijpas_r2_crosscheck.json ijpas_r2_crosscheck
cmpj "$R/R1/ijpas_r2_passes.json" runB/docs/ijpas_r2_passes.json ijpas_r2_passes
cmpj "$R/R1/ijpas_r2_heldout.json" runB/docs/ijpas_r2_heldout.json ijpas_r2_heldout
cmpj "$R/R2/tracka_tables.json" runB/docs/tracka_tables.json tracka_tables
sha256sum "$R/R2/ijpas_r2.json" runA/docs/ijpas_r2.json "$R/R1/ijpas_r2_crosscheck.json" runA/docs/ijpas_r2_crosscheck.json "$R/R1/ijpas_r2_passes.json" runB/docs/ijpas_r2_passes.json "$R/R1/ijpas_r2_heldout.json" runB/docs/ijpas_r2_heldout.json "$R/R2/tracka_tables.json" runB/docs/tracka_tables.json
