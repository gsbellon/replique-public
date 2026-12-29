#!/bin/sh
# Exécuté DANS le conteneur par lance_run.sh (monté en /scripts, lecture seule) ; répertoire courant : /work (copie du paquet).
# Lance le run_all.sh livré, inchangé, après avoir posé un repère pour relever les fichiers écrits.
export PYTHONDONTWRITEBYTECODE=1 MPLCONFIGDIR=/tmp
touch /tmp/repere
sleep 2
python3 --version
# run_all.sh appelle `python` : l'image ne le fournit que sous le nom python3 si absent
command -v python || echo "python absent du PATH"
s=$(date +%s)
timeout 10000 sh run_all.sh
echo "run_all.sh code $? durée $(( $(date +%s) - s )) s"
echo "FIN_IN $(date -u +%Y-%m-%dT%H:%M:%SZ)"
find . -type f -newer /tmp/repere -not -path '*/__pycache__/*' | sort > /work/.ecrits.txt
wc -l /work/.ecrits.txt
