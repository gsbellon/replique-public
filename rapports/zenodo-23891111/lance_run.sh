#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp rapports/zenodo-23891111/lance_run.sh sd-92569:work/z23891111/
#   bash bin/lance_detache.sh work/z23891111 lance_run.sh run_total.log
# Exécute la commande documentée `julia --project=. run_monetary_policy.jl` (README, « Instructions for the Replicator ») dans
# le conteneur Julia 1.12.2 verrouillé : copie propre de All/ (zip/ reste intact), sans réseau, sans capacité, SKIP_INSTANTIATE=1
# (variable prévue par le script du paquet : les dépendances sont déjà dans l'image), seule la copie montée en écriture.
# Le système de fichiers racine du conteneur reste inscriptible (pas de --read-only) : une recompilation de cache de Julia
# en a besoin ; il n'est pas celui de l'hôte. Délai : 40 h.
cd ~/work/z23891111 || exit 1
echo "DEBUT $(date -u +%Y-%m-%dT%H:%M:%SZ)"
rm -rf run logs && mkdir run logs
cp -a zip/Replication_Package/All/. run/
rm -f run/output/monetary_policy/*
podman run --rm --network none --cap-drop all --security-opt no-new-privileges --tmpfs /tmp --tmpfs /opt/depot/logs \
  -e HOME=/tmp localhost/replab-mrr julia --project=/opt/proj -e 'import Pkg; println(VERSION); Pkg.status(mode=Pkg.PKGMODE_MANIFEST)' > logs/versions.log 2>&1
echo "versions code $?"
t0=$(date +%s)
podman run --rm --network none --cap-drop all --security-opt no-new-privileges --tmpfs /tmp --tmpfs /opt/depot/logs \
  -v "$HOME/work/z23891111/run:/work:rw" -w /work -e HOME=/tmp -e SKIP_INSTANTIATE=1 \
  localhost/replab-mrr timeout 144000 julia --project=. run_monetary_policy.jl > logs/mp.out 2> logs/mp.err
echo "run_monetary_policy.jl code $? durée $(( $(date +%s) - t0 )) s"
echo "FIN $(date -u +%Y-%m-%dT%H:%M:%SZ)"
