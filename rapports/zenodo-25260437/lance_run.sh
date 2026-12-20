#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp rapports/zenodo-25260437/lance_run.sh sd-92569:work/z25260437/
#   bin/lance_detache.sh work/z25260437 lance_run.sh run_total.log
# Exécute la commande documentée `julia main.jl` dans le conteneur Julia verrouillé : copie propre du paquet (pkg/ reste
# intact), sans réseau, sans capacité, racine en lecture seule (tmpfs pour /tmp et les journaux d'usage de Pkg), seule
# la copie montée en écriture. Délai : 4 h. Versions résolues relevées dans versions.log.
cd ~/work/z25260437 || exit 1
echo "DEBUT $(date -u +%Y-%m-%dT%H:%M:%SZ)"
rm -rf run logs && mkdir run logs
cp -a "pkg/Replication package/." run/
podman run --rm --network none --cap-drop all --security-opt no-new-privileges --read-only --tmpfs /tmp --tmpfs /opt/depot/logs \
  -e HOME=/tmp localhost/replab-evpc julia --project=/opt/proj -e 'import Pkg; println(VERSION); Pkg.status(mode=Pkg.PKGMODE_MANIFEST)' > logs/versions.log 2>&1
echo "versions code $?"
t0=$(date +%s)
podman run --rm --network none --cap-drop all --security-opt no-new-privileges --read-only \
  --tmpfs /tmp --tmpfs /opt/depot/logs \
  -v "$HOME/work/z25260437/run:/work:rw" -w /work -e HOME=/tmp \
  localhost/replab-evpc timeout 14400 julia main.jl > logs/main.out 2> logs/main.err
echo "julia main.jl code $? durée $(( $(date +%s) - t0 )) s"
echo "FIN $(date -u +%Y-%m-%dT%H:%M:%SZ)"
