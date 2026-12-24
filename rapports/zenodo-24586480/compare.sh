#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp bin/compare_csv.py bin/compare_json.py rapports/zenodo-24586480/compare.sh rapports/zenodo-24586480/xlsx_vers_csv.py sd-92569:work/z24586480/
#   bin/capture.sh rapports/zenodo-24586480/compare.log 'cd ~/work/z24586480 && sh compare.sh'
# Critère de CRITERE.md : verdict à --rtol 1e-10 --atol 1e-7 (tolérance annoncée par le paquet) ; information à --rtol 1e-6 --atol 1e-9.
# Livré = pkg/ (intact), régénéré = run1 et run2. Classeurs xlsx : une feuille par CSV (xlsx_vers_csv.py, dans le conteneur), puis compare_csv.py.
D=Delayed_Retirement_Spain_Replication_v1.0.0
P=pkg/$D
IMG=localhost/replab-24586480
CV="podman run --rm --network none --cap-drop all --security-opt no-new-privileges --read-only --tmpfs /tmp -v $HOME/work/z24586480:/w:rw -e HOME=/tmp -e PYTHONDONTWRITEBYTECODE=1 $IMG"
rm -rf xl && mkdir xl
for r in run1 run2; do
  for k in outputs; do
    mkdir -p xl/livre_Supp xl/livre_Tech xl/${r}_Supp xl/${r}_Tech
  done
done
mkdir -p xl/ref_Supp xl/ref_Tech
echo "=== conversion des classeurs (une feuille par CSV)"
$CV python3 -I /w/xlsx_vers_csv.py /w/$P/outputs/Supplementary_Workbook.xlsx /w/xl/livre_Supp | tail -n 3
$CV python3 -I /w/xlsx_vers_csv.py /w/$P/outputs/Technical_Validation_Workbook.xlsx /w/xl/livre_Tech | tail -n 3
$CV python3 -I /w/xlsx_vers_csv.py /w/$P/reference/Supplementary_Workbook.xlsx /w/xl/ref_Supp | tail -n 3
$CV python3 -I /w/xlsx_vers_csv.py /w/$P/reference/Technical_Validation_Workbook.xlsx /w/xl/ref_Tech | tail -n 3
for r in run1 run2; do
  $CV python3 -I /w/xlsx_vers_csv.py /w/$r/outputs/Supplementary_Workbook.xlsx /w/xl/${r}_Supp | tail -n 3
  $CV python3 -I /w/xlsx_vers_csv.py /w/$r/outputs/Technical_Validation_Workbook.xlsx /w/xl/${r}_Tech | tail -n 3
done
echo "feuilles : livré Supp $(ls xl/livre_Supp | wc -l), Tech $(ls xl/livre_Tech | wc -l) ; run1 Supp $(ls xl/run1_Supp | wc -l), Tech $(ls xl/run1_Tech | wc -l)"

# cmp_dir <refdir> <newdir> <rtol> <atol> : compare chaque CSV de refdir à son homologue de newdir, résume
cmp_dir() {
  n=0; ok=0; ko=0
  for f in $(cd $1 && ls); do
    n=$((n+1))
    if [ -f $2/$f ]; then
      out=$(python3 -I compare_csv.py --rtol $3 --atol $4 $1/$f $2/$f)
      if echo "$out" | tail -n 1 | grep -q 'RESULTAT: identique'; then ok=$((ok+1)); else ko=$((ko+1)); echo "--- DIFFERE : $f"; echo "$out" | tail -n 12; fi
    else
      ko=$((ko+1)); echo "--- SANS HOMOLOGUE : $f"
    fi
  done
  echo "[cmp_dir $1 $2 rtol=$3 atol=$4] fichiers $n, identiques $ok, différents $ko"
  for f in $(cd $2 && ls); do [ -f $1/$f ] || echo "--- en plus dans $2 : $f"; done
}

