#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp rapports/zenodo-17552893/lance_run.sh sd-92569:work/z17552893/
#   bin/lance_detache.sh work/z17552893 lance_run.sh run_total.log
# Deux exécutions en parallèle (un cœur chacune sur 8), chacune sur une copie propre du dossier concerné du paquet
# (pkg/ reste intact), dans le conteneur verrouillé : sans réseau, sans capacité, racine en lecture seule, seul le
# dossier de la copie monté en écriture. Délai par exécution : 12 h.
cd ~/work/z17552893 || exit 1
echo "DEBUT $(date -u +%Y-%m-%dT%H:%M:%SZ)"
rm -rf runEA runF67 logs && mkdir runEA runF67 logs
cp -a pkg/Replication_Package/Empirical-Application/. runEA/
cp -a pkg/Replication_Package/Figures6-7/. runF67/
run() {
  d=$1; s=$2; n=$3
  t0=$(date +%s)
  podman run --rm --network none --cap-drop all --security-opt no-new-privileges --read-only --tmpfs /tmp \
    -v "$HOME/work/z17552893/$d:/work:rw" -w /work -e HOME=/tmp -e MPLCONFIGDIR=/tmp \
    localhost/replab-17552893 timeout 43200 python3 "$s" > "logs/$n.out" 2> "logs/$n.err"
  echo "$n code $? durée $(( $(date +%s) - t0 )) s fin $(date -u +%Y-%m-%dT%H:%M:%SZ)"
}
run runF67 figures6-7.py F67 &
run runEA empirical-application.py EA &
wait
echo "FIN $(date -u +%Y-%m-%dT%H:%M:%SZ)"
