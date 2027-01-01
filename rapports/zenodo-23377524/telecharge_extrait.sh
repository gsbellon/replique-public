#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp rapports/zenodo-23377524/telecharge_extrait.sh sd-92569:work/
#   bash bin/capture.sh rapports/zenodo-23377524/telechargement.log 'sh work/telecharge_extrait.sh'
# Télécharge sur l'hôte (curl seulement) le zip de la fiche Zenodo 23377524, extrait dans un dossier vide pkg/
# avec python -I (aucun code du paquet n'est exécuté), imprime le MD5 et la liste des fichiers.
B=https://zenodo.org/api/records/23377524/files
rm -rf work/z23377524 && mkdir -p work/z23377524/dl work/z23377524/pkg
cd work/z23377524/dl || exit 1
curl -sS -f --retry 3 -m 300 -o pkg.zip "$B/replication_package.zip/content" || { echo "ECHEC curl : $?"; exit 1; }
md5sum pkg.zip
cd ../pkg || exit 1
python3 -I -c "import sys, zipfile; zipfile.ZipFile(sys.argv[1]).extractall('.')" ../dl/pkg.zip
echo "code extraction : $?"
find . -type f | sort
