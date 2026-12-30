#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp rapports/zenodo-19066186/lance_build_corr.sh rapports/zenodo-19066186/Containerfile.corr sd-92569:work/z19066186/
#   bin/lance_detache.sh work/z19066186 lance_build_corr.sh build_corr_total.log
# Construit l'image corrigée (Hors paquet) au-dessus de l'image livrée, relève les versions des paquets du verrou et des paquets ajoutés, archive.
cd ~/work/z19066186 || exit 1
echo "DEBUT $(date -u +%Y-%m-%dT%H:%M:%SZ)"
rm -rf buildc && mkdir buildc
cp Containerfile.corr buildc/
podman build -t replab-19066186-corr -f buildc/Containerfile.corr buildc
echo "code de sortie build : $?"
podman run --rm --network none --cap-drop all --security-opt no-new-privileges --read-only replab-19066186-corr Rscript -e 'ip <- installed.packages(); p <- c("Rcpp","RcppArmadillo","Matrix","progress","dplyr","tidyr","ggplot2","stringr","knitr","rmarkdown","kableExtra","ggpattern","purrr","readr","glue","coda","mcmcse","posterior","limSolve","nloptr","quadprog","e1071","bayesplot"); print(ip[p, c("Package", "Version")], quote = FALSE)'
mkdir -p ~/images
rm -f ~/images/zenodo-19066186-corr.tar
podman save -o ~/images/zenodo-19066186-corr.tar localhost/replab-19066186-corr
echo "code de sortie save : $?"
sha256sum ~/images/zenodo-19066186-corr.tar
echo "FIN $(date -u +%Y-%m-%dT%H:%M:%SZ)"
