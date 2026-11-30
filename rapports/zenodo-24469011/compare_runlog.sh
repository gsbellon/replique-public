#!/bin/bash
# run_log.txt livré (console de 02_FRL_recompute_extended.py) contre la sortie standard régénérée, par le comparateur commun JSON
# sous le critère du 6 ter (CRITERE.md disait « cmp » : ce que cmp dit est dans compare.log et ordre_grandeur.log ; ici le critère numérique du contrat).
# Lignes d'appel (depuis la racine du dépôt) :
#   scp rapports/zenodo-24469011/compare_runlog.sh sd-92569:work/z24469011/
#   bash bin/capture.sh rapports/zenodo-24469011/compare_runlog.log 'cd ~/work/z24469011 && bash compare_runlog.sh'
cd "$HOME/work/z24469011" || exit 2
python3 -I compare_json.py --rtol 1e-6 --atol 1e-9 --max-detail 0 pkg/src/data_and_code_v8/main_results/run_log.txt run/s02.stdout
echo "code $?"
