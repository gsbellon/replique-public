#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp rapports/zenodo-25408581/lance_run.sh sd-92569:work/z25408581/
#   bin/capture.sh rapports/zenodo-25408581/run_total.log 'cd ~/work/z25408581 && sh lance_run.sh'
# Exécute les commandes documentées du README (voir CRITERE.md) dans le conteneur verrouillé : copie propre du paquet
# (pkg/AEL_Replication reste intact), sans réseau, sans capacité, racine en lecture seule, seule la copie montée en
# écriture. Deux exécutions successives sur deux copies (run1, run2) ; la première est celle du verdict.
cd ~/work/z25408581 || exit 1
echo "DEBUT $(date -u +%Y-%m-%dT%H:%M:%SZ)"
rm -rf run1 run2 logs && mkdir run1 run2 logs
for r in run1 run2; do
  cp -a pkg/AEL_Replication/. $r/
  P="podman run --rm --network none --cap-drop all --security-opt no-new-privileges --read-only --tmpfs /tmp -v $HOME/work/z25408581/$r:/work:rw -w /work -e HOME=/tmp -e MPLCONFIGDIR=/tmp localhost/replab-25408581"
  t0=$(date +%s)
  $P sha256sum -c SHA256SUMS_Inputs.txt > logs/$r.1_inputs.log 2>&1
  echo "$r étape 1 (sha256 des entrées) : code $?"
  $P timeout 3600 python -B rebuild_release_panel.py rebuilt_panel.csv > logs/$r.2_rebuild.log 2>&1
  echo "$r étape 2 (rebuild) : code $?"
  $P timeout 3600 python -B run_analysis.py --panel release_panel.csv --output-dir Results > logs/$r.3_analysis.log 2>&1
  echo "$r étape 3 (run_analysis) : code $?"
  $P sha256sum -c SHA256SUMS_Results.txt > logs/$r.4_results_sha.log 2>&1
  echo "$r étape 4 (sha256 des résultats, information) : code $?"
  echo "$r durée $(( $(date +%s) - t0 )) s"
done
echo "FIN $(date -u +%Y-%m-%dT%H:%M:%SZ)"
