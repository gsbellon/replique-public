#!/bin/sh
# Décompte des valeurs comparées du Tableau 2B (objection 1 de RELECTURE.md).
# Ligne d'appel (depuis la racine du dépôt) :
#   scp rapports/zenodo-18589897/compte.sh sd-92569:work/z18589897/
#   bin/capture.sh rapports/zenodo-18589897/compte.log 'cd ~/work/z18589897 && sh compte.sh'
# Pour chaque CSV de référence (livré) : nombre de lignes, en-tête comprise, et nombre de cellules de données
# (lignes après l'en-tête x colonnes de valeurs ; la 1re colonne, n, n'est pas une valeur comparée si elle s'appelle n).
cd ~/work/z18589897 || exit 1
for f in cmp/ref_table_2b_mean.tex.csv cmp/ref_table_2b_sd.tex.csv; do
  echo "=== $f"
  cat "$f"
  awk -F, 'NR>1 { n += NF } END { print "cellules de donnees (toutes colonnes, hors en-tete) :", n }' "$f"
  awk -F, 'NR==1 { print "colonnes :", NF }' "$f"
done
