#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp rapports/zenodo-25761579/lance_run2.sh sd-92569:work/z25761579/
#   bash bin/lance_detache.sh work/z25761579 lance_run2.sh run2_total.log
# Seconde exécution (addendum de CRITERE.md) : trois commandes du README dans l'image verrouillée, JSON livrés supprimés de la copie.
cd ~/work/z25761579 || exit 1
echo "DEBUT $(date -u +%Y-%m-%dT%H:%M:%SZ)"
rm -rf run3 && mkdir run3
cp -a zip/code/. run3/
rm -f run3/results_table1.json run3/results_table2.json run3/results_table3.json
ls run3/results_table*.json 2>&1
P="podman run --rm --network none --cap-drop all --security-opt no-new-privileges --read-only --tmpfs /tmp -v $HOME/work/z25761579/run3:/work:rw -w /work -e HOME=/tmp localhost/replab-25761579"
un() {
  s=$(date +%s)
  $P timeout 129600 python -B ev_rule_sim.py $1 $2 $3 > logs/run3.$1.log 2>&1
  echo "run3 $1 : code $? durée $(( $(date +%s) - s )) s"
}
un table1 300 1600 &
un table2 300 1000 &
un table3 200 800 &
wait
echo "FIN $(date -u +%Y-%m-%dT%H:%M:%SZ)"
