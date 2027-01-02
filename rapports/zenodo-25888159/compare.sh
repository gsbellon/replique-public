#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt), après FIN dans run_total.log :
#   scp rapports/zenodo-25888159/compare.sh sd-92569:work/z25888159/
#   bin/capture.sh rapports/zenodo-25888159/compare.log 'cd ~/work/z25888159 && sh compare.sh'
# Critère : CRITERE.md. Empreintes SHA-256 des 34 tables recalculées (sha256sum) contre results/table_index.csv ;
# comptes de contrôles du paquet ; existence des figures ; le paquet livré est inchangé par l'exécution (diff -rq).
echo "== empreintes des tables contre table_index.csv"
ok=0; ko=0
for f in $(tail -n +2 run/results/table_index.csv | cut -d, -f2); do
  attendu=$(grep ",$f," run/results/table_index.csv | cut -d, -f5)
  obtenu=$(sha256sum run/results/$f | cut -d' ' -f1)
  if [ "$attendu" = "$obtenu" ]; then ok=$((ok+1)); else ko=$((ko+1)); echo "DIFFERENT $f attendu=$attendu obtenu=$obtenu"; fi
done
echo "tables identiques : $ok ; différentes : $ko"
echo "== logs du paquet"
for l in logs/1.log logs/2.log logs/3.log; do echo "--- $l"; cat $l; done
echo "== verify_results.json : nombre de contrôles vrais / faux"
echo "vrais : $(grep -o ': true' out/verify_results.json | wc -l)"
echo "faux  : $(grep -o ': false' out/verify_results.json | wc -l)"
echo "== figures"
ls -l out/figures
echo "png : $(ls out/figures | grep -c '\.png$') ; svg : $(ls out/figures | grep -c '\.svg$')"
echo "== paquet inchangé"
diff -rq pkg run && echo "pkg et run identiques"
