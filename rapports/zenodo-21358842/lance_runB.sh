#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp rapports/zenodo-21358842/lance_runB.sh rapports/zenodo-21358842/corrige.py sd-92569:work/z21358842/
#   bin/lance_detache.sh work/z21358842 lance_runB.sh run_B_total.log
# Exécution B (README : 7 à 12 h) : copie propre du paquet, cellule 0 corrigée par corrige.py (hors paquet), puis code.ipynb
# corrigé exécuté de bout en bout dans l'image corrigée replab-biasvar-corr (matplotlib-inline 0.1.6, Containerfile.corr), sans réseau, sans capacité, racine en lecture seule.
# Journal : run_B_total.log, jusqu'à la ligne « FIN B ».
cd ~/work/z21358842 || exit 1
rm -rf runB && mkdir runB
cp -a "pkg/Replication package/." runB/
python3 -I corrige.py "pkg/Replication package/code.ipynb" runB/code.corr.ipynb
echo "début B : $(date -u +%Y-%m-%dT%H:%M:%SZ)"
t0=$(date +%s)
podman run --rm --network none --cap-drop all --security-opt no-new-privileges --read-only --tmpfs /tmp \
  -v "$PWD/runB:/work:rw" -v "$PWD/sk_data:/sk_data:ro" -w /work -e HOME=/tmp -e MPLCONFIGDIR=/tmp \
  -e JUPYTER_RUNTIME_DIR=/tmp -e JUPYTER_DATA_DIR=/tmp -e PYTHONDONTWRITEBYTECODE=1 -e SCIKIT_LEARN_DATA=/sk_data \
  localhost/replab-biasvar-corr timeout 72000 jupyter nbconvert --to notebook --execute --ExecutePreprocessor.timeout=-1 \
  --output /work/code.out.ipynb code.corr.ipynb
echo "code B : $? ; durée (s) : $(( $(date +%s) - t0 ))"
ls -la runB
echo "FIN B $(date -u +%Y-%m-%dT%H:%M:%SZ)"
