#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp rapports/zenodo-25537437/telecharge_extrait.sh sd-92569:work/
#   bin/capture.sh rapports/zenodo-25537437/telechargement.log 'sh work/telecharge_extrait.sh'
# Télécharge sur l'hôte (curl seulement) Replication_package_WEM.zip de la fiche Zenodo 25537437, extrait dans un dossier vide pkg/
# avec python -I (aucun code du paquet n'est exécuté), imprime le MD5, puis lit les documents du paquet.
B=https://zenodo.org/api/records/25537437/files
rm -rf work/z25537437 && mkdir -p work/z25537437/dl work/z25537437/pkg
cd work/z25537437/dl || exit 1
curl -sS -f --retry 3 -m 300 -o pkg.zip "$B/Replication_package_WEM.zip/content" || { echo "ECHEC curl : $?"; exit 1; }
md5sum pkg.zip
cd ../pkg || exit 1
python3 -I -c "import sys, zipfile; zipfile.ZipFile(sys.argv[1]).extractall('.')" ../dl/pkg.zip
echo "code extraction : $?"
cd Replication_package_WEM || exit 1
ls
for f in README* Zenodo_metadata.txt THIRD_PARTY_DATA.md reference_outputs/README.md R/run_all.R; do
  echo "######## $f"
  cat "$f"
done
echo "######## library/require dans R/"
grep -n -E "library\(|require\(|::" R/*.R
