#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp rapports/zenodo-22108378/caracterise_tex.sh sd-92569:work/z22108378/
#   bin/capture.sh rapports/zenodo-22108378/caracterise_tex.log 'cd ~/work/z22108378 && sh caracterise_tex.sh'
# Caractérise l'écart octet à octet des .tex (compare.log : cmp code 1, « differ: byte 14, line 1 » pour les huit).
# Ne change pas le verdict, fixé par CRITERE.md : décrit seulement la nature de l'écart. Comptes de retours chariot (CR, 0x0d)
# du livré et du régénéré, premiers octets de la première ligne, puis cmp après suppression des CR des deux côtés.
P="pkg/Replication package/output_final"
for f in "$P"/*.tex; do
  b=$(basename "$f")
  echo "--- $b"
  echo "CR livré : $(tr -cd '\r' < "$f" | wc -c) ; CR régénéré (run1) : $(tr -cd '\r' < run1/output_final/$b | wc -c) ; octets livré : $(wc -c < "$f") ; régénéré : $(wc -c < run1/output_final/$b)"
  tr -d '\r' < "$f" > /tmp/liv.tex
  tr -d '\r' < run1/output_final/$b > /tmp/reg.tex
  cmp /tmp/liv.tex /tmp/reg.tex
  echo "cmp après suppression des CR : $?"
done
echo "--- premiers octets de table6_risk_ad_test.tex (livré puis régénéré)"
head -c 40 "$P/table6_risk_ad_test.tex" | od -c
head -c 40 run1/output_final/table6_risk_ad_test.tex | od -c
