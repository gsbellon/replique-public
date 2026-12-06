#!/bin/sh
# Ligne d'appel (depuis la racine du dépôt) :
#   scp rapports/zenodo-19182002/numillu.sh sd-92569:work/z19182002/
#   bin/capture.sh rapports/zenodo-19182002/numillu.log 'cd ~/work/z19182002 && sh numillu.sh'
# NumIllustration.log sans le bloc R.version (hors verdict, nommé dans CRITERE.md). Le bloc va de la ligne 1 à la ligne « nickname » ;
# le livré (Windows) a une ligne « crt » de plus. On compare le reste, octet par octet (cmp) : d'abord tel quel, puis après
# suppression des seuls CR (le livré peut porter des fins de ligne CRLF), le nombre de CR étant compté.
P=pkg/replication_package_main_paper/Output/NumIllustration.log
grep -n nickname "$P"
tail -n +17 "$P" > /tmp/livre_corps.txt
tr -d '\r' < /tmp/livre_corps.txt > /tmp/livre_sans_cr.txt
echo "octets CR dans le corps livré :"
tr -cd '\r' < /tmp/livre_corps.txt | wc -c
for R in runA runB; do
  F=$R/replication_package_main_paper/Output/NumIllustration.log
  grep -n nickname "$F"
  tail -n +16 "$F" > /tmp/regen_corps.txt
  echo "octets CR dans le corps régénéré $R :"
  tr -cd '\r' < /tmp/regen_corps.txt | wc -c
  echo "--- cmp corps livré contre $R (brut)"
  cmp /tmp/livre_corps.txt /tmp/regen_corps.txt
  echo "code cmp : $?"
  echo "--- cmp corps livré sans CR contre $R"
  cmp /tmp/livre_sans_cr.txt /tmp/regen_corps.txt
  echo "code cmp : $?"
  wc -l /tmp/livre_sans_cr.txt /tmp/regen_corps.txt
done
