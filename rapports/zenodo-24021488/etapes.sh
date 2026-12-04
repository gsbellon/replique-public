#!/bin/sh
# Exécuté DANS le conteneur (cwd = racine du paquet copié, ici /work) : les six étapes de la route 1 du README.txt, dans l'ordre,
# commandes du README sans modification. Chaque étape imprime son code de sortie.
export MPLBACKEND=Agg APP_USETEX=0 APP_DEVICE=cpu MC_DEVICE=cpu MPLCONFIGDIR=/tmp/mpl
cd /work/Simulations || exit 1
echo "=== étape 1 (Tableau 1) $(date -u +%H:%M:%S)"
python build_rmse_table.py ../expected_output/Simulations/combined_grid_adversarial.csv ../expected_output/Simulations/combined_grid_iterative.csv rmse_table.tex
echo "code étape 1 : $?"
echo "=== étape 2 (Tableaux 2 et 3) $(date -u +%H:%M:%S)"
cp ../expected_output/Simulations/combined_hyp_summary.csv mc_results.csv
python process_mc_hist.py
echo "code étape 2 : $?"
cd /work/Application || exit 1
echo "=== étape 3 (Tableau 4) $(date -u +%H:%M:%S)"
python build_application_table.py ../expected_output/Application/inf_results.csv application_table.csv
echo "code étape 3 : $?"
echo "=== étape 4 (Figure 1) $(date -u +%H:%M:%S)"
python graph_ken.py
echo "code étape 4 : $?"
echo "=== étape 5a (iv_ols_slopes) $(date -u +%H:%M:%S)"
python iv_ols_slopes.py
echo "code étape 5a : $?"
echo "=== étape 5b (check_sieve_bounds) $(date -u +%H:%M:%S)"
python check_sieve_bounds.py
echo "code étape 5b : $?"
cd /work || exit 1
echo "=== étape 6 (intext_numbers) $(date -u +%H:%M:%S)"
python intext_numbers.py
echo "code étape 6 : $?"
echo "=== fin $(date -u +%H:%M:%S)"
