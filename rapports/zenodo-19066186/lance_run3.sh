#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp rapports/zenodo-19066186/lance_run3.sh rapports/zenodo-19066186/Containerfile.corr2 sd-92569:work/z19066186/
#   bash bin/lance_detache.sh work/z19066186 lance_run3.sh run3_total.log
# 1. construit l'image -corr2 (bibliothèques système de sf et units) au-dessus de -corr ; 2. essai de chargement (sf, units, bayesplot, limSolve,
# nloptr, quadprog, e1071) sans réseau ; 3. si l'essai passe seulement, même commande que lance_run.sh (`Rscript code/99_run_all.R full main`),
# copie propre run3, plafond de 8 h ; 4. archive l'image.
cd ~/work/z19066186 || exit 1
echo "DEBUT $(date -u +%Y-%m-%dT%H:%M:%SZ)"
rm -rf buildc2 && mkdir buildc2
cp Containerfile.corr2 buildc2/
podman build -t replab-19066186-corr2 -f buildc2/Containerfile.corr2 buildc2
echo "code de sortie build : $?"
podman run --rm --network none --cap-drop all --security-opt no-new-privileges --read-only replab-19066186-corr2 Rscript -e 'for (p in c("sf","units","bayesplot","limSolve","nloptr","quadprog","e1071")) { library(p, character.only = TRUE); cat("charge", p, as.character(packageVersion(p)), "\n") }'
rc=$?
echo "essai de chargement : code $rc"
if [ "$rc" -ne 0 ]; then
  echo "ESSAI ECHOUE, run3 non lancé"
  echo "FIN $(date -u +%Y-%m-%dT%H:%M:%SZ)"
  exit 1
fi
mkdir -p ~/images
rm -f ~/images/zenodo-19066186-corr2.tar
podman save -o ~/images/zenodo-19066186-corr2.tar localhost/replab-19066186-corr2
echo "code de sortie save : $?"
sha256sum ~/images/zenodo-19066186-corr2.tar
rm -rf run3 && mkdir run3
cp -a pkg/03-replication-package/. run3/
t0=$(date +%s)
podman run --rm --network none --cap-drop all --security-opt no-new-privileges --read-only --tmpfs /tmp:size=4g \
  -v "$HOME/work/z19066186/run3:/work:rw" -w /work -e HOME=/tmp \
  localhost/replab-19066186-corr2 timeout 28800 Rscript code/99_run_all.R full main > logs/run3.log 2>&1
rc=$?
echo "run3 : code $rc durée $(( $(date +%s) - t0 )) s"
echo "# code $rc" >> logs/run3.log
echo "FIN $(date -u +%Y-%m-%dT%H:%M:%SZ)"
