#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp rapports/zenodo-24337499/telecharge_extrait.sh sd-92569:work/
#   bin/capture.sh rapports/zenodo-24337499/telechargement.log 'sh work/telecharge_extrait.sh'
# Télécharge sur l'hôte (curl seulement) l'archive de la fiche Zenodo 24337499, vérifie le MD5 de la fiche,
# extrait dans un dossier vide pkg/ avec python -I (aucun code du paquet n'est exécuté), liste le contenu.
B=https://zenodo.org/api/records/24337499/files
rm -rf work/z24337499 && mkdir -p work/z24337499/dl work/z24337499/pkg
cd work/z24337499/dl || exit 1
curl -sS -f --retry 3 -m 300 -o pkg.zip "$B/composite-minply-v1.2.0.zip/content" || { echo "ECHEC curl : $?"; exit 1; }
echo "53f5e97b8fb63c7949aeb49ee5d2a7ac  pkg.zip" > MD5.txt
md5sum -c MD5.txt || { echo "MD5 DIFFERENT"; exit 1; }
cd ../pkg || exit 1
python3 -I -c "import sys, zipfile; zipfile.ZipFile(sys.argv[1]).extractall('.')" ../dl/pkg.zip
echo "code extraction : $?"
find . -type f | wc -l
find . -maxdepth 3 -type d
find . -maxdepth 2 -type f
