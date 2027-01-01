# Critère de *reproduit* — zenodo-23377524 (écrit le 2026-12-25, avant toute exécution du paquet)

Portée visée : **paquet** (article 6 ter). Le README cite le manuscrit du 1er octobre 2026 (« Learning from Viral Information ») ; la fiche ne donne aucun DOI de revue (voir `fiche_zenodo.json`) : l'article n'est pas lu, aucune prétention de portée *article*.

Commande documentée (README, « Instructions to replicators ») : `Rscript run_all.R` à la racine du paquet (quatorze étapes, environ 36 h sur 13 processus). Le README demande `VIRAL_N_CORES=13` pour les étapes 2-3 (mêmes tirages que les auteurs) ; les étapes 4-7 ne dépendent pas du nombre de processus. L'exécuteur a 8 cœurs : 7 processus pour les étapes 1 et 4-9, 13 processus (surcharge de cœurs) pour les étapes 2-3. Aucune modification du code. Environnement : image `rocker/r-ver:4.6.0` (R 4.6.0 comme le README), quatre paquets aux versions exactes du README ; les autres dépendances viennent de l'instantané CRAN de l'image, et le rapport donne les versions résolues. Plateforme : Linux x86-64 au lieu de macOS Apple silicon : le README dit que la reproduction exacte « may fail » entre plateformes et que seuls les derniers chiffres bougent ; **cela n'est pas une tolérance** : le critère du contrat s'applique sans exception.

Sorties de référence livrées (`results/` du paquet, copie de référence selon le README) : `grid_table.csv`, `eqm_table.csv`, `dense_K10_lambda092.csv`, `full_tables_per_K.csv` (CSV) ; `text_numbers_section3_4.txt`, `tables/table_eqm_all.tex`, `tables/table_diagnostics.tex`, `tables/table1_standalone.tex` (texte) ; figures PDF et un PNG. Les sorties des étapes 2-7 (`simulation_output/`) ne sont pas livrées.

Exécution unique dans une copie propre : `results/` est retiré de la copie avant exécution, donc aucune valeur livrée n'est relue. Une exécution de contrôle `--smoke-test` (README) est faite à part, sans comparaison.

Comparaison (comparateurs communs, 5 bis) : les quatre CSV par `bin/compare_csv.py --rtol 1e-6 --atol 1e-9` ; les `.txt` et `.tex` par `bin/compare_txt.py --rtol 1e-6 --atol 1e-9`. Figures PDF/PNG : `sha256sum`, à titre d'information, hors verdict (ne se comparent pas). Deux comparaisons : après les étapes 4-8 (`grid_table.csv`, `eqm_table.csv`, `dense_K10_lambda092.csv`, avant que les étapes 2-3 ne finissent), puis après l'étape 14 (tout le reste). Les trois CSV de l'étape 8 ne dépendent pas des étapes 2-3 ; `full_tables_per_K.csv`, le texte et les tableaux en dépendent.

Tolérance annoncée par le paquet : aucune numérique (voir ci-dessus).

Hors verdict, nommés d'avance : `table1_standalone.pdf` et les autres PDF/PNG (figures ; l'aperçu PDF du tableau demande `pdflatex`, absent de l'image, le README dit qu'il est alors sauté) ; les dates et durées éventuelles des fichiers texte (elles sortent comme différences, le rapport les explique) ; les journaux `logs/`. Rien d'autre n'est écarté. Un seul écart au-delà du critère fait un *divergent*.

Couverture attendue : *régénération* (les tables CSV, tableaux `.tex` et nombres du texte livrés sont régénérés par simulation puis comparés).
