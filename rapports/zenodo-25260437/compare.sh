#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp bin/compare_csv.py rapports/zenodo-25260437/compare.sh sd-92569:work/z25260437/
#   bin/capture.sh rapports/zenodo-25260437/compare.log 'cd ~/work/z25260437 && sh compare.sh'
# Compare, par le comparateur commun (--rtol 1e-6 --atol 1e-9, critère du contrat écrit dans CRITERE.md avant l'exécution),
# chaque CSV régénéré (run/output/) à son homologue livré (pkg/.../output/, intact) ; cmp puis diff pour les .txt ;
# sha256sum des PDF à titre d'information.
P="pkg/Replication package/output"
N=run/output
echo "=== 1. CSV (compare_csv.py --rtol 1e-6 --atol 1e-9)"
for f in toy_example_welfare_1 toy_example_welfare_2 toy_example_varying_c mkp_positive_welfare mkp_negative_welfare; do
  echo "--- $f.csv"
  python3 -I compare_csv.py --rtol 1e-6 --atol 1e-9 "$P/$f.csv" "$N/$f.csv" | tail -n 60
done
echo "=== 2. Textes (cmp, puis diff)"
for f in section_2_results mkp_results; do
  echo "--- cmp $f.txt"
  cmp "$P/$f.txt" "$N/$f.txt"
  echo "code cmp : $?"
  echo "--- diff $f.txt"
  diff "$P/$f.txt" "$N/$f.txt"
  echo "code diff : $?"
done
echo "=== 3. Hors verdict : run_times.txt (livré, puis régénéré)"
cat "$P/run_times.txt"
cat "$N/run_times.txt"
echo "=== 4. Fichiers de output/ : présents côté livré et côté régénéré"
ls -l "$P" "$N"
echo "=== 5. PDF (sha256sum, information)"
for f in mkp_negative mkp_positive mkp_positive_scatter toy_example_dgp_1 toy_example_dgp_2 toy_example_varying_c toy_example_varying_c_robust toy_example_welfare_1 toy_example_welfare_2; do
  sha256sum "$P/$f.pdf" "$N/$f.pdf"
done
