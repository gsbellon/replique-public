#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt), après FIN dans run_total.log :
#   scp bin/compare_txt.py rapports/zenodo-25843002/compare.sh sd-92569:work/z25843002/
#   bin/capture.sh rapports/zenodo-25843002/compare.log 'cd ~/work/z25843002 && sh compare.sh'
# Compare, par le comparateur commun, la sortie de chaque exécution aux journaux livrés (critère : CRITERE.md, point 2),
# puis liste les fichiers modifiés ou créés par l'exécution (point 3).
cd ~/work/z25843002 || exit 1
R=pkg/Myerson_Completion_Replication_v2.0.0
for r in run1 run2; do
  echo "=== $r : reproduce_all.sh contre full_verification_31Dec2026.log"
  python3 -I compare_txt.py --rtol 1e-6 --atol 1e-9 $R/full_verification_31Dec2026.log logs/$r.2_full.log
  echo "code compare_txt : $?"
  echo "=== $r : verify_quick.sh contre quick_verification_31Dec2026.log"
  python3 -I compare_txt.py --rtol 1e-6 --atol 1e-9 $R/quick_verification_31Dec2026.log logs/$r.1_quick.log
  echo "code compare_txt : $?"
  echo "=== $r : diff -rq pkg et $r"
  diff -rq $R $r
  echo "code diff : $?"
done
echo "=== codes de sortie et durées"
grep -E 'code|durée|FIN' run_total.log
echo "=== sha256 des paquets livrés (logs/run1.0_sha256.log)"
grep -vc ': OK$' logs/run1.0_sha256.log
cat logs/run1.0_sha256.log | tail -n 2
