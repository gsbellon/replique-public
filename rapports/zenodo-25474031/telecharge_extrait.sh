#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp rapports/zenodo-25474031/telecharge_extrait.sh sd-92569:work/
#   bin/capture.sh rapports/zenodo-25474031/telechargement.log 'sh work/telecharge_extrait.sh'
# Télécharge sur l'hôte (curl seulement) l'archive de la fiche Zenodo 25474031, extrait dans un dossier vide pkg/
# avec python -I (aucun code du paquet n'est exécuté), imprime le MD5 et lit le README et les requirements.
B=https://zenodo.org/api/records/25474031/files
rm -rf work/z25474031 && mkdir -p work/z25474031/dl work/z25474031/pkg
cd work/z25474031/dl || exit 1
curl -sS -f --retry 3 -m 300 -o pkg.zip "$B/Nuril_2026_convergence_clubs_replication_package_v1.0.zip/content" || { echo "ECHEC curl : $?"; exit 1; }
md5sum pkg.zip
cd ../pkg || exit 1
python3 -I -c "import sys, zipfile; zipfile.ZipFile(sys.argv[1]).extractall('.')" ../dl/pkg.zip
echo "code extraction : $?"
cat replication_package/README.md
echo "---- requirements.txt"
cat replication_package/requirements.txt
echo "---- run_all.py"
cat replication_package/code/run_all.py
