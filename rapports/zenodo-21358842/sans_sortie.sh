#!/bin/bash
# Variante lue après la comparaison du critère (compare.log), hors verdict : mêmes tables, colonne « sortie »
# (indice du flux dans la cellule, décalé par un flux stderr hors verdict dans le notebook livré) retirée.
# Lignes d'appel (depuis la racine du dépôt) :
#   scp rapports/zenodo-21358842/sans_sortie.sh sd-92569:work/z21358842/
#   bash bin/capture.sh rapports/zenodo-21358842/sans_sortie.log 'cd ~/work/z21358842 && bash sans_sortie.sh'
cd "$HOME/work/z21358842" || exit 2
python3 -I -c '
import csv,sys
for a,b in (("ref_stdout.csv","ref_ss.csv"),("new_stdout.csv","new_ss.csv")):
    rows=list(csv.reader(open(a,newline="")))
    w=csv.writer(open(b,"w",newline=""))
    for r in rows: w.writerow(r[:1]+r[2:])
'
python3 -I compare_csv.py --rtol 1e-6 --atol 1e-9 ref_ss.csv new_ss.csv 2>&1 | head -n 40
