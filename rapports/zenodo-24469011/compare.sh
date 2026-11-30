#!/bin/bash
# Compare les sorties régénérées (run/) aux sorties livrées (pkg/) sous le critère du 6 ter (CRITERE.md) :
# --rtol 1e-6 --atol 1e-9 par les comparateurs communs ; PNG et run_log.txt octet par octet.
# Lignes d'appel (depuis la racine du dépôt) :
#   scp bin/compare_csv.py bin/compare_json.py rapports/zenodo-24469011/compare.sh sd-92569:work/z24469011/
#   bash bin/capture.sh rapports/zenodo-24469011/compare.log 'cd ~/work/z24469011 && bash compare.sh'
cd "$HOME/work/z24469011" || exit 2
P=pkg/src/data_and_code_v8
R=run/data_and_code_v8
echo "== fichiers livrés absents du rejeu, puis fichiers du rejeu absents de la livraison"
(cd $P && find . -type f | sort) > /tmp/liste_livre.txt
(cd $R && find . -type f | sort) > /tmp/liste_rejeu.txt
diff /tmp/liste_livre.txt /tmp/liste_rejeu.txt
echo "diff code $?"
nb=0; id=0; di=0
for f in $(cd $P && find main_results timing_reanalysis revision_analyses -name '*.csv' | sort); do
  nb=$((nb+1))
  out=$(python3 -I compare_csv.py --rtol 1e-6 --atol 1e-9 "$P/$f" "$R/$f" 2>&1)
  last=$(echo "$out" | tail -n 1)
  echo "CSV $f : $last"
  case "$last" in
    *identique*) id=$((id+1)) ;;
    *) di=$((di+1)); echo "$out" | head -n 60 | sed 's/^/    /' ;;
  esac
done
echo "CSV : $nb comparés, $id identiques, $di différents"
for f in $(cd $P && find main_results timing_reanalysis revision_analyses -name '*.json' | sort); do
  out=$(python3 -I compare_json.py --rtol 1e-6 --atol 1e-9 --max-detail 0 "$P/$f" "$R/$f" 2>&1)
  echo "JSON $f : $(echo "$out" | tail -n 1)"
  echo "$out" | head -n 60 | sed 's/^/    /'
done
echo "== octet par octet : tous les fichiers CSV/JSON (information)"
for f in $(cd $P && find main_results timing_reanalysis revision_analyses \( -name '*.csv' -o -name '*.json' \) | sort); do
  if cmp -s "$P/$f" "$R/$f"; then echo "OCTETS-IDENTIQUE $f"; else echo "OCTETS-DIFFERENT $f"; fi
done
echo "== run_log.txt livré contre sortie standard de 02 (cmp)"
cmp $P/main_results/run_log.txt run/s02.stdout; echo "cmp code $?"
cmp $R/main_results/run_log.txt run/s02.stdout; echo "cmp rejeu code $?"
echo "== PNG (hors verdict, empreintes)"
for f in $(cd $P && find main_results timing_reanalysis revision_analyses -name '*.png' | sort); do
  a=$(sha256sum < "$P/$f" | cut -c1-16); b=$(sha256sum < "$R/$f" | cut -c1-16)
  if [ "$a" = "$b" ]; then echo "PNG identique $f"; else echo "PNG different $f ($a / $b)"; fi
done
sha256sum $P/main_results/Table_1_predictive_feedback_results.csv $R/main_results/Table_1_predictive_feedback_results.csv
