#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp bin/compare_csv.py bin/compare_txt.py rapports/zenodo-21030557/compare_sim102.sh sd-92569:work/z21030557/
#   bin/capture.sh rapports/zenodo-21030557/compare_sim102.log 'cd ~/work/z21030557 && sh compare_sim102.sh'
# Compare, par les comparateurs communs (--rtol 1e-6 --atol 1e-9, critère de CRITERE.md), la sortie de
# l'expérience de simulation 102 régénérée (run3) à celle du paquet livré (pkg/replication-package, intact).
D=results/simulations/102_properties_rcf_goldi_svar_mispecified
P=pkg/replication-package
echo "=== summary.csv"
python3 -I compare_csv.py --rtol 1e-6 --atol 1e-9 "$P/$D/summary.csv" "run3/$D/summary.csv"
echo "code compare_csv : $?"
echo "=== summary.txt"
python3 -I compare_txt.py --rtol 1e-6 --atol 1e-9 "$P/$D/summary.txt" "run3/$D/summary.txt"
echo "code compare_txt : $?"
echo "=== cmp"
cmp "$P/$D/summary.csv" "run3/$D/summary.csv"; echo "cmp summary.csv : code $?"
cmp "$P/$D/summary.txt" "run3/$D/summary.txt"; echo "cmp summary.txt : code $?"
echo "=== results.csv (livré ?)"
ls -l "$P/$D/" "run3/$D/"
