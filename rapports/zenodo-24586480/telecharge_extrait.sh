#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp rapports/zenodo-24586480/telecharge_extrait.sh sd-92569:work/
#   bin/capture.sh rapports/zenodo-24586480/telechargement.log 'sh work/telecharge_extrait.sh'
# Télécharge sur l'hôte (curl seulement) l'archive de la fiche Zenodo 24586480, extrait dans un dossier vide pkg/
# avec python -I (aucun code du paquet n'est exécuté), imprime le MD5, lit README, scripts de lancement et environnement.
B=https://zenodo.org/api/records/24586480/files
Z=SERIEs_Replication_Delayed_Retirement_Spain_v1.0.1.zip
rm -rf work/z24586480 && mkdir -p work/z24586480/dl work/z24586480/pkg
cd work/z24586480/dl || exit 1
curl -sS -f --retry 3 -m 300 -o pkg.zip "$B/$Z/content" || { echo "ECHEC curl : $?"; exit 1; }
md5sum pkg.zip
cd ../pkg || exit 1
python3 -I -c "import sys, zipfile; zipfile.ZipFile(sys.argv[1]).extractall('.')" ../dl/pkg.zip
echo "code extraction : $?"
cd Delayed_Retirement_Spain_Replication_v1.0.0 || exit 1
echo "---- README.md"
cat README.md
echo "---- RUN_ALL.R"
cat RUN_ALL.R
echo "---- install_dependencies.R"
cat install_dependencies.R
echo "---- CHECK_ENVIRONMENT.R"
cat CHECK_ENVIRONMENT.R
echo "---- REPRODUCE.py"
cat REPRODUCE.py
echo "---- environment/R_packages_tested.csv"
cat environment/R_packages_tested.csv
echo "---- outputs/R_sessionInfo.txt"
cat outputs/R_sessionInfo.txt
echo "---- docs/MANUSCRIPT_OUTPUT_MAP.md"
cat docs/MANUSCRIPT_OUTPUT_MAP.md
echo "---- docs/VERIFICATION_REPORT.md"
cat docs/VERIFICATION_REPORT.md
echo "---- fichiers livrés (outputs/)"
find outputs -type f | sort
echo "---- LICENSE"
head -5 LICENSE.md
