#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp rapports/zenodo-25408581/telecharge_extrait.sh sd-92569:work/
#   bin/capture.sh rapports/zenodo-25408581/telechargement.log 'sh work/telecharge_extrait.sh'
# Télécharge sur l'hôte (curl seulement) Replication.zip de la fiche Zenodo 25408581, extrait dans un dossier vide pkg/
# avec python -I (aucun code du paquet n'est exécuté), imprime le MD5, lit le README, les requirements et les sommes.
B=https://zenodo.org/api/records/25408581/files
rm -rf work/z25408581 && mkdir -p work/z25408581/dl work/z25408581/pkg
cd work/z25408581/dl || exit 1
curl -sS -f --retry 3 -m 300 -o pkg.zip "$B/Replication.zip/content" || { echo "ECHEC curl : $?"; exit 1; }
md5sum pkg.zip
cd ../pkg || exit 1
python3 -I -c "import sys, zipfile; zipfile.ZipFile(sys.argv[1]).extractall('.')" ../dl/pkg.zip
echo "code extraction : $?"
cat AEL_Replication/README.md
echo "---- requirements.txt"
cat AEL_Replication/requirements.txt
echo "---- SHA256SUMS_Results.txt"
cat AEL_Replication/SHA256SUMS_Results.txt
echo "---- SHA256SUMS_Inputs.txt"
cat AEL_Replication/SHA256SUMS_Inputs.txt
