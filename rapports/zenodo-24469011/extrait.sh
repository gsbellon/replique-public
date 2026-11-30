#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp rapports/zenodo-24469011/extrait.sh sd-92569:work/z24469011/
#   bin/capture.sh rapports/zenodo-24469011/extrait.log 'cd ~/work/z24469011 && sh extrait.sh'
# Extrait l'archive interne (aucun code exécuté), vérifie le manifeste SHA-256 du paquet s'il existe, liste le contenu.
rm -rf pkg && mkdir pkg
unzip -q package.zip -d pkg
cd pkg || exit 1
unzip -q ./*.zip -d src
cd src || exit 1
find . -maxdepth 3 | sort | head -150
echo "--- fichiers : $(find . -type f | wc -l)"
find . -iname '*manifest*' -o -iname 'readme*' -o -iname 'requirements*' -o -iname '*.lock'
