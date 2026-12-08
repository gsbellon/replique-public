#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp rapports/zenodo-21358842/extrait.sh sd-92569:work/
#   bin/capture.sh rapports/zenodo-21358842/extrait.log 'sh work/extrait.sh'
# Télécharge le paquet (curl seulement, MD5 vérifié contre la fiche), l'extrait dans un dossier neuf (python3 -I, rien n'est exécuté),
# puis lit README (pdftotext), requirements.txt et le décompte des cellules du notebook.
rm -rf work/z21358842 && mkdir -p work/z21358842/pkg || exit 1
cd work/z21358842 || exit 1
curl -sS -f --retry 3 -m 60 -o fiche.json "https://zenodo.org/api/records/21358842" || exit 1
curl -sS -f --retry 3 -m 300 -o paquet.zip "https://zenodo.org/api/records/21358842/files/Replication%20package.zip/content" || exit 1
python3 -I -c "import json; f=json.load(open('fiche.json'))['files'][0]; print(f['checksum'])"
md5sum paquet.zip
python3 -I -c "import zipfile; zipfile.ZipFile('paquet.zip').extractall('pkg')"
pdftotext -layout "pkg/Replication package/README.pdf" readme.txt
cat readme.txt
echo "== requirements"
cat "pkg/Replication package/requirements.txt"
echo "== notebook"
python3 -I -c "
import json
nb = json.load(open('pkg/Replication package/code.ipynb'))
print(nb['metadata'].get('kernelspec'), nb['metadata'].get('language_info', {}).get('version'))
for i, c in enumerate(nb['cells']):
    print(i, c['cell_type'], len(c['source']), len(c.get('outputs', [])))
"
