#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp rapports/zenodo-24337499/lance_run.sh sd-92569:work/z24337499/
#   bash bin/lance_detache.sh work/z24337499 lance_run.sh run.log     (détaché ; le journal distant run.log est relevé ensuite
#   par : bin/capture.sh rapports/zenodo-24337499/run.log 'cat ~/work/z24337499/run.log')
# Scripts d'analyse du paquet qui relisent ses enregistrements (README, "Solids paper: result -> script map"),
# dans l'image replab-minply (Python 3.12, numpy 2.1.1, scipy 1.14.1, matplotlib 3.9.2), sans réseau, sans capacité,
# racine en lecture seule. Le paquet est copié dans run/ : l'original reste intact dans pkg/ (compare.sh).
# Aucun script qui exige CalculiX n'est lancé.
rm -rf run && mkdir run
cp -a pkg/. run/
O="--rm --network none --cap-drop all --security-opt no-new-privileges --read-only --tmpfs /tmp"
D="-v $PWD/run:/work:rw -e HOME=/tmp -e PYTHONDONTWRITEBYTECODE=1 -e MPLBACKEND=Agg -e MPLCONFIGDIR=/tmp/mpl -e PYTHONPATH=/work"
date -u +%Y-%m-%dT%H:%M:%SZ
for s in cf_analysis.py b_analysis.py make_tab_hb4.py make_tab_lp.py make_tab_thick.py make_tab_lp_sm.py make_tab_mesh.py fe_analysis.py c_analysis.py revision_tables.py make_tab_delamination_mesh.py make_tab_feasibility.py make_fig_convergence.py fig_dfa.py; do
  echo "=================== (cd solids) python3 $s  $(date -u +%H:%M:%SZ)"
  podman run $O $D -w /work/solids localhost/replab-minply timeout 1800 python3 $s > run_$s.out 2>&1
  echo "code : $?"
  tail -5 run_$s.out
done
for k in B D E; do
  echo "=================== revision_analysis.py $k"
  podman run $O $D -w /work/solids localhost/replab-minply timeout 1800 python3 revision_analysis.py $k revision_2026-11/repeated_runs/runs_$k.jsonl > run_revision_analysis_$k.out 2>&1
  echo "code : $?"
  tail -3 run_revision_analysis_$k.out
  echo "=================== revision_checks.py $k"
  podman run $O $D -w /work/solids localhost/replab-minply timeout 1800 python3 revision_checks.py $k revision_2026-11/repeated_runs/runs_$k.jsonl > run_revision_checks_$k.out 2>&1
  echo "code : $?"
  tail -8 run_revision_checks_$k.out
done
echo "=================== exp4_optimiser_comparison.py --restat"
podman run $O $D -w /work localhost/replab-minply timeout 1800 python3 experiments/exp4_optimiser_comparison.py --restat > run_exp4_restat.out 2>&1
echo "code : $?"
tail -8 run_exp4_restat.out
date -u +%Y-%m-%dT%H:%M:%SZ
