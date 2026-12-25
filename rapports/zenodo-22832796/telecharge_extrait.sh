#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp rapports/zenodo-22832796/telecharge_extrait.sh sd-92569:work/
#   bash bin/capture.sh rapports/zenodo-22832796/telechargement.log 'sh work/telecharge_extrait.sh'
# Télécharge sur l'hôte (curl seulement) le zip de la fiche Zenodo 22832796, extrait dans un dossier vide pkg/
# avec python -I (aucun code du paquet n'est exécuté), imprime le MD5 et la liste des fichiers.
B=https://zenodo.org/api/records/22832796/files
rm -rf work/z22832796 && mkdir -p work/z22832796/dl work/z22832796/pkg
cd work/z22832796/dl || exit 1
curl -sS -f --retry 3 -m 300 -o pkg.zip "$B/BayerKuhn_JobLevelsAndWages_replication.zip/content" || { echo "ECHEC curl : $?"; exit 1; }
md5sum pkg.zip
cd ../pkg || exit 1
python3 -I -c "import sys, zipfile; zipfile.ZipFile(sys.argv[1]).extractall('.')" ../dl/pkg.zip
echo "code extraction : $?"
find . -type f | sort
