#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt), une fois `FIN` lu dans run_total.log :
#   scp bin/compare_txt.py rapports/zenodo-23891111/compare.sh sd-92569:work/z23891111/
#   bin/capture.sh rapports/zenodo-23891111/compare.log 'cd ~/work/z23891111 && sh compare.sh'
# Livré : zip/Replication_Package/All/output/monetary_policy ; régénéré : run/output/monetary_policy.
L=zip/Replication_Package/All/output/monetary_policy
R=run/output/monetary_policy
ls -l "$R"
for f in Table_8_Monetary_Nonneutrality.tex Table_9_Monetary_Nonneutrality_Calvo.tex; do
  echo "=== $f"
  cmp "$L/$f" "$R/$f"; echo "cmp code $?"
  python3 -I compare_txt.py --rtol 1e-6 --atol 1e-9 "$L/$f" "$R/$f"; echo "compare_txt code $?"
done
f=IRF_Model1A_factor3_T40_2026.png
echo "=== $f (hors verdict)"
sha256sum "$L/$f" "$R/$f"
cmp "$L/$f" "$R/$f"; echo "cmp code $?"
