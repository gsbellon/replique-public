#!/bin/sh
# Ligne d'appel : lancé par lance_run.sh ; seul : sh compare.sh (depuis ~/work/z25165100 sur sd-92569).
# Compare chaque fichier écrit par l'exécution (run/.ecrits.txt) à son homologue livré (pkg/...), selon CRITERE.md :
# .csv -> compare_csv.py, .json -> compare_json.py (rtol 1e-6, atol 1e-9) ; autre format -> cmp. Les codes : 0 identique.
cd ~/work/z25165100 || exit 1
P=pkg/national_team_matches_codeforces_practice_v1.4.3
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
