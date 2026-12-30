#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp rapports/zenodo-24634933/telechargement.sh sd-92569:work/telechargement_24634933.sh
#   bin/capture.sh rapports/zenodo-24634933/telechargement.log 'sh work/telechargement_24634933.sh'
# Télécharge sur l'hôte (curl seulement) l'archive du paquet 24634933, vérifie le MD5 de la fiche,
# extrait dans un dossier vide pkg/ avec python -I (aucun code du paquet n'est exécuté), liste le contenu
# et affiche README.md, requirements.txt et la fiche (description, relations).
B=https://zenodo.org/api/records/24634933
rm -rf work/z24634933 && mkdir -p work/z24634933/dl work/z24634933/pkg
cd work/z24634933/dl || exit 1
curl -sS -f --retry 3 -m 60 -o fiche.json "$B" || { echo "ECHEC fiche : $?"; exit 1; }
python3 -I -c "import json; f=[x for x in json.load(open('fiche.json'))['files'] if x['key'].endswith('.zip')][0]; print(f['checksum'].split(':')[1] + '  pkg.zip'); print(f['key'])" > MD5.txt
cat MD5.txt
head -1 MD5.txt > MD5s.txt
curl -sS -f --retry 3 -m 300 -o pkg.zip "$B/files/ASMBI_Zenodo_Replication_Package_v1_3.zip/content" || { echo "ECHEC curl : $?"; exit 1; }
md5sum -c MD5s.txt || { echo "MD5 DIFFERENT"; exit 1; }
cd ../pkg || exit 1
python3 -I -c "import sys, zipfile; zipfile.ZipFile(sys.argv[1]).extractall('.')" ../dl/pkg.zip
echo "code extraction : $?"
find . -type f -not -path './__MACOSX/*' -exec ls -l {} +
echo "=== README.md"
cat AI_Evaluation_Transfer_Replication/README.md
echo "=== requirements.txt"
cat AI_Evaluation_Transfer_Replication/requirements.txt
echo "=== fiche : description, relations, créateurs"
python3 -I -c "import json; m=json.load(open('../dl/fiche.json'))['metadata']; print(m.get('description')); print(m.get('related_identifiers')); print(m.get('creators'))"
