#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp rapports/zenodo-21030557/telecharge_extrait.sh sd-92569:work/
#   bin/capture.sh rapports/zenodo-21030557/telechargement.log 'sh work/telecharge_extrait.sh'
# Télécharge sur l'hôte (curl seulement) 3-replication-package.zip de la fiche Zenodo 21030557, extrait dans un dossier vide pkg/
# avec python -I (aucun code du paquet n'est exécuté), imprime le MD5, lit le README et les requirements.
B=https://zenodo.org/api/records/21030557/files
rm -rf work/z21030557 && mkdir -p work/z21030557/dl work/z21030557/pkg
cd work/z21030557/dl || exit 1
curl -sS -f --retry 3 -m 300 -o pkg.zip "$B/3-replication-package.zip/content" || { echo "ECHEC curl : $?"; exit 1; }
md5sum pkg.zip
cd ../pkg || exit 1
python3 -I -c "import sys, zipfile; zipfile.ZipFile(sys.argv[1]).extractall('.')" ../dl/pkg.zip
echo "code extraction : $?"
cat replication-package/README.txt
echo "---- requirements.txt"
cat replication-package/requirements.txt
echo "---- RUN_ALL.py"
cat replication-package/RUN_ALL.py
echo "---- fichiers livrés (results/)"
find replication-package/results -type f | sort
echo "---- x13bin/linux-x86_64"
ls -la replication-package/utils/x13bin/linux-x86_64
