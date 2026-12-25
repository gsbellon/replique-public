#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp bin/compare_csv.py rapports/zenodo-18589897/compare.sh rapports/zenodo-18589897/tex_vers_csv.py sd-92569:work/z18589897/
#   bin/capture.sh rapports/zenodo-18589897/compare.log 'cd ~/work/z18589897 && sh compare.sh'
# Pour chacune des cinq tables : convertit les lignes comparables du livré (pkg/) et du régénéré (run/) en CSV
# (tex_vers_csv.py), puis compare par bin/compare_csv.py au critère de CRITERE.md (--rtol 1e-6 --atol 1e-9).
# Lignes comparables : Tableau 1 : lignes 1-6 (n = 20..1000) et 9 (Limit, déterministe) ; Tableaux 2A et 2B : lignes 1-3 (n = 100, 200, 500).
cd ~/work/z18589897 || exit 1
rm -rf cmp && mkdir cmp
tab() { # fichier lignes
  python3 -I tex_vers_csv.py pkg/$1 $2 > cmp/ref_$1.csv
  python3 -I tex_vers_csv.py run/$1 $3 > cmp/new_$1.csv
  echo "=== $1 (livré lignes $2, régénéré lignes ${3})"
  python3 -I compare_csv.py --rtol 1e-6 --atol 1e-9 cmp/ref_$1.csv cmp/new_$1.csv
}
tab table_1.tex 1-6,9 1-7
tab table_2a_mean.tex 1-3 1-3
tab table_2a_sd.tex 1-3 1-3
tab table_2b_mean.tex 1-3 1-3
tab table_2b_sd.tex 1-3 1-3
echo "=== octets (sha256sum) des tables régénérées et livrées, pour mémoire"
sha256sum pkg/table_*.tex run/table_*.tex
