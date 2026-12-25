#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp bin/compare_csv.py bin/compare_txt.py rapports/zenodo-22832796/compare.sh sd-92569:work/z22832796/
#   bash bin/capture.sh rapports/zenodo-22832796/compare.log 'cd ~/work/z22832796 && sh compare.sh'
# Compare, par les comparateurs communs (--rtol 1e-6 --atol 1e-9, critère du contrat écrit dans CRITERE.md avant l'exécution),
# chaque sortie régénérée (run/output/figures/model/) à son homologue livré (pkg/replication_package/output/figures/model/, intact) ;
# cmp pour les .txt ; sha256sum des PDF à titre d'information.
P=pkg/replication_package/output/figures/model
N=run/output/figures/model
echo "=== 1. CSV (compare_csv.py --rtol 1e-6 --atol 1e-9)"
for f in output_by_M_exportdata; do
  echo "--- $f.csv"
  python3 -I compare_csv.py --rtol 1e-6 --atol 1e-9 "$P/$f.csv" "$N/$f.csv" | tail -n 60
done
echo "=== 2. Texte (compare_txt.py --rtol 1e-6 --atol 1e-9, puis cmp)"
for f in summary_stats; do
  echo "--- $f.txt"
  python3 -I compare_txt.py --rtol 1e-6 --atol 1e-9 "$P/$f.txt" "$N/$f.txt" | tail -n 80
  cmp "$P/$f.txt" "$N/$f.txt"
  echo "code cmp : $?"
done
echo "=== 3. Fichiers : présents côté livré et côté régénéré"
ls "$P" > liste_livre.txt
ls "$N" > liste_regenere.txt
wc -l liste_livre.txt liste_regenere.txt
diff liste_livre.txt liste_regenere.txt
echo "code diff listes : $?"
echo "=== 4. PDF (cmp octet par octet, information, hors verdict)"
n=0; id=0; df=0
for f in $(ls "$P" | grep '\.pdf$'); do
  n=$((n+1))
  if cmp -s "$P/$f" "$N/$f"; then id=$((id+1)); else df=$((df+1)); echo "différent ou absent : $f"; fi
done
echo "PDF livrés : $n ; identiques à l'octet : $id ; différents ou absents : $df"
