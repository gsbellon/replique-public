# Critère de *reproduit* — zenodo-21030557 (écrit le 2026-12-24, avant toute exécution du paquet)

Portée visée : **paquet** (article 6 ter). La fiche Zenodo ne lie aucun article par un DOI (aucun `related_identifiers` dans `fiche_zenodo.json`) ; la fiche la place dans la collection `ectj-replication-repository`. Aucune prétention de portée *article*.

Commandes documentées (README.txt du paquet, Python 3.12, versions de `requirements.txt`). Le README propose `python RUN_ALL.py` (simulations de Monte Carlo à 10 000 réplications par expérience, une quarantaine d'expériences, `n_jobs=200` dans le script 101 : durée très supérieure à ce que l'exécuteur de 8 cœurs peut porter dans une session) et, pour l'éviter, `RUN_SIMULATIONS = False` : « Figures and empirical results will be reproduced from the existing simulation outputs ». Les trois commandes de la section « RUNNING PARTS SEPARATELY » équivalent à `RUN_ALL.py` avec `RUN_SIMULATIONS = False` (elles sont exécutées comme `RUN_ALL.py` le fait : une à une, dans le dossier du script) :
1. `python simulations/figures/generate_figures.py` (figures PDF depuis `results/simulations/`) ;
2. `python simulations/tables/generate_tables.py` (`results/tables/table1.tex`, `table2.tex`, `tableS3.tex`) ;
3. `python replications/00_run_all_empirical.py` (exemple empirique : `results/estimation/**`).
Aucune modification du code ni des données.

Ce qui n'est pas régénéré : les sorties des simulations de Monte Carlo (`results/simulations/**/summary.csv|txt`) : elles sont l'entrée des figures et des tableaux. Elles sont lues, non recalculées ; le rapport le dit. Couverture visée : **régénération** (partielle) pour les fichiers ci-dessous ; une expérience de simulation isolée pourra être rejouée en variante, nommée telle, hors du verdict principal si elle est trop longue pour aller au bout.

Sorties de référence livrées, régénérées et comparées :
- `results/estimation/**/*.csv` (CSV, `estimation_results.csv`, `estimation_results_scaled.csv`, `estimation_residuals.csv`, `shock_comparison.csv`) : `bin/compare_csv.py --rtol 1e-6 --atol 1e-9` ;
- `results/tables/*.tex` (texte) : `bin/compare_txt.py --rtol 1e-6 --atol 1e-9` ;
- les entrées `data/` régénérées par le script `00_run_generate_data_macroprudential.py` si l'étape en réécrit (comparées de même).

Tolérance annoncée par le paquet : aucune (README.txt, `RUN_ALL.py`). C'est donc le défaut du contrat qui s'applique : chaque valeur numérique égale la valeur livrée à 1e-6 en relatif (1e-9 en absolu près de zéro), tout le reste (texte, structure, valeurs manquantes) identique ; un même nombre écrit autrement n'est pas un écart (`bin/compare_txt.py`, qui le dénombre).

Verdict, fixé avant l'exécution :
- **reproduit** : les trois commandes se terminent par le code 0 et tous les fichiers ci-dessus régénérés sont identiques aux livrés sous ce critère.
- **divergent** : les programmes vont jusqu'au bout mais au moins une valeur, colonne, ligne ou un texte d'un de ces fichiers diffère au-delà du critère ; le rapport donne l'ordre de grandeur de chaque écart. Un seul écart suffit. Les éventuels fichiers produits qui ne figurent pas dans le livré, ou livrés mais non produits, sont listés et nommés.
- **inexécutable** : une commande échoue avant d'avoir écrit ses sorties, avec l'erreur telle que le journal la donne ; une correction minimale et nommée éventuelle va en section « Hors paquet ».

Hors verdict, nommé : les figures `results/figures/*.pdf` (PDF, ne se comparent pas ; `cmp` à titre d'information) ; `README.pdf` : documentation. Ce qui change par nature (dates, durées, chemins imprimés dans les journaux de console) est nommé s'il apparaît dans un fichier comparé.

Environnement : image `python:3.12-slim-bookworm` par empreinte (`sha256:139b4d7d…`, même empreinte que `rapports/zenodo-25566875/Containerfile`), dépendances épinglées de `requirements.txt` du paquet (versions exactes, sauf `ipykernel`, non épinglé par le paquet : version résolue relevée par `pip freeze`), image archivée sur l'exécuteur (`~/images/zenodo-21030557.tar`) ; construction avec réseau, exécutions `--network none`, racine en lecture seule, sur une copie du paquet (`pkg/` reste intact). Deux exécutions successives (run1 = celle du verdict, run2 = variation d'exécution à exécution) ; si elles diffèrent, c'est rapporté.
