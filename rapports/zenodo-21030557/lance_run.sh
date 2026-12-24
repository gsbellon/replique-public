#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp rapports/zenodo-21030557/lance_run.sh sd-92569:work/z21030557/
#   bash bin/lance_detache.sh work/z21030557 lance_run.sh run_total.log
# Exécute les trois commandes documentées du README, section « RUNNING PARTS SEPARATELY » (équivalent de RUN_ALL.py avec
# RUN_SIMULATIONS = False ; voir CRITERE.md), dans le conteneur verrouillé : copie propre du paquet (pkg/replication-package
# reste intact), sans réseau, sans capacité, racine en lecture seule, seule la copie montée en écriture. Chaque commande
# part du dossier de son script, comme le fait RUN_ALL.py. Deux exécutions successives (run1, run2) ; run1 fait le verdict.
cd ~/work/z21030557 || exit 1
echo "DEBUT $(date -u +%Y-%m-%dT%H:%M:%SZ)"
rm -rf run1 run2 logs && mkdir run1 run2 logs
for r in run1 run2; do
  cp -a pkg/replication-package/. $r/
  P="podman run --rm --network none --cap-drop all --security-opt no-new-privileges --read-only --tmpfs /tmp -v $HOME/work/z21030557/$r:/work:rw -e HOME=/tmp -e MPLCONFIGDIR=/tmp -e PYTHONDONTWRITEBYTECODE=1 localhost/replab-21030557"
  t0=$(date +%s)
  $P sh -c 'cd /work/simulations/figures && timeout 7200 python generate_figures.py' > logs/$r.1_figures.log 2>&1
  echo "$r étape 1 (generate_figures.py) : code $?  $(( $(date +%s) - t0 )) s"
  $P sh -c 'cd /work/simulations/tables && timeout 7200 python generate_tables.py' > logs/$r.2_tables.log 2>&1
  echo "$r étape 2 (generate_tables.py) : code $?  $(( $(date +%s) - t0 )) s"
  $P sh -c 'cd /work/replications && timeout 36000 python 00_run_all_empirical.py' > logs/$r.3_empirical.log 2>&1
  echo "$r étape 3 (00_run_all_empirical.py) : code $?  $(( $(date +%s) - t0 )) s"
  echo "$r durée $(( $(date +%s) - t0 )) s"
done
echo "FIN $(date -u +%Y-%m-%dT%H:%M:%SZ)"
