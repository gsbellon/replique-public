#!/bin/sh
# Ligne d'appel : lancé par lance_run.sh ; seul : sh compare.sh (depuis ~/work/z24724932 sur sd-92569).
# Compare chaque fichier écrit par l'exécution (run/.ecrits.txt) à son homologue livré (replication_package/...),
# selon CRITERE.md : .csv -> compare_csv.py, .json -> compare_json.py (rtol 1e-6, atol 1e-9) ; autre format -> cmp.
cd ~/work/z24724932 || exit 1
P=replication_package
while read -r f; do
  f=${f#./}
  case "$f" in .ecrits.txt) continue ;; esac
  echo "== $f"
  if [ ! -f "$P/$f" ]; then echo "SANS HOMOLOGUE LIVRE"; continue; fi
  case "$f" in
    *.csv) python3 -I compare_csv.py --rtol 1e-6 --atol 1e-9 "$P/$f" "run/$f" | tail -n 25 ;;
    *.json) python3 -I compare_json.py --rtol 1e-6 --atol 1e-9 "$P/$f" "run/$f" | tail -n 25 ;;
    *) cmp "$P/$f" "run/$f" && echo "RESULTAT: identique (cmp)" || echo "RESULTAT: differe (cmp)" ;;
  esac
done < run/.ecrits.txt
