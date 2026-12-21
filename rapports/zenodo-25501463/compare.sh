#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp bin/compare_json.py bin/compare_csv.py rapports/zenodo-25501463/compare.sh sd-92569:work/z25501463/
#   bin/capture.sh rapports/zenodo-25501463/compare.log 'cd ~/work/z25501463 && sh compare.sh'
# Le paquet ne livre aucune sortie de référence (CRITERE.md) : cette comparaison n'entre pas au verdict. Elle mesure la
# variation d'une exécution à l'autre : sorties de run1 (exécution du verdict) contre sorties de run2 (même commande,
# autre copie). JSON par le comparateur commun (--rtol 1e-6 --atol 1e-9), CSV idem, .tex et .md par cmp, PNG par sha256sum
# (images, information seulement).
A=run1/outputs
B=run2/outputs
echo "=== 0. Fichiers présents d'un seul côté"
diff -rq $A $B | grep -E '^Only' || echo "aucun"
echo "=== 1. JSON"
for f in $(cd $A && find . -name '*.json' | sort); do
  echo "--- $f"
  python3 -I compare_json.py --rtol 1e-6 --atol 1e-9 "$A/$f" "$B/$f" | tail -n 5
done
echo "=== 2. CSV"
for f in $(cd $A && find . -name '*.csv' | sort); do
  echo "--- $f"
  python3 -I compare_csv.py --rtol 1e-6 --atol 1e-9 "$A/$f" "$B/$f" | tail -n 3
done
echo "=== 3. TEX et MD (cmp)"
for f in $(cd $A && find . -name '*.tex' -o -name '*.md' | sort); do
  cmp "$A/$f" "$B/$f" && echo "identique $f"
done
echo "=== 4. PNG (sha256sum, information, hors verdict)"
for f in $(cd $A && find . -name '*.png' | sort); do
  sha256sum "$A/$f" "$B/$f"
done
