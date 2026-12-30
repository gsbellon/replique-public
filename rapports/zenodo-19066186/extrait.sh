#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp rapports/zenodo-19066186/extrait.sh sd-92569:work/
#   bin/capture.sh rapports/zenodo-19066186/extrait.log 'sh work/extrait.sh'
# Extrait l'archive déjà téléchargée par inspecte.sh (python3 -I, rien n'est exécuté), puis lit les fichiers texte de
# documentation : liste des fichiers hors données, DEPENDENCY_LOCK.csv, et le début de code/99_run_all.R.
cd work/z19066186 || exit 1
python3 -I -c "import zipfile; zipfile.ZipFile('dl/pkg.zip').extractall('pkg')"
cd pkg/03-replication-package || exit 1
ls
echo "== DEPENDENCY_LOCK.csv"
cat DEPENDENCY_LOCK.csv
echo "== 99_run_all.R"
head -120 code/99_run_all.R
echo "== documentation"
ls *.md *.txt *.pdf 2>/dev/null
