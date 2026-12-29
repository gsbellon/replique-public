#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp rapports/zenodo-25197372/ecarts.sh sd-92569:work/z25197372/
#   bin/capture.sh rapports/zenodo-25197372/ecarts.log 'cd ~/work/z25197372 && sh ecarts.sh'
# Caractérise les trois .txt qui diffèrent à l'octet (compare.log), sans rien écarter : chaque normalisation est
# nommée, et le résultat de cmp après normalisation est affiché. Aucune normalisation ne sert à décider du verdict.
cd ~/work/z25197372 || exit 1
P=pkg/replication_package/outputs
R=run/outputs
echo "decompte identiques (cmp) :"; grep -c "RESULTAT: identique" compare.log
echo "decompte differents (cmp) :"; grep -c "RESULTAT: differe" compare.log
echo "decompte fichiers comparés :"; grep -c "^== outputs/" compare.log
echo "== lp_one_size.txt : après retrait de la durée finale ' N s' de chaque ligne"
sed 's/ [0-9][0-9]* s$//' $P/lp_one_size.txt > /tmp/lp_liv.txt
sed 's/ [0-9][0-9]* s$//' $R/lp_one_size.txt > /tmp/lp_run.txt
cmp /tmp/lp_liv.txt /tmp/lp_run.txt && echo "identique après retrait des durées"
echo "== oracle.txt : après remplacement de np.float64(x) par x"
sed 's/np\.float64(\([^)]*\))/\1/g' $P/oracle.txt > /tmp/or_liv.txt
sed 's/np\.float64(\([^)]*\))/\1/g' $R/oracle.txt > /tmp/or_run.txt
cmp /tmp/or_liv.txt /tmp/or_run.txt && echo "identique après remplacement"
echo "== two_segment.txt : après remplacement de '-0.' par '0.'"
sed 's/-0\./0./g' $P/two_segment.txt > /tmp/ts_liv.txt
sed 's/-0\./0./g' $R/two_segment.txt > /tmp/ts_run.txt
cmp /tmp/ts_liv.txt /tmp/ts_run.txt && echo "identique après remplacement"
echo "== lignes de oracle.txt (livré, exécuté)"
cat $P/oracle.txt
cat $R/oracle.txt
echo "== two_segment.txt ligne 12 (livré, exécuté)"
sed -n 12p $P/two_segment.txt
sed -n 12p $R/two_segment.txt
sha256sum $P/fig_profile.png $R/fig_profile.png $P/fig_profile.pdf $R/fig_profile.pdf
