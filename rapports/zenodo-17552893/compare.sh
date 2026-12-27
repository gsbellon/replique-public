#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt), après `FIN` dans run_total.log :
#   scp rapports/zenodo-17552893/compare.sh sd-92569:work/z17552893/
#   bin/capture.sh rapports/zenodo-17552893/compare.log 'cd ~/work/z17552893 && sh compare.sh'
# Compare, selon CRITERE.md, chaque sortie livrée (pkg/) à la sortie régénérée (runEA, runF67) : octet par octet
# (cmp, sha256sum) ; pour les .eps, diff ligne à ligne dont le nombre de lignes différentes est donné, les lignes
# %%CreationDate étant seules nommées « par nature ». Rien n'est ignoré : tout écart est imprimé.
cd ~/work/z17552893 || exit 1
P=pkg/Replication_Package
cmpf() {
  liv="$1"; reg="$2"
  if [ ! -f "$reg" ]; then echo "ABSENT (non régénéré) : $reg"; return; fi
  if cmp -s "$liv" "$reg"; then echo "IDENTIQUE : $reg ($(sha256sum < "$reg" | cut -c1-16))"; return; fi
  n=$(diff "$liv" "$reg" | grep -c '^[<>]')
  nd=$(diff "$liv" "$reg" | grep '^[<>]' | grep -c 'CreationDate')
  echo "DIFFERENT : $reg lignes différentes $n dont CreationDate $nd"
  diff "$liv" "$reg" | grep '^[<>]' | head -n 12
}
for f in Table1.txt Table2.txt Table12.txt Table13.txt p-values-empirical-applicaiton.txt Figure8.eps Figure9.eps Figure10.eps Figure11.eps Figure12.eps; do
  cmpf "$P/Empirical-Application/$f" "runEA/$f"
done
for f in "Figure6-(a).eps" "Figure6-(b).eps" "Figure6-(c).eps" "Figure6-(d).eps" "Figure6-(e).eps" "Figure6-(f).eps" Figure7.eps; do
  cmpf "$P/Figures6-7/$f" "runF67/$f"
done
echo "--- fichiers nouveaux dans les copies (absents de pkg/) :"
for d in runEA runF67; do
  ls -l "$d" | grep -v -E 'Table|Figure|p-values|empirical|figures6|Adjacency'
done
