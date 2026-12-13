#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp rapports/zenodo-24498719/extrait.sh sd-92569:work/extrait_24498719.sh
#   bin/capture.sh rapports/zenodo-24498719/extrait.log 'sh work/extrait_24498719.sh'
# Extrait l'archive (module zipfile de python, mode isolé) dans pkg/ (original, jamais monté en écriture), garde le zip intact.
# Rien du paquet n'est exécuté.
cd work/z24498719 || exit 1
rm -rf pkg && mkdir pkg
python3 -I -m zipfile -e package.zip pkg
ls pkg/*
du -sh pkg
