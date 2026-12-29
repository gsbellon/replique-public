#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp rapports/zenodo-25197372/resolve.sh sd-92569:work/resolve_25197372.sh
#   bin/capture.sh rapports/zenodo-25197372/resolve.log 'sh work/resolve_25197372.sh'
# Le paquet n'épingle que des bornes basses (numpy>=2.0, scipy>=1.11, matplotlib>=3.7). Ce script résout ces bornes dans
# un conteneur jetable (réseau seulement pour pip, aucun code du paquet) et relève les versions : elles sont ensuite
# écrites en versions exactes dans requirements.txt.
podman run --rm docker.io/library/python@sha256:1284ed9f6807edb3fb05db99bce501971395b964ea445bc6d19d4eb5712ffeb6 \
  sh -c 'python3 --version; pip install --no-cache-dir "numpy>=2.0" "scipy>=1.11" "matplotlib>=3.7" >/dev/null 2>&1; pip freeze'
