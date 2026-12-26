# Critère de *reproduit* — zenodo-25577605 (écrit le 2026-12-23, avant toute exécution du paquet)

Portée visée : **paquet** (article 6 ter). La fiche Zenodo ne lie aucun article publié par un DOI de revue (l'article est dit « submitted to *Mechanics of Materials* » ; aucun `related_identifiers` ; recherches consignées dans `rapports/zenodo-recherche-20261223/`). Aucune prétention de portée *article*.

Commande documentée (README.md du paquet, Python 3.13, NumPy 2.5, SciPy 1.18, Matplotlib 3.11 « tested with ») : `python code/reproduce.py output`. Aucune modification du code ni des données.

Sorties de référence livrées, régénérées : `data/*.csv` (15 CSV, dont `table1_shi2020.csv` que le script recalcule en dernière colonne) et `data/checks.json`, `data/sweep_curves.json` (JSON), comparés à `output/data/`. Couverture visée : **régénération**.

Tolérance annoncée par le paquet : aucune. Défaut du contrat : CSV et JSON par `bin/compare_csv.py` et `bin/compare_json.py` avec `--rtol 1e-6 --atol 1e-9` ; tout le reste (texte, structure, valeurs manquantes) identique.

Hors verdict, nommé : `figures/Figure_*.png` (images, ne se comparent pas ; `cmp` relevé à titre d'information seulement). Les durées éventuelles écrites par le script, s'il y en a, sortent comme différences et seraient expliquées au rapport.

Verdict, fixé avant l'exécution :
- **reproduit** : `reproduce.py` se termine par le code 0 et tous les CSV/JSON régénérés sont identiques aux livrés sous ce critère.
- **divergent** : le programme va jusqu'au bout mais au moins une valeur, colonne, ligne ou clé diffère au-delà du critère ; le rapport donne l'ordre de grandeur de chaque écart. Un seul écart suffit.
- **inexécutable** : le programme échoue avant d'avoir écrit ses sorties, avec l'erreur telle que le journal la donne ; une correction minimale et nommée éventuelle va en section « Hors paquet ».

Environnement : image `python:3.13-slim-bookworm` par empreinte (celle de `rapports/zenodo-25408581/Containerfile`), `numpy`, `scipy`, `matplotlib` aux versions du README épinglées exactement dans `requirements_pin.txt` (le `requirements.txt` du paquet ne donne que des minima), versions résolues relevées (`pip freeze`), image archivée sur l'exécuteur ; construction avec réseau, exécutions `--network none`, racine en lecture seule, sur une copie du paquet. Deux exécutions successives (run1 = celle du verdict, run2 = variation d'exécution à exécution).
