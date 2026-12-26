#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp rapports/zenodo-23368896/prepare.sh sd-92569:work/z23368896/
#   bin/capture.sh rapports/zenodo-23368896/prepare.log 'cd ~/work/z23368896 && sh prepare.sh'
# Extrait l'archive téléchargée (dl/pkg.zip, par work/inspecte.sh) dans pkg/ avec zipfile (aucun code du paquet exécuté),
# puis recherche dans les scripts toute utilisation du réseau, de sous-processus ou de chemins absolus.
rm -rf pkg && mkdir pkg
python3 -I -c "import zipfile; zipfile.ZipFile('dl/pkg.zip').extractall('pkg')"
md5sum dl/pkg.zip
find pkg -type f | sort
echo "--- réseau / sous-processus / système dans les scripts"
grep -rnE "urllib|requests|socket|subprocess|os\.system|http|curl|wget|import ftplib" pkg --include=*.py --include=*.R
echo "--- versions demandées"
grep -rnE "pandas|numpy|pyarrow|openpyxl|statsmodels|scipy|__version__|sys\.version" pkg --include=*.py --include=*.R
