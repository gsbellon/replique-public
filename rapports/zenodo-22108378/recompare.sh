#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp bin/compare_txt.py rapports/zenodo-22108378/recompare.sh sd-92569:work/z22108378/
#   bash bin/capture.sh rapports/zenodo-22108378/recompare.log 'cd ~/work/z22108378 && sh recompare.sh'
# Reprise de la comparaison des 8 .tex sous le contrat v2.9 (6 ter : fin de ligne et mise en forme ne sont pas des écarts),
# par le comparateur commun, au critère de CRITERE.md (--rtol 1e-6 --atol 1e-9) ; run1 puis run2. Rien n'est normalisé à la main.
cd ~/work/z22108378 || exit 1
P="pkg/Replication package/output_final"
for r in run1 run2; do
  echo "######## $r"
  for f in "$P"/*.tex; do
    b=$(basename "$f")
    echo "== $b"
    python3 -I compare_txt.py --rtol 1e-6 --atol 1e-9 --max-detail 0 "$f" "$r/output_final/$b"
    echo "code: $?"
  done
done
