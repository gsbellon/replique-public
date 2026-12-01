#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp rapports/zenodo-24076071/lance_run.sh sd-92569:work/z24076071/
#   bash bin/lance_detache.sh work/z24076071 lance_run.sh run_total.log
# Relevé : bash bin/capture.sh rapports/zenodo-24076071/run.log 'tail -c 6000 ~/work/z24076071/run_total.log'
# Commande documentée par le README du paquet : python run_parallel.py --workers 8 (toutes les étapes).
# Image replab-mixcnc, sans réseau, sans capacité, racine en lecture seule, copie du paquet dans run/ ; l'original reste intact dans pkg/.
# Borne : cinq jours (timeout 432000).
date -u +%Y-%m-%dT%H:%M:%SZ
nproc
rm -rf run && mkdir run
cp -a pkg/replication-package/. run/
podman run --rm --network none --cap-drop all --security-opt no-new-privileges --read-only --tmpfs /tmp \
  -v "$PWD/run:/work:rw" -w /work -e HOME=/tmp -e MPLCONFIGDIR=/tmp -e PYTHONDONTWRITEBYTECODE=1 \
  localhost/replab-mixcnc timeout 432000 python run_parallel.py --workers 8
echo "code de sortie run : $?"
date -u +%Y-%m-%dT%H:%M:%SZ
echo "FIN"
