#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp rapports/zenodo-25761579/lance_run.sh sd-92569:work/z25761579/
#   bash bin/lance_detache.sh work/z25761579 lance_run.sh run_total.log
# Exécute les commandes du README (CRITERE.md) puis les quatre scripts de extra/, dans le conteneur verrouillé : copie propre du code
# (zip/code reste intact), sans réseau, sans capacité, racine en lecture seule, seule la copie montée en écriture.
# Les scripts de extra/ se lancent depuis extra/ (ils font sys.path.insert(0, '..')). Deux exécutions indépendantes (run1, run2), lancées côte à côte ; la première est celle du verdict.
cd ~/work/z25761579 || exit 1
echo "DEBUT $(date -u +%Y-%m-%dT%H:%M:%SZ)"
rm -rf run1 run2 logs && mkdir run1 run2 logs
un() {
  r=$1
  cp -a zip/code/. $r/
  P="podman run --rm --network none --cap-drop all --security-opt no-new-privileges --read-only --tmpfs /tmp -v $HOME/work/z25761579/$r:/work:rw -w /work -e HOME=/tmp localhost/replab-25761579"
  PX="podman run --rm --network none --cap-drop all --security-opt no-new-privileges --read-only --tmpfs /tmp -v $HOME/work/z25761579/$r:/work:rw -w /work/extra -e HOME=/tmp localhost/replab-25761579"
  t0=$(date +%s)
  for spec in "table1 300 1600" "table2 300 1000" "table3 200 800"; do
    set -- $spec
    s=$(date +%s)
    $P timeout 7200 python -B ev_rule_sim.py $1 $2 $3 > logs/$r.$1.log 2>&1
    echo "$r $1 : code $? durée $(( $(date +%s) - s )) s"
  done
  for sc in boundary_case table2_spike_check appendix_B_heavy_tails appendix_D_spikes_sqrt_p; do
    s=$(date +%s)
    $PX timeout 7200 python -B $sc.py > logs/$r.$sc.log 2>&1
    echo "$r $sc : code $? durée $(( $(date +%s) - s )) s"
  done
  echo "$r durée totale $(( $(date +%s) - t0 )) s"
}
un run1 &
un run2 &
wait
echo "FIN $(date -u +%Y-%m-%dT%H:%M:%SZ)"
