#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp rapports/zenodo-25197372/telechargement.sh sd-92569:work/telechargement_25197372.sh
#   bin/capture.sh rapports/zenodo-25197372/telechargement.log 'sh work/telechargement_25197372.sh'
# Télécharge sur l'hôte (curl seulement) l'archive du paquet 25197372, vérifie le MD5 de la fiche,
# extrait dans un dossier vide pkg/ avec python -I (aucun code du paquet n'est exécuté), liste le contenu
# et affiche README.md et les fichiers de dépendances.
B=https://zenodo.org/api/records/25197372
rm -rf work/z25197372 && mkdir -p work/z25197372/dl work/z25197372/pkg
cd work/z25197372/dl || exit 1
curl -sS -f --retry 3 -m 60 -o fiche.json "$B" || { echo "ECHEC fiche : $?"; exit 1; }
python3 -I -c "import json; f=json.load(open('fiche.json'))['files'][0]; print(f['checksum'].split(':')[1] + '  pkg.zip'); print(f['key'])" > MD5.txt
cat MD5.txt
head -1 MD5.txt > MD5s.txt
curl -sS -f --retry 3 -m 300 -o pkg.zip "$B/files/replication_package_v1.0.1.zip/content" || { echo "ECHEC curl : $?"; exit 1; }
md5sum -c MD5s.txt || { echo "MD5 DIFFERENT"; exit 1; }
cd ../pkg || exit 1
python3 -I -c "import sys, zipfile; zipfile.ZipFile(sys.argv[1]).extractall('.')" ../dl/pkg.zip
echo "code extraction : $?"
find . -type f -not -path './__MACOSX/*' -exec ls -l {} +
find . -iname 'readme*' -o -iname 'requirements*' -o -iname 'environment*' -o -iname 'Makefile' -o -iname 'run*.sh'
echo "=== README.md"
cat replication_package/README.md
echo "=== requirements.txt"
cat replication_package/requirements.txt
echo "=== run_all.sh"
cat replication_package/run_all.sh
