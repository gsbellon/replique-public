#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt), une fois `FIN` lu dans run_total.log :
#   scp rapports/zenodo-24076071/compare.sh sd-92569:work/z24076071/
#   bin/capture.sh rapports/zenodo-24076071/compare.log 'cd ~/work/z24076071 && sh compare.sh'
# Critère : CRITERE.md. Les deux tableaux .tex régénérés (run/output/tables/) sont comparés à l'octet à ceux livrés
# (pkg/…/paper/figures/tables/). Les .eps (hors verdict) : empreintes seulement, à titre indicatif.
R=pkg/replication-package/paper/figures
for t in table1_simulations table2_forecasts; do
  echo "== $t"
  cmp "$R/tables/$t.tex" "run/output/tables/$t.tex" && echo "IDENTIQUE $t"
  sha256sum "$R/tables/$t.tex" "run/output/tables/$t.tex"
  diff "$R/tables/$t.tex" "run/output/tables/$t.tex"
done
echo "== sommaire des étapes"
cat run/output/logs/summary.txt
echo "== eps (hors verdict) : livrés puis régénérés"
(cd "$R" && find . -name '*.eps' | sort | xargs sha256sum)
(cd run/output && find . -name '*.eps' | sort | xargs sha256sum)
