#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp rapports/zenodo-25878715/telecharge_extrait.sh sd-92569:work/
#   bin/capture.sh rapports/zenodo-25878715/telechargement.log 'sh work/telecharge_extrait.sh'
# Télécharge sur l'hôte (curl seulement) l'archive de la fiche Zenodo 25878715, extrait dans un dossier vide pkg/
# avec python -I (aucun code du paquet n'est exécuté), imprime le MD5 et la liste des fichiers.
B=https://zenodo.org/api/records/25878715/files
rm -rf work/z25878715 && mkdir -p work/z25878715/dl work/z25878715/pkg
cd work/z25878715/dl || exit 1
curl -sS -f --retry 5 --retry-delay 20 -m 300 -o pkg.zip "$B/2027-01-02-eyup-replication-v19.zip/content" || { echo "ECHEC curl : $?"; exit 1; }
md5sum pkg.zip
cd ../pkg || exit 1
python3 -I -c "import sys, zipfile; zipfile.ZipFile(sys.argv[1]).extractall('.')" ../dl/pkg.zip
echo "code extraction : $?"
find . -type f -exec ls -l {} +
