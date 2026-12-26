#!/bin/bash
# Usage : bash bin/corps_recu.sh <RECU.eml> <sortie.txt>
# Écrit le corps text/plain décodé d'un message reçu (voir corps_recu.py).
set -eu
cd "$(dirname "$0")/.."
python3 -I bin/corps_recu.py "$1" "$2"
