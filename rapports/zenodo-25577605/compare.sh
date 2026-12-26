#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp bin/compare_csv.py bin/compare_json.py rapports/zenodo-25577605/compare.sh sd-92569:work/z25577605/
#   bin/capture.sh rapports/zenodo-25577605/compare.log 'cd ~/work/z25577605 && sh compare.sh'
# Compare, par les comparateurs communs (--rtol 1e-6 --atol 1e-9, critère de CRITERE.md écrit avant l'exécution),
# chaque fichier de data/ régénéré (run1/output/data, puis run2) à son homologue livré (pkg/data, intact).
# Les PNG (hors verdict, information) par cmp. Puis run1 contre run2 (tolérance nulle).
P=pkg
for R in run1 run2; do
  echo "################ $R contre le livré"
  for f in $(cd $P/data && ls | sort); do
    echo "--- data/$f"
    case "$f" in
      *.csv) python3 -I compare_csv.py --rtol 1e-6 --atol 1e-9 "$P/data/$f" "$R/output/data/$f" | tail -n 12 ;;
      *.json) python3 -I compare_json.py --rtol 1e-6 --atol 1e-9 "$P/data/$f" "$R/output/data/$f" | tail -n 12 ;;
    esac
    cmp "$P/data/$f" "$R/output/data/$f"; echo "cmp data/$f : code $?"
  done
  echo "=== Fichiers de data/ et figures/ : livrés contre régénérés (listes)"
  (cd $P && find data figures -type f | sort) > /tmp/livres_$R.txt
  (cd $R/output && find data figures -type f | sort) > /tmp/regen_$R.txt
  diff /tmp/livres_$R.txt /tmp/regen_$R.txt
  echo "code diff listes : $?"
  echo "=== figures (hors verdict, information) : cmp"
  for f in $(cd $P/figures && ls | sort); do
    cmp "$P/figures/$f" "$R/output/figures/$f"; echo "cmp figures/$f : code $?"
  done
done
echo "################ run1 contre run2 (tolérance nulle)"
for f in $(cd $P/data && ls | sort); do
  cmp run1/output/data/$f run2/output/data/$f; echo "cmp run1/run2 data/$f : code $?"
done
