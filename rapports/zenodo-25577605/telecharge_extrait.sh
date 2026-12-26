#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp rapports/zenodo-25577605/telecharge_extrait.sh sd-92569:work/
#   bin/capture.sh rapports/zenodo-25577605/telechargement.log 'sh work/telecharge_extrait.sh'
# Télécharge sur l'hôte (curl seulement) l'archive de la fiche Zenodo 25577605, extrait dans un dossier vide pkg/
# avec python -I (aucun code du paquet n'est exécuté), imprime le MD5, lit le README, les requirements et l'en-tête des scripts.
B=https://zenodo.org/api/records/25577605/files
rm -rf work/z25577605 && mkdir -p work/z25577605/dl work/z25577605/pkg
cd work/z25577605/dl || exit 1
curl -sS -f --retry 3 -m 300 -o pkg.zip "$B/Liu_Zeng_Huang_locked_share_zenodo.zip/content" || { echo "ECHEC curl : $?"; exit 1; }
md5sum pkg.zip
cd ../pkg || exit 1
python3 -I -c "import sys, zipfile; zipfile.ZipFile(sys.argv[1]).extractall('.')" ../dl/pkg.zip
echo "code extraction : $?"
cat README.md
echo "---- requirements.txt"
cat requirements.txt
echo "---- code/reproduce.py (tête)"
head -80 code/reproduce.py
echo "---- data/checks.json"
cat data/checks.json
echo "---- grep réseau"
grep -n -i -E "http|urllib|requests|socket|subprocess|os.system" code/reproduce.py code/locked_share.py
