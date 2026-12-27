#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp rapports/zenodo-17552893/telechargement.sh sd-92569:work/telechargement_17552893.sh
#   bin/capture.sh rapports/zenodo-17552893/telechargement.log 'sh work/telechargement_17552893.sh'
# Télécharge sur l'hôte (curl seulement) l'archive du paquet 17552893, vérifie le MD5 de la fiche,
# extrait dans un dossier vide pkg/ avec python -I (aucun code du paquet n'est exécuté), liste le contenu
# (hors .git, .ipynb_checkpoints), convertit README.pdf en texte (pdftotext) et l'affiche avec les fichiers d'environnement.
B=https://zenodo.org/api/records/17552893
rm -rf work/z17552893 && mkdir -p work/z17552893/dl work/z17552893/pkg
cd work/z17552893/dl || exit 1
curl -sS -f --retry 3 -m 60 -o fiche.json "$B" || { echo "ECHEC fiche : $?"; exit 1; }
curl -sS -f --retry 3 -m 300 -o pkg.zip "$B/files/Replication_Package.zip/content" || { echo "ECHEC curl : $?"; exit 1; }
echo "e197665239c5849b619a12c806462de5  pkg.zip" > MD5.txt
md5sum -c MD5.txt || { echo "MD5 DIFFERENT"; exit 1; }
cd ../pkg || exit 1
python3 -I -c "import sys, zipfile; zipfile.ZipFile(sys.argv[1]).extractall('.')" ../dl/pkg.zip
echo "code extraction : $?"
find . -type f -not -path './__MACOSX/*' | wc -l
find . -type f -not -path './__MACOSX/*' -exec ls -l {} +
pdftotext -layout Replication_Package/README.pdf ../README.txt
echo "code pdftotext : $?"
cat ../README.txt
cat Replication_Package/my-virtenv-py38/environment.yml Replication_Package/my-virtenv-py38/packages.txt Replication_Package/my-virtenv-py310/environment.yml Replication_Package/my-virtenv-py310/packages.txt
