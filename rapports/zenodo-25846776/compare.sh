#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt), après FIN dans run_total.log :
#   scp bin/compare_csv.py rapports/zenodo-25846776/compare.sh sd-92569:work/z25846776/
#   bin/capture.sh rapports/zenodo-25846776/compare.log 'cd ~/work/z25846776 && sh compare.sh'
# Critère : CRITERE.md, point 3. Référence = pkg/reference/, régénéré = run/independent/.
# conditional, enumerated, stress : écrits par audit36, enumerate36, stress36 (régénérés).
# Les six autres (*36.csv) sont copiés depuis reference/ par reproduce.py avant les scripts : comparés pour mémoire, non comptés comme régénérés.
cd ~/work/z25846776 || exit 1
for f in conditional enumerated stress checks36 end36 gaps36 large36 rolling36 sweep36; do
  echo "=== $f.csv"
  python3 -I compare_csv.py --rtol 1e-6 --atol 1e-9 pkg/reference/$f.csv run/independent/$f.csv
  echo "code compare_csv : $?"
done
echo "=== octet par octet (sha256sum)"
sha256sum pkg/reference/conditional.csv run/independent/conditional.csv pkg/reference/enumerated.csv run/independent/enumerated.csv pkg/reference/stress.csv run/independent/stress.csv
echo "=== SHA256SUMS avant et après"
cat logs/0_sha256_avant.log | grep -vc ': OK$'
cat logs/4_sha256_apres.log | grep -vc ': OK$'
