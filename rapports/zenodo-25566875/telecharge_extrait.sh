#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp rapports/zenodo-25566875/telecharge_extrait.sh sd-92569:work/
#   bin/capture.sh rapports/zenodo-25566875/telechargement.log 'sh work/telecharge_extrait.sh'
# Télécharge sur l'hôte (curl seulement) l'archive de la fiche Zenodo 25566875, extrait dans un dossier vide pkg/
# avec python -I (aucun code du paquet n'est exécuté), imprime le MD5 et lit le README, les requirements et run_all.py.
B=https://zenodo.org/api/records/25566875/files
rm -rf work/z25566875 && mkdir -p work/z25566875/dl work/z25566875/pkg
cd work/z25566875/dl || exit 1
curl -sS -f --retry 3 -m 300 -o pkg.zip "$B/Nuril_2026_convergence_clubs_replication_package_v1.1.zip/content" || { echo "ECHEC curl : $?"; exit 1; }
md5sum pkg.zip
cd ../pkg || exit 1
python3 -I -c "import sys, zipfile; zipfile.ZipFile(sys.argv[1]).extractall('.')" ../dl/pkg.zip
echo "code extraction : $?"
find . -type f | sort
cat replication_package/README.md
echo "---- requirements.txt"
cat replication_package/requirements.txt
echo "---- run_all.py"
cat replication_package/code/run_all.py
