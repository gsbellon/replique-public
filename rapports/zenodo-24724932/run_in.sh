#!/bin/sh
# Exécuté DANS le conteneur par lance_run.sh (monté en /scripts, lecture seule) ; répertoire courant : /work (copie du paquet).
# Commande documentée par le README du paquet : python run_all.py. Rien d'autre (CRITERE.md).
export PYTHONDONTWRITEBYTECODE=1 MPLCONFIGDIR=/tmp PYTHONIOENCODING=utf-8
touch /tmp/repere
sleep 2
echo "DEBUT_IN $(date -u +%Y-%m-%dT%H:%M:%SZ)"
s=$(date +%s)
python run_all.py
echo "run_all.py code $? durée $(( $(date +%s) - s )) s"
echo "FIN_IN $(date -u +%Y-%m-%dT%H:%M:%SZ)"
find . -type f -newer /tmp/repere -not -path '*/__pycache__/*' | sort > /work/.ecrits.txt
wc -l /work/.ecrits.txt
