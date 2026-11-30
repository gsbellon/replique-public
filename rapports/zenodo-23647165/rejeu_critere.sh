#!/bin/sh
# Rejeu sous le critère du 6 ter (v2.6) : comparateur commun, rtol 1e-6 / atol 1e-9 (tâche 3 de la revue n° 7).
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp bin/compare_json.py rapports/zenodo-23647165/rejeu_critere.sh sd-92569:work/z23647165/
#   bin/capture.sh rapports/zenodo-23647165/rejeu_critere.log 'cd ~/work/z23647165 && sh rejeu_critere.sh'
# Livré : pkg/replication/output/ ; régénéré : run/output/. Aucun code du paquet n'est exécuté.
cd ~/work/z23647165
for f in verification.json results.json; do
  echo "== $f rtol 1e-6 atol 1e-9"
  python3 -I compare_json.py --rtol 1e-6 --atol 1e-9 pkg/replication/output/$f run/output/$f
done
echo "== calibration_log.txt cmp"
cmp pkg/replication/output/calibration_log.txt run/output/calibration_log.txt
echo "== calibration_log.txt diff"
diff pkg/replication/output/calibration_log.txt run/output/calibration_log.txt
