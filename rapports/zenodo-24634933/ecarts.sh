#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp rapports/zenodo-24634933/ecarts.sh sd-92569:work/z24634933/
#   bin/capture.sh rapports/zenodo-24634933/ecarts.log 'cd ~/work/z24634933 && sh ecarts.sh'
# Décomptes tirés de compare.log (sortie de compare.sh) et empreintes des fichiers qui diffèrent.
cd ~/work/z24634933 || exit 1
echo "fichiers écrits par l'exécution : $(grep -c '^== ' compare.log) (dont la ligne finale « livrés non écrits » : 1)"
echo "csv/json identiques (comparateurs communs) : $(grep -c 'RESULTAT: identique (atol' compare.log)"
echo "figures .tif identiques (cmp) : $(grep -c 'RESULTAT: identique (cmp)' compare.log)"
echo "fichiers qui diffèrent : $(grep -c 'RESULTAT: differe' compare.log)"
grep 'RESULTAT: differe (cmp)' compare.log | wc -l
grep 'RESULTAT: differe (' compare.log | grep -v '(cmp)'
echo "== empreintes des PNG (livré puis régénéré)"
for f in paper_outputs/figures/*.png; do sha256sum "pkg/AI_Evaluation_Transfer_Replication/$f" "run/$f"; done
echo "== fichiers livrés absents de l'exécution"
cat livres.txt | wc -l
comm -23 livres.txt ecrits_tri.txt | wc -l
