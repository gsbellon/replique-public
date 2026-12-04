# Critère de *reproduit* — zenodo-24021488 (écrit le 2026-12-04, avant toute exécution du paquet)

Portée visée : **paquet** (article 6 ter). La fiche Zenodo cite l'article (*Quantitative Economics*, « conditionally accepted ») sans DOI de revue ; l'article n'est pas lu : aucune prétention de portée *article*.

Commande documentée (README.txt, « Route 1 — rebuild every exhibit from the shipped intermediates », « minutes, no training ») : six étapes, depuis la racine du paquet, sans entraînement ni simulation :
1. `Simulations/` : `python build_rmse_table.py ../expected_output/Simulations/combined_grid_adversarial.csv ../expected_output/Simulations/combined_grid_iterative.csv rmse_table.tex` (Tableau 1) ;
2. `Simulations/` : `cp ../expected_output/Simulations/combined_hyp_summary.csv mc_results.csv` puis `python process_mc_hist.py` (Tableaux 2 et 3) ;
3. `Application/` : `python build_application_table.py ../expected_output/Application/inf_results.csv application_table.csv` (Tableau 4) ;
4. `Application/` : `python graph_ken.py` (Figure 1, quatre PNG) ;
5. `Application/` : `python iv_ols_slopes.py` et `python check_sieve_bounds.py` ;
6. racine : `python intext_numbers.py` (annonce « 27 of 27 in-text numbers reproduce the paper »).
Aucune modification du code. Environnement : image `python:3.10.18-slim` désignée par son empreinte, dépendances en versions exactes de `requirements.txt` du paquet (build.log). `MPLBACKEND=Agg`, `APP_USETEX=0` (pas de LaTeX dans l'image : le README prévoit ce repli, et dit que les PNG ne sont alors pas identiques à l'octet).

Ce que le rapport ne couvre pas : les routes 2, 2b et 3 (simulations Monte Carlo, ré-entraînement des réseaux : de 12 minutes à des milliers d'heures-cœur). Le rapport le dit ; la couverture porte sur la route 1 seule, et le verdict ne dit rien des Monte Carlo ni de l'entraînement.

Sorties de référence livrées (`expected_output/`) : `rmse_table.tex`, `rej_prob_table.tex`, `acceptance_prob_table.tex`, `application_table.csv`, les quatre PNG. Le README de `expected_output` dit que la route 1 les régénère « byte-for-byte ».

Comparaison :
- fichiers `.tex` : `cmp` après `diff --strip-trailing-cr` du README, les deux sont rapportés (format autre que CSV/JSON : octet par octet, 5 bis) ;
- `application_table.csv` : `bin/compare_csv.py --rtol 1e-6 --atol 1e-9` et `cmp` ;
- PNG : `cmp` et `sha256sum`, à titre d'information : les images ne se comparent pas (hors verdict) ; le rendu sans LaTeX peut les changer, le README le dit ;
- étapes 5 et 6 : les lignes finales imprimées par le paquet (« All fitted generators lie inside the sieve. », « 27 of 27 … ») sont ses propres contrôles internes ; elles sont citées telles quelles, avec le décompte d'écarts que le script imprime.

Tolérance annoncée par le paquet : aucune numérique pour la route 1 (le README annonce l'égalité exacte de la route 1). Le critère du contrat s'applique : rtol 1e-6 / atol 1e-9 pour les valeurs numériques, tout le reste identique. Les tableaux `.tex` étant des textes, ils sont identiques ou non.

Hors verdict, nommés : les PNG (images), `__pycache__`, les fichiers d'octets temporaires créés par l'exécution (`mc_results.csv`, `mc_results_processed.csv`, `final_rmse_table.tex`, sous-produits cités par le README), les durées éventuellement imprimées. Rien d'autre n'est écarté. Un seul écart au-delà du critère fait un *divergent*.

Couverture attendue : *régénération* pour les tableaux 1 à 4 à partir des intermédiaires livrés (les intermédiaires eux-mêmes — résultats Monte Carlo et réseaux entraînés — ne sont pas régénérés).
