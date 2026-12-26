#!/bin/sh
# Ligne d'appel : voir relit_binaires_complet.py. Même conteneur et mêmes montages que relit_binaires.sh.
cd ~/work/z21712473 || exit 1
podman run --rm --network none --cap-drop all --security-opt no-new-privileges --read-only --tmpfs /tmp -e HOME=/tmp \
  -v "$HOME/work/z21712473/pkg/3-replication-package:/livre:ro" -v "$HOME/work/z21712473/run1:/regen:ro" \
  -v "$HOME/work/z21712473/relit_binaires_complet.py:/relit_binaires_complet.py:ro" \
  localhost/replab-21712473 python /relit_binaires_complet.py /livre /regen
