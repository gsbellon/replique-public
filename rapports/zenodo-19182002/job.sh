#!/bin/sh
# Appel : sh job.sh <run> <sous-dossier du paquet> <délai en s> <nom du journal> <commande et arguments...>
# Exécute une commande du paquet dans le conteneur Julia verrouillé : sans réseau, sans capacité, racine en lecture
# seule (tmpfs pour /tmp et pour les journaux d'usage de Pkg), seul le dossier de la copie <run> monté en écriture.
# Sortie standard et erreur dans ~/work/z19182002/logs/<run>/<nom>.out et .err ; code et durée sur la sortie de ce script.
R=$1; D=$2; T=$3; N=$4; shift 4
cd ~/work/z19182002 || exit 1
mkdir -p logs/$R
t0=$(date +%s)
podman run --rm --network none --cap-drop all --security-opt no-new-privileges --read-only \
  --tmpfs /tmp --tmpfs /opt/depot/logs \
  -v "$HOME/work/z19182002/$R:/work:rw" -w "/work/$D" -e HOME=/tmp -e JULIA_NUM_THREADS=1 \
  localhost/replab-ptmed timeout "$T" "$@" > "logs/$R/$N.out" 2> "logs/$R/$N.err"
rc=$?
echo "$R $N code $rc durée $(( $(date +%s) - t0 )) s"
