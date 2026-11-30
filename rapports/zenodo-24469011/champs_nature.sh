#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt), AVANT la comparaison :
#   scp rapports/zenodo-24469011/champs_nature.sh sd-92569:work/z24469011/
#   bin/capture.sh rapports/zenodo-24469011/champs_nature.log 'cd ~/work/z24469011 && sh champs_nature.sh'
# Relève, dans les fichiers LIVRÉS (pkg/), les en-têtes de CSV et les clés de JSON qui évoquent une date, une durée, un chemin ou une version.
cd pkg/src/data_and_code_v8 || exit 2
for d in main_results timing_reanalysis revision_analyses; do
  for f in $d/*.csv; do
    h=$(head -n 1 "$f" | grep -io '[a-z_0-9 ]*\(time\|elapsed\|second\|date\|path\|host\|version\|stamp\|durat\|runtime\)[a-z_0-9 ]*')
    [ -n "$h" ] && echo "$f : $h"
  done
done
echo "--- json"
grep -io '"[a-z_0-9 ]*\(time\|elapsed\|second\|date\|path\|host\|version\|stamp\|durat\|runtime\)[a-z_0-9 ]*"' main_results/analysis_summary_final.json
echo "--- fin"
