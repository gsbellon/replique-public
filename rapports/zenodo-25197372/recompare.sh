#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp bin/compare_txt.py rapports/zenodo-25197372/recompare.sh sd-92569:work/z25197372/
#   bash bin/capture.sh rapports/zenodo-25197372/recompare.log 'cd ~/work/z25197372 && sh recompare.sh'
# Reprise de la comparaison des 15 .txt sous le contrat v2.9 (6 ter : un même nombre écrit autrement n'est pas un écart),
# par le comparateur commun, au critère de CRITERE.md (--rtol 1e-6 --atol 1e-9). Rien n'est normalisé à la main.
cd ~/work/z25197372 || exit 1
P=pkg/replication_package/outputs
R=run/outputs
for f in $(cd $P && ls *.txt); do
  echo "== outputs/$f"
  python3 -I compare_txt.py --rtol 1e-6 --atol 1e-9 --max-detail 0 "$P/$f" "$R/$f"
  echo "code: $?"
done
