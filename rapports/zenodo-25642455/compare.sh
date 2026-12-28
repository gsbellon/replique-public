#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp bin/compare_csv.py bin/compare_json.py rapports/zenodo-25642455/compare.sh sd-92569:work/z25642455/
#   bin/capture.sh rapports/zenodo-25642455/compare.log 'cd ~/work/z25642455 && sh compare.sh'
# Compare, par les comparateurs communs (--rtol 1e-6 --atol 1e-9, critère de CRITERE.md écrit avant l'exécution),
# chaque fichier de data/ régénéré (run1/output/data, puis run2) à son homologue livré (pkg/data, intact).
# checks.json : comparé en entier (les trois contrôles d'arrondi sortent comme écarts, à juger contre leurs bornes au rapport).
# Les PNG (hors verdict, information) par cmp. Puis run1 contre run2 (tolérance nulle).
P=pkg
for R in run1 run2; do
  echo "################ $R contre le livré"
  for f in $(cd $P/data && ls | sort); do
    echo "--- data/$f"
    case "$f" in
      *.csv) python3 -I compare_csv.py --rtol 1e-6 --atol 1e-9 "$P/data/$f" "$R/output/data/$f" | tail -n 12 ;;
      *.json) python3 -I compare_json.py --rtol 1e-6 --atol 1e-9 "$P/data/$f" "$R/output/data/$f" | tail -n 20 ;;
    esac
    cmp "$P/data/$f" "$R/output/data/$f"; echo "cmp data/$f : code $?"
  done
  echo "=== Fichiers de data/ et figures/ : livrés contre régénérés (listes)"
  (cd $P && find data figures -type f | sort) > /tmp/livres_$R.txt
  (cd $R/output && find data figures -type f | sort) > /tmp/regen_$R.txt
  diff /tmp/livres_$R.txt /tmp/regen_$R.txt
  echo "code diff listes : $?"
  echo "=== trois contrôles d'arrondi de checks.json : valeurs livrée et régénérée"
  grep -E '"(h_cell_mean_FE|reciprocity_maxdiff|ligament_net_traction_change)"' "$P/data/checks.json" "$R/output/data/checks.json"
  echo "=== figures (hors verdict, information) : cmp"
  for f in $(cd $P/figures && ls | sort); do
    cmp "$P/figures/$f" "$R/output/figures/$f"; echo "cmp figures/$f : code $?"
  done
done
echo "################ run1 contre run2 (tolérance nulle)"
for f in $(cd $P/data && ls | sort); do
  cmp run1/output/data/$f run2/output/data/$f; echo "cmp run1/run2 data/$f : code $?"
done
