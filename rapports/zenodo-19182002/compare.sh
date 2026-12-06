#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp bin/compare_csv.py rapports/zenodo-19182002/compare.sh sd-92569:work/z19182002/
#   bin/capture.sh rapports/zenodo-19182002/compare.log 'cd ~/work/z19182002 && sh compare.sh'
#   (argument B : seulement l'exécution B, utilisable avant la fin de A : `sh compare.sh B`)
# Compare, par le comparateur commun (--rtol 1e-6 --atol 1e-9, critère du contrat écrit dans CRITERE.md avant l'exécution),
# chaque CSV régénéré à son homologue livré (pkg/, intact). Section 1 : exécution A (Main.sh complet). Section 2 : exécution B
# (CSV livrés en entrée) pour Table1.csv. Section 3 : information seulement, Output-Win livré contre Output livré.
# Section 4 : NumIllustration.log (cmp, diff) ; section 5 : fichiers sans référence livrée et PDF (sha256sum).
P=pkg/replication_package_main_paper
RUNS="runA runB"
[ "$1" = B ] && RUNS=runB
cmpcsv() {  # $1 = référence, $2 = nouveau ; $3 = option facultative (--sans-entete pour les Total-w_*, sans ligne d'en-tête)
  echo "--- compare_csv $3 : $2 contre $1"
  python3 -I compare_csv.py --rtol 1e-6 --atol 1e-9 $3 "$1" "$2" | tail -n 60
}
opt_pour() { case "$1" in Total-w*) echo --sans-entete ;; esac; }  # les Total-w_* n'ont pas de ligne d'en-tête
TOTAUX="Total-w_df1=11_df2=10_tol1.0e-6 Total-w_df1=26_df2=25_tol1.0e-6 Total-w_df1=51_df2=50_tol1.0e-6 Total-w_df1=101_df2=100_tol1.0e-6 Total-w_df1=251_df2=250_tol1.0e-6 Total-w_df1=501_df2=500_tol1.0e-6 Total-w_df1=1001_df2=1000_tol1.0e-6"
echo "=== 1. Exécution A contre livré (Output/)"
if [ "$1" = B ]; then
  echo "(omis : argument B)"
else
  for f in $TOTAUX Total-w_nInf_tol1.0e-6 \
           'Normal(0,1)-REP=1000000' 'TDist(5)-REP=1000000' 'Chisq(3)-REP=1000000' 'LogNormal(0,1)-REP=1000000' \
           'Normal(0,1)-REP=1000000-Power' 'TDist(5)-REP=1000000-Power' 'Chisq(3)-REP=1000000-Power' 'LogNormal(0,1)-REP=1000000-Power' \
           Table1; do
    cmpcsv "$P/Output/$f.csv" "runA/replication_package_main_paper/Output/$f.csv" "$(opt_pour "$f")"
  done
fi
echo "=== 2. Exécution B (CSV livrés en entrée) : Table1.csv"
cmpcsv "$P/Output/Table1.csv" runB/replication_package_main_paper/Output/Table1.csv
echo "=== 3. Information : Output-Win livré contre Output livré (deux plates-formes du livré lui-même)"
for f in $TOTAUX \
         'Normal(0,1)-REP=1000000' 'TDist(5)-REP=1000000' 'Chisq(3)-REP=1000000' 'LogNormal(0,1)-REP=1000000' \
         'Normal(0,1)-REP=1000000-Power' 'TDist(5)-REP=1000000-Power' 'Chisq(3)-REP=1000000-Power' 'LogNormal(0,1)-REP=1000000-Power'; do
  cmpcsv "$P/Output/$f.csv" "$P/Output-Win/$f.csv" "$(opt_pour "$f")"
done
echo "=== 4. NumIllustration.log (livré contre régénéré)"
for R in $RUNS; do
  echo "--- cmp livré contre $R"
  cmp "$P/Output/NumIllustration.log" "$R/replication_package_main_paper/Output/NumIllustration.log"
  echo "code cmp : $?"
  echo "--- diff livré contre $R"
  diff "$P/Output/NumIllustration.log" "$R/replication_package_main_paper/Output/NumIllustration.log"
  echo "code diff : $?"
done
echo "=== 5. Sans référence livrée, et PDF (sha256sum, information)"
for R in $RUNS; do
  sha256sum "$R/replication_package_supplement/Output/TableS1.csv" "$R/replication_package_supplement/Output/TableS2.csv"
  for f in Figure3 Figure4 Figure5 Figure6 Figure7; do
    sha256sum "$P/Output-Fig/$f.pdf" "$R/replication_package_main_paper/Output-Fig/$f.pdf"
  done
  sha256sum "$R/replication_package_supplement/Output-Fig/Figure1S.pdf"
done
