#!/bin/bash
# Diagnostic des écarts d'octets de compare.log : les fichiers livrés ont des fins de ligne CRLF (Windows), le rejeu LF.
# Compte les fichiers CSV/JSON identiques à l'octet une fois les \r retirés des deux côtés, et compare run_log.txt à s02.stdout de même.
# Lignes d'appel (depuis la racine du dépôt) :
#   scp rapports/zenodo-24469011/octets_sans_cr.sh sd-92569:work/z24469011/
#   bash bin/capture.sh rapports/zenodo-24469011/octets_sans_cr.log 'cd ~/work/z24469011 && bash octets_sans_cr.sh'
cd "$HOME/work/z24469011" || exit 2
P=pkg/src/data_and_code_v8
R=run/data_and_code_v8
n=0; ok=0
for f in $(cd $P && find main_results timing_reanalysis revision_analyses \( -name '*.csv' -o -name '*.json' \) | sort); do
  n=$((n+1))
  if [ "$(tr -d '\r' < "$P/$f" | sha256sum)" = "$(tr -d '\r' < "$R/$f" | sha256sum)" ]; then ok=$((ok+1)); else echo "DIFFERENT sans CR : $f"; fi
done
echo "CSV/JSON : $n fichiers, $ok identiques à l'octet une fois les CR retirés"
for f in $(cd $P && find main_results timing_reanalysis revision_analyses \( -name '*.csv' -o -name '*.json' \) | sort); do
  if [ "$(grep -c $'\r' "$R/$f")" != 0 ]; then echo "CR dans le rejeu : $f"; fi
  if [ "$(grep -c $'\r' "$P/$f")" = 0 ]; then echo "pas de CR dans le livré : $f"; fi
done
echo "== run_log.txt (livré) contre run/s02.stdout, CR retirés"
if [ "$(tr -d '\r' < $P/main_results/run_log.txt | sha256sum)" = "$(tr -d '\r' < run/s02.stdout | sha256sum)" ]; then echo "run_log identique sans CR"; else echo "run_log DIFFERENT sans CR"; fi
echo "== PNG : signatures et tailles"
for f in $(cd $P && find . -name '*.png' | sort); do echo "$f $(stat -c %s "$P/$f") $(stat -c %s "$R/$f")"; done
