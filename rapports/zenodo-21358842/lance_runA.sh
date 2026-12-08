#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp rapports/zenodo-21358842/lance_runA.sh sd-92569:work/z21358842/
#   bin/capture.sh rapports/zenodo-21358842/runA.log 'cd ~/work/z21358842 && sh lance_runA.sh'
# Exécution A : le paquet tel que livré. Copie propre du paquet (pkg/ intact pour la comparaison) ; code.ipynb exécuté de bout
# en bout, sans réseau, sans capacité, racine en lecture seule ; répertoire courant = celui du paquet.
rm -rf runA && mkdir runA
cp -a "pkg/Replication package/." runA/
t0=$(date +%s)
echo "début A : $(date -u +%Y-%m-%dT%H:%M:%SZ)"
podman run --rm --network none --cap-drop all --security-opt no-new-privileges --read-only --tmpfs /tmp \
  -v "$PWD/runA:/work:rw" -v "$PWD/sk_data:/sk_data:ro" -w /work -e HOME=/tmp -e MPLCONFIGDIR=/tmp \
  -e JUPYTER_RUNTIME_DIR=/tmp -e JUPYTER_DATA_DIR=/tmp -e PYTHONDONTWRITEBYTECODE=1 -e SCIKIT_LEARN_DATA=/sk_data \
  localhost/replab-biasvar timeout 3600 jupyter nbconvert --to notebook --execute --ExecutePreprocessor.timeout=-1 \
  --output /work/code.out.ipynb code.ipynb
echo "code A : $? ; durée (s) : $(( $(date +%s) - t0 ))"
ls -la runA
