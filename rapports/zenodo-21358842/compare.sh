#!/bin/bash
# Compare les sorties stdout régénérées (runB/code.out.ipynb) à celles livrées (pkg/…/code.ipynb) sous le critère de CRITERE.md.
# Lignes d'appel (depuis la racine du dépôt) :
#   scp bin/compare_csv.py rapports/zenodo-21358842/compare.sh rapports/zenodo-21358842/extrait_sorties.py sd-92569:work/z21358842/
#   bash bin/capture.sh rapports/zenodo-21358842/compare.log 'cd ~/work/z21358842 && bash compare.sh'
cd "$HOME/work/z21358842" || exit 2
python3 -I extrait_sorties.py "pkg/Replication package/code.ipynb" ref_stdout.csv
echo "extraction livrée, code $?"
python3 -I extrait_sorties.py runB/code.out.ipynb new_stdout.csv
echo "extraction régénérée, code $?"
wc -l ref_stdout.csv new_stdout.csv
echo "== compare_csv.py --rtol 1e-6 --atol 1e-9"
python3 -I compare_csv.py --rtol 1e-6 --atol 1e-9 ref_stdout.csv new_stdout.csv 2>&1 | head -n 120
echo "== figures PNG (hors verdict, empreintes ; livrées : images dans le notebook, régénérées : fichiers de runB/)"
sha256sum runB/*.png
