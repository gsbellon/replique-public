#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp bin/compare_csv.py rapports/zenodo-23377524/compare_partiel.sh sd-92569:work/z23377524/
#   bash bin/capture.sh rapports/zenodo-23377524/compare_partiel.log 'ssh sd-92569 "cd ~/work/z23377524 && sh compare_partiel.sh"'
# Comparaison après FIN-PARTIEL 4-8 (CRITERE.md) : les trois CSV de l'étape 8, référence pkg/results/, régénéré run/results/,
# comparateur commun, critère du contrat (--rtol 1e-6 --atol 1e-9). Les étapes 2-3 sont encore en cours.
cd ~/work/z23377524 || exit 1
for f in grid_table.csv eqm_table.csv dense_K10_lambda092.csv; do
  echo "=== $f"
  python3 -I compare_csv.py --rtol 1e-6 --atol 1e-9 pkg/results/$f run/results/$f
  echo "code $?"
done
