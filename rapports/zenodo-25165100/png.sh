#!/bin/sh
# Ligne d'appel : scp rapports/zenodo-25165100/png.sh sd-92569:work/z25165100/ ; bin/capture.sh rapports/zenodo-25165100/png.log 'sh work/z25165100/png.sh'
# Information hors verdict (CRITERE.md, étape 5) : empreintes et tailles des PNG régénérés (run/results/figures/) et des PNG livrés (pkg/results/).
# Les noms diffèrent (le script écrit *_EB_v7_1.png ; le paquet livre fig1_event_study.png et figA1_event_study_initial.png).
cd ~/work/z25165100 || exit 1
P=pkg/national_team_matches_codeforces_practice_v1.4.3/results
ls -l $P/*.png run/results/figures/*.png
sha256sum $P/*.png run/results/figures/*.png
cmp $P/fig1_event_study.png run/results/figures/fig1_event_study_EB_v7_1.png; echo "cmp fig1 code $?"
cmp $P/figA1_event_study_initial.png run/results/figures/figA1_event_study_initial_EB_v7_1.png; echo "cmp figA1 code $?"
echo "paquet livré : lignes de MANIFEST_SHA256 des PNG"
grep -i png pkg/national_team_matches_codeforces_practice_v1.4.3/MANIFEST_SHA256.txt
