#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp rapports/zenodo-18589897/telecharge_extrait.sh sd-92569:work/
#   bin/capture.sh rapports/zenodo-18589897/telechargement.log 'sh work/telecharge_extrait.sh'
# Télécharge sur l'hôte (curl seulement) l'archive de la fiche Zenodo 18589897, vérifie son MD5 contre celui de la fiche,
# extrait dans un dossier vide pkg/ avec python -I (aucun code du paquet n'est exécuté), liste le contenu.
rm -rf work/z18589897 && mkdir -p work/z18589897/dl work/z18589897/pkg
cd work/z18589897/dl || exit 1
curl -sS -f --retry 3 -m 60 -o fiche.json "https://zenodo.org/api/records/18589897" || { echo "ECHEC fiche"; exit 1; }
md5=$(python3 -I -c "import sys, json; print([x for x in json.load(open(sys.argv[1]))['files'] if x['key'].endswith('.zip')][0]['checksum'].split(':')[1])" fiche.json)
echo "MD5 de la fiche : $md5"
curl -sS -f --retry 3 -m 300 -o pkg.zip "https://zenodo.org/api/records/18589897/files/Replication%20Package.zip/content" || { echo "ECHEC curl : $?"; exit 1; }
echo "$md5  pkg.zip" > MD5.txt
md5sum -c MD5.txt || { echo "MD5 DIFFERENT"; exit 1; }
cd ../pkg || exit 1
python3 -I -c "import sys, zipfile; zipfile.ZipFile(sys.argv[1]).extractall('.')" ../dl/pkg.zip
echo "code extraction : $?"
find . -type f -exec ls -l {} +
