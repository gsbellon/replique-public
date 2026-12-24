#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp rapports/zenodo-22108378/telecharge_extrait.sh sd-92569:work/
#   bin/capture.sh rapports/zenodo-22108378/telechargement.log 'sh work/telecharge_extrait.sh'
# Télécharge sur l'hôte (curl seulement) l'archive de la fiche Zenodo 22108378, vérifie le MD5 de la fiche,
# extrait dans un dossier vide pkg/ avec python -I (aucun code du paquet n'est exécuté), liste le contenu hors __MACOSX.
B=https://zenodo.org/api/records/22108378/files
rm -rf work/z22108378 && mkdir -p work/z22108378/dl work/z22108378/pkg
cd work/z22108378/dl || exit 1
curl -sS -f --retry 3 -m 300 -o pkg.zip "$B/Replication%20package.zip/content" || { echo "ECHEC curl : $?"; exit 1; }
echo "afa29a29ce4f6eea1ccfe7999f512d9c  pkg.zip" > MD5.txt
md5sum -c MD5.txt || { echo "MD5 DIFFERENT"; exit 1; }
cd ../pkg || exit 1
python3 -I -c "import sys, zipfile; zipfile.ZipFile(sys.argv[1]).extractall('.')" ../dl/pkg.zip
echo "code extraction : $?"
find . -type f | wc -l
find . -type f -not -path '*/__MACOSX/*' -exec ls -l {} +
