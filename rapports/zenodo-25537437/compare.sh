#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp bin/compare_csv.py bin/compare_json.py rapports/zenodo-25537437/compare.sh sd-92569:work/z25537437/
#   bin/capture.sh rapports/zenodo-25537437/compare.log 'cd ~/work/z25537437 && sh compare.sh'
# Critère de CRITERE.md : --rtol 1e-6 --atol 1e-9. Copie corrigée corr1 puis corr2 contre reference_outputs/ (pkg/, intact),
# puis corr1 contre corr2 à tolérance nulle. Les fichiers de référence sans homologue régénéré sont listés ; figures : sha256 seulement (hors verdict).
P=pkg/Replication_package_WEM/reference_outputs
for R in corr1 corr2; do
  echo "################ $R contre reference_outputs"
  for f in $(cd $P && ls *.csv); do
    if [ -f $R/outputs/$f ]; then
      echo "--- $f"
      python3 -I compare_csv.py --rtol 1e-6 --atol 1e-9 "$P/$f" "$R/outputs/$f" | tail -n 8
    else
      echo "--- $f : SANS HOMOLOGUE régénéré dans outputs/"
    fi
  done
  echo "--- numbers_for_paper.json"
  python3 -I compare_json.py --rtol 1e-6 --atol 1e-9 "$P/numbers_for_paper.json" "$R/outputs/numbers_for_paper.json" | tail -n 30
  echo "=== fichiers de outputs/ sans homologue dans reference_outputs"
  (cd $R/outputs && ls) > /tmp/o_$R.txt
  (cd $P && ls) > /tmp/r_$R.txt
  comm -23 /tmp/o_$R.txt /tmp/r_$R.txt
  echo "=== fichiers de reference_outputs non régénérés (hors figures)"
  comm -13 /tmp/o_$R.txt /tmp/r_$R.txt | grep -v -E '\.(png|pdf)$'
done
echo "################ corr1 contre corr2 (tolérance nulle)"
for f in $(cd corr1/outputs && ls *.csv); do
  echo "--- $f"
  python3 -I compare_csv.py --rtol 0 --atol 0 corr1/outputs/$f corr2/outputs/$f | tail -n 2
done
python3 -I compare_json.py --rtol 0 --atol 0 corr1/outputs/numbers_for_paper.json corr2/outputs/numbers_for_paper.json | tail -n 3
echo "################ figures (hors verdict, information) : sha256, livré puis régénéré (corr1)"
for f in $(cd $P && ls *.png *.pdf); do
  sha256sum $P/$f | cut -c1-16
  [ -f corr1/figures/$f ] && sha256sum corr1/figures/$f | cut -c1-16
done
echo "=== Fichiers du paquet modifiés par l'exécution (corr1 contre pkg)"
diff -rq pkg/Replication_package_WEM corr1 | grep -v -E "outputs|figures|tests"
