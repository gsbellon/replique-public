#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp rapports/zenodo-23891111/telechargement.sh sd-92569:work/telechargement_23891111.sh
#   bin/capture.sh rapports/zenodo-23891111/telechargement.log 'sh work/telechargement_23891111.sh'
# Télécharge sur l'hôte (curl seulement) les fichiers de la fiche 23891111 dans work/z23891111/dl, vérifie les MD5 de la fiche,
# extrait l'archive avec python -I dans un dossier vide (aucun code du paquet n'est exécuté), liste l'arbre et affiche README.md.
B=https://zenodo.org/api/records/23891111
rm -rf work/z23891111 && mkdir -p work/z23891111/dl work/z23891111/zip
cd work/z23891111/dl || exit 1
curl -sS -f --retry 3 -m 60 -o fiche.json "$B" || { echo "ECHEC fiche : $?"; exit 1; }
python3 -I -c "import json; [print(f['checksum'].split(':')[1] + '  ' + f['key']) for f in json.load(open('fiche.json'))['files']]" > MD5s.txt
cat MD5s.txt
for n in $(cut -d' ' -f3 MD5s.txt); do
  curl -sS -f --retry 3 -m 120 -o "$n" "$B/files/$n/content" || { echo "ECHEC curl $n : $?"; exit 1; }
done
md5sum -c MD5s.txt || { echo "MD5 DIFFERENT"; exit 1; }
cd ../zip || exit 1
python3 -I -c "import sys, zipfile; zipfile.ZipFile(sys.argv[1]).extractall('.')" ../dl/Replication_Package.zip
echo "extraction : $?"
find . -type f -not -path './__MACOSX/*' -exec ls -l {} +
echo "=== README.md"
cat ../dl/README.md
