#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp bin/compare_csv.py bin/compare_json.py rapports/zenodo-25474031/compare.sh sd-92569:work/z25474031/
#   bin/capture.sh rapports/zenodo-25474031/compare.log 'cd ~/work/z25474031 && sh compare.sh'
# Compare, par les comparateurs communs (--rtol 1e-6 --atol 1e-9, critère écrit dans CRITERE.md avant l'exécution),
# chaque fichier régénéré (run1/, puis run2/) à son homologue livré (pkg/replication_package/, intact) ;
# sha256sum des figures à titre d'information. Puis run1 contre run2 (tolérance nulle).
P=pkg/replication_package
CSV="data/processed/panel.csv data/processed/regions.csv results/descriptives.csv results/sigma.csv results/club_atlas.csv results/club_hdi_2014_2024_all514.csv results/robustness.csv"
for R in run1 run2; do
  echo "################ $R contre le livré"
  for rel in $CSV; do
    echo "--- $rel"
    python3 -I compare_csv.py --rtol 1e-6 --atol 1e-9 "$P/$rel" "$R/$rel" | tail -n 12
  done
  echo "--- results/results.json"
  python3 -I compare_json.py --rtol 1e-6 --atol 1e-9 --max-detail 0 "$P/results/results.json" "$R/results/results.json" | tail -n 60
  echo "=== Figures (sha256sum, information ; hors verdict)"
  for f in "$P"/results/figures/*; do
    rel=${f#"$P"/}
    sha256sum "$f" "$R/$rel"
  done
  echo "=== Fichiers livrés absents ou ajoutés après exécution (hors données brutes)"
  (cd "$P" && find . -type f -not -path './data/raw/*' | sort) > /tmp/livres_$R.txt
  (cd "$R" && find . -type f -not -path './data/raw/*' | sort) > /tmp/regen_$R.txt
  diff /tmp/livres_$R.txt /tmp/regen_$R.txt
  echo "code diff listes : $?"
done
echo "################ run1 contre run2 (tolérance nulle)"
for rel in $CSV; do
  echo "--- $rel"
  python3 -I compare_csv.py --rtol 0 --atol 0 run1/"$rel" run2/"$rel" | tail -n 2
done
python3 -I compare_json.py --max-detail 0 run1/results/results.json run2/results/results.json | tail -n 3
