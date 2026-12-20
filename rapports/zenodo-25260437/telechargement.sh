#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp rapports/zenodo-25260437/telechargement.sh sd-92569:work/
#   bin/capture.sh rapports/zenodo-25260437/telechargement.log 'sh work/telechargement.sh'
# Télécharge sur l'hôte (curl seulement) l'archive du dépôt Zenodo 25260437, vérifie le MD5 de la fiche,
# extrait dans un dossier vide pkg/ avec python -I (aucun code du paquet n'est exécuté).
B=https://zenodo.org/api/records/25260437
rm -rf work/z25260437 && mkdir -p work/z25260437/dl work/z25260437/pkg
cd work/z25260437/dl || exit 1
curl -sS -f --retry 3 -m 60 -o fiche.json "$B" || { echo "ECHEC fiche : $?"; exit 1; }
md5=$(python3 -I -c "import sys, json; f=[x for x in json.load(open(sys.argv[1]))['files'] if x['key'].endswith('.zip')][0]; print(f['checksum'].split(':')[1])" fiche.json)
curl -sS -f --retry 3 -m 300 -o pkg.zip "$B/files/Replication%20package.zip/content" || { echo "ECHEC curl : $?"; exit 1; }
echo "$md5  pkg.zip" > MD5.txt
cat MD5.txt
md5sum -c MD5.txt || { echo "MD5 DIFFERENT"; exit 1; }
cd ../pkg || exit 1
python3 -I -c "import sys, zipfile; zipfile.ZipFile(sys.argv[1]).extractall('.')" ../dl/pkg.zip
echo "code extraction : $?"
find . -type f | wc -l