for T in "1e-10 1e-7 VERDICT" "1e-6 1e-9 INFORMATION"; do
  set -- $T
  echo "################################ tolérance $3 : rtol $1 atol $2"
  for r in run1 run2; do
    echo "################ $r : CSV de outputs/ contre le livré"
    for sub in tables technical; do
      mkdir -p cs_$sub
    done
    # tables, technical, figures/Figure_1_data.csv
    for sub in tables; do cmp_dir $P/outputs/$sub $r/outputs/$sub $1 $2; done
    echo "--- technical (CSV)"
    rm -rf cs_ref cs_new && mkdir cs_ref cs_new
    for f in $(cd $P/outputs/technical && ls *.csv); do cp $P/outputs/technical/$f cs_ref/; [ -f $r/outputs/technical/$f ] && cp $r/outputs/technical/$f cs_new/; done
    cmp_dir cs_ref cs_new $1 $2
    echo "--- Figure_1_data.csv"
    python3 -I compare_csv.py --rtol $1 --atol $2 $P/outputs/figures/Figure_1_data.csv $r/outputs/figures/Figure_1_data.csv | tail -n 6
    echo "--- technical (JSON)"
    for f in $(cd $P/outputs/technical && ls *.json); do
      echo "$f"
      python3 -I compare_json.py --rtol $1 --atol $2 $P/outputs/technical/$f $r/outputs/technical/$f | tail -n 12
    done
    echo "--- classeur Supplementary_Workbook (livré outputs/) feuille par feuille"
    cmp_dir xl/livre_Supp xl/${r}_Supp $1 $2
    echo "--- classeur Technical_Validation_Workbook (livré outputs/) feuille par feuille"
    cmp_dir xl/livre_Tech xl/${r}_Tech $1 $2
    echo "--- INFORMATION : régénéré contre reference/ (cibles de la soumission)"
    cmp_dir xl/ref_Supp xl/${r}_Supp $1 $2
    cmp_dir xl/ref_Tech xl/${r}_Tech $1 $2
  done
done

echo "################################ run1 contre run2 (tolérance nulle)"
cmp_dir run1/outputs/tables run2/outputs/tables 0 0
cmp_dir xl/run1_Supp xl/run2_Supp 0 0
cmp_dir xl/run1_Tech xl/run2_Tech 0 0
for f in $(cd run1/outputs/technical && ls *.csv); do python3 -I compare_csv.py --rtol 0 --atol 0 run1/outputs/technical/$f run2/outputs/technical/$f | tail -n 1; done
for f in $(cd run1/outputs/technical && ls *.json); do python3 -I compare_json.py --rtol 0 --atol 0 run1/outputs/technical/$f run2/outputs/technical/$f | tail -n 1; done
python3 -I compare_csv.py --rtol 0 --atol 0 run1/outputs/figures/Figure_1_data.csv run2/outputs/figures/Figure_1_data.csv | tail -n 1

echo "################################ fichiers de outputs/ : livré contre run1 (listes)"
(cd $P/outputs && find . -type f | sort) > /tmp/l_livre.txt
(cd run1/outputs && find . -type f | sort) > /tmp/l_run1.txt
echo "=== dans le livré, absents de run1"; comm -23 /tmp/l_livre.txt /tmp/l_run1.txt
echo "=== dans run1, absents du livré"; comm -13 /tmp/l_livre.txt /tmp/l_run1.txt | head -n 40

echo "################################ hors verdict, information : figures (sha256 des 16 premiers caractères, livré puis run1)"
for f in $(cd $P/outputs/figures && ls | grep -v '_data.csv'); do
  echo "$f : $(sha256sum $P/outputs/figures/$f | cut -c1-16) $(sha256sum run1/outputs/figures/$f | cut -c1-16)"
done
echo "################################ hors verdict : R_sessionInfo.txt (diff livré run1)"
diff $P/outputs/R_sessionInfo.txt run1/outputs/R_sessionInfo.txt
echo "################################ hors verdict : classeurs xlsx octet par octet (sha256, 16 caractères)"
for f in Supplementary_Workbook.xlsx Technical_Validation_Workbook.xlsx; do
  echo "$f : livré $(sha256sum $P/outputs/$f | cut -c1-16) run1 $(sha256sum run1/outputs/$f | cut -c1-16) run2 $(sha256sum run2/outputs/$f | cut -c1-16)"
done
echo "################################ rapport de validation du paquet (run1)"
cat run1/validation/validation_summary.csv
cat logs/run1.log | tail -n 12
