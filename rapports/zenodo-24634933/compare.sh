#!/bin/sh
# Ligne d'appel : lancé par lance_run.sh ; seul : sh compare.sh (depuis ~/work/z24634933 sur sd-92569).
# Compare chaque fichier écrit par l'exécution (run/.ecrits.txt) à son homologue livré (pkg/...), selon CRITERE.md :
# .csv -> compare_csv.py, .json -> compare_json.py (rtol 1e-6, atol 1e-9) ; autre format (.png, .tif) -> cmp.
cd ~/work/z24634933 || exit 1
P=pkg/AI_Evaluation_Transfer_Replication
while read -r f; do
  f=${f#./}
  case "$f" in .ecrits.txt) continue ;; esac
  echo "== $f"
  if [ ! -f "$P/$f" ]; then echo "SANS HOMOLOGUE LIVRE"; continue; fi
  case "$f" in
    *.csv) python3 -I compare_csv.py --rtol 1e-6 --atol 1e-9 "$P/$f" "run/$f" | tail -n 25 ;;
    *.json) python3 -I compare_json.py --rtol 1e-6 --atol 1e-9 "$P/$f" "run/$f" | tail -n 25 ;;
    *) if cmp "$P/$f" "run/$f"; then echo "RESULTAT: identique (cmp)"; else echo "RESULTAT: differe (cmp)"; fi ;;
  esac
done < run/.ecrits.txt
echo "== fichiers livrés (results, records, paper_outputs, data/processed) non écrits par l'exécution"
(cd $P && find results records paper_outputs data/processed -type f | sort) > livres.txt
sed 's|^\./||' run/.ecrits.txt | sort > ecrits_tri.txt
comm -23 livres.txt ecrits_tri.txt
