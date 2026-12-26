#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp rapports/zenodo-25577605/lance_run.sh sd-92569:work/z25577605/
#   bin/capture.sh rapports/zenodo-25577605/run_total.log 'cd ~/work/z25577605 && sh lance_run.sh'
# Exécute la commande documentée du README (python code/reproduce.py output) dans le conteneur verrouillé : copie propre du
# paquet (pkg/ reste intact), sans réseau, sans capacité, racine en lecture seule, seule la copie montée en écriture.
# Deux exécutions successives sur deux copies (run1, run2) ; la première est celle du verdict.
cd ~/work/z25577605 || exit 1
echo "DEBUT $(date -u +%Y-%m-%dT%H:%M:%SZ)"
rm -rf run1 run2 logs && mkdir run1 run2 logs
for r in run1 run2; do
  cp -a pkg/. $r/
  P="podman run --rm --network none --cap-drop all --security-opt no-new-privileges --read-only --tmpfs /tmp -v $HOME/work/z25577605/$r:/work:rw -w /work -e HOME=/tmp -e MPLCONFIGDIR=/tmp localhost/replab-25577605"
  t0=$(date +%s)
  $P timeout 3000 python -B code/reproduce.py output > logs/$r.reproduce.log 2>&1
  echo "$r reproduce.py : code $?"
  echo "$r durée $(( $(date +%s) - t0 )) s"
done
echo "FIN $(date -u +%Y-%m-%dT%H:%M:%SZ)"
