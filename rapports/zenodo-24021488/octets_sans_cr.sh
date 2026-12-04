#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp rapports/zenodo-24021488/octets_sans_cr.sh sd-92569:work/z24021488/
#   bin/capture.sh rapports/zenodo-24021488/octets_sans_cr.log 'cd ~/work/z24021488 && sh octets_sans_cr.sh'
# Pour chaque fichier texte régénéré : nombre d'octets CR (\r) du livré et du régénéré, puis comparaison octet par octet
# après suppression des seuls CR (tr -d '\r'). Aucune autre normalisation.
cd ~/work/z24021488 || exit 1
L="pkg/Replication package/expected_output"
for p in Application/application_table.csv Simulations/rmse_table.tex Simulations/rej_prob_table.tex Simulations/acceptance_prob_table.tex; do
  echo "=== $p"
  echo "CR livré : $(tr -cd '\r' < "$L/$p" | wc -c) ; CR régénéré : $(tr -cd '\r' < "runA/$p" | wc -c)"
  echo "octets livré : $(wc -c < "$L/$p") ; octets régénéré : $(wc -c < "runA/$p")"
  tr -d '\r' < "$L/$p" > /tmp/a.$$
  tr -d '\r' < "runA/$p" > /tmp/b.$$
  cmp /tmp/a.$$ /tmp/b.$$ && echo "cmp après suppression des CR : identique"
  rm -f /tmp/a.$$ /tmp/b.$$
done
