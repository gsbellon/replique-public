#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp bin/compare_csv.py bin/compare_txt.py rapports/zenodo-21030557/compare.sh sd-92569:work/z21030557/
#   bin/capture.sh rapports/zenodo-21030557/compare.log 'cd ~/work/z21030557 && sh compare.sh'
# Compare, par les comparateurs communs (--rtol 1e-6 --atol 1e-9, critère de CRITERE.md écrit avant l'exécution),
# chaque fichier régénéré (run1/, puis run2/) à son homologue livré (pkg/replication-package/, intact).
# CSV de results/estimation : compare_csv.py ; results/tables/*.tex : compare_txt.py ; figures PDF : cmp (information).
# Puis run1 contre run2 (tolérance nulle). Ne sont listés en détail que les fichiers qui diffèrent.
P=pkg/replication-package
for R in run1 run2; do
  echo "################ $R contre le livré"
  echo "=== CSV results/estimation"
  n=0; nd=0
  (cd "$P" && find results/estimation -type f -name '*.csv' | sort) > /tmp/csv_$R.txt
  while IFS= read -r f; do
    n=$((n+1))
    out=$(python3 -I compare_csv.py --rtol 1e-6 --atol 1e-9 "$P/$f" "$R/$f" 2>&1); rc=$?
    if [ $rc -ne 0 ]; then nd=$((nd+1)); echo "--- DIFFERE ($rc) : $f"; echo "$out" | tail -n 12; fi
  done < /tmp/csv_$R.txt
  echo "CSV comparés : $n ; différents : $nd"
  echo "=== TEX results/tables"
  for t in table1 table2 tableS3; do
    echo "--- results/tables/$t.tex"
    python3 -I compare_txt.py --rtol 1e-6 --atol 1e-9 "$P/results/tables/$t.tex" "$R/results/tables/$t.tex" | tail -n 12
    cmp "$P/results/tables/$t.tex" "$R/results/tables/$t.tex"; echo "cmp $t.tex : code $?"
  done
  echo "=== results/simulations (entrées des figures et tableaux, non régénérées : doivent être intactes)"
  diff -r "$P/results/simulations" "$R/results/simulations" > /dev/null; echo "diff -r simulations : code $?"
  echo "=== figures PDF (hors verdict, information) : cmp"
  nf=0; nfd=0
  (cd "$P" && find results/figures -type f | sort) > /tmp/fig_$R.txt
  while IFS= read -r f; do
    nf=$((nf+1))
    cmp -s "$P/$f" "$R/$f" || { nfd=$((nfd+1)); echo "pdf différent à l'octet : $f"; }
  done < /tmp/fig_$R.txt
  echo "PDF comparés : $nf ; différents à l'octet : $nfd"
  echo "=== data/ (entrées ; fichiers modifiés ou ajoutés par l'exécution)"
  diff -rq "$P/data" "$R/data"; echo "diff data : code $?"
  echo "=== Fichiers livrés absents ou ajoutés après exécution (hors __pycache__)"
  (cd "$P" && find . -type f | sort) > /tmp/livres_$R.txt
  (cd "$R" && find . -type f | grep -v __pycache__ | sort) > /tmp/regen_$R.txt
  diff /tmp/livres_$R.txt /tmp/regen_$R.txt
  echo "code diff listes : $?"
done
echo "################ run1 contre run2 (tolérance nulle)"
diff -r run1/results run2/results; echo "diff -r run1/results run2/results : code $?"
