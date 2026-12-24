#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp bin/compare_csv.py rapports/zenodo-22108378/compare.sh sd-92569:work/z22108378/
#   bin/capture.sh rapports/zenodo-22108378/compare.log 'cd ~/work/z22108378 && sh compare.sh'
# Compare, par le comparateur commun (--rtol 1e-6 --atol 1e-9, critère du contrat écrit dans CRITERE.md avant l'exécution),
# chaque CSV régénéré (run1/) à son homologue livré (pkg/Replication package/, intact) ; cmp puis diff pour les .tex ;
# sha256sum des figures à titre d'information. Puis run1 contre run2 (variation d'exécution à exécution).
P="pkg/Replication package"
for R in run1 run2; do
  echo "################ $R contre le livré"
  echo "=== 1. CSV de output_final/ et data_simulated/ (compare_csv.py --rtol 1e-6 --atol 1e-9)"
  for f in "$P"/output_final/*.csv "$P"/data_simulated/*.csv; do
    rel=${f#"$P"/}
    echo "--- $rel"
    python3 -I compare_csv.py --rtol 1e-6 --atol 1e-9 "$f" "$R/$rel" | tail -n 8
  done
  echo "=== 2. .tex (cmp, puis diff)"
  for f in "$P"/output_final/*.tex; do
    rel=${f#"$P"/}
    echo "--- cmp $rel"
    cmp "$f" "$R/$rel"
    echo "code cmp : $?"
    diff "$f" "$R/$rel" | head -n 20
  done
  echo "=== 3. Figures (sha256sum, information ; hors verdict)"
  for f in "$P"/output_final/*.png "$P"/output_final/*.pdf; do
    rel=${f#"$P"/}
    sha256sum "$f" "$R/$rel"
  done
  echo "=== 4. Hors verdict : session_info.txt et run_log.txt"
  diff "$P/output_final/session_info.txt" "$R/output_final/session_info.txt"
  cat "$R/output_final/run_log.txt"
  echo "=== 5. Fichiers livrés absents après exécution"
  (cd "$P" && find . -type f | sort) > /tmp/livres.txt
  (cd "$R" && find . -type f | sort) > /tmp/regen.txt
  diff /tmp/livres.txt /tmp/regen.txt
  echo "code diff listes : $?"
done
echo "################ run1 contre run2 (CSV, cmp .tex)"
for f in "$P"/output_final/*.csv "$P"/data_simulated/*.csv; do
  rel=${f#"$P"/}
  echo "--- $rel"
  python3 -I compare_csv.py --rtol 0 --atol 0 run1/"$rel" run2/"$rel" | tail -n 2
done
for f in "$P"/output_final/*.tex; do
  rel=${f#"$P"/}
  cmp run1/"$rel" run2/"$rel"
  echo "cmp $rel : $?"
done
