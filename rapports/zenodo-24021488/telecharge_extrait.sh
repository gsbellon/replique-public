#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp rapports/zenodo-24021488/telecharge_extrait.sh sd-92569:work/
#   bin/capture.sh rapports/zenodo-24021488/telechargement.log 'sh work/telecharge_extrait.sh'
# Télécharge sur l'hôte (curl seulement) l'archive de la fiche Zenodo 24021488, vérifie le MD5 de la fiche,
# extrait dans un dossier vide pkg/ avec python -I (aucun code du paquet n'est exécuté), liste le contenu hors CI_files.
B=https://zenodo.org/api/records/24021488/files
rm -rf work/z24021488 && mkdir -p work/z24021488/dl work/z24021488/pkg
cd work/z24021488/dl || exit 1
curl -sS -f --retry 3 -m 300 -o pkg.zip "$B/replication_package.zip/content" || { echo "ECHEC curl : $?"; exit 1; }
echo "3b1463e4bd076c54c65e559cb68bfe0f  pkg.zip" > MD5.txt
md5sum -c MD5.txt || { echo "MD5 DIFFERENT"; exit 1; }
cd ../pkg || exit 1
python3 -I -c "import sys, zipfile; zipfile.ZipFile(sys.argv[1]).extractall('.')" ../dl/pkg.zip
echo "code extraction : $?"
find . -type f | wc -l
find . -type f -not -path '*/CI_files/*' -not -path '*/__MACOSX/*' -exec ls -l {} +
