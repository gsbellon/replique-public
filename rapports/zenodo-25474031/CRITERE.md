# Critère de *reproduit* — zenodo-25474031 (écrit le 2026-12-22, avant toute exécution du paquet)

Portée visée : **paquet** (article 6 ter). La fiche Zenodo ne lie aucun article par un DOI de revue (aucun identifiant lié ; quatre requêtes consignées dans `rapports/zenodo-recherche-20261222/`) ; aucune prétention de portée *article*.

Commande documentée (README.md du paquet, « How to run », point 2) : `python code/run_all.py`, depuis `replication_package/`, avec Python 3.12.16 et les versions de `requirements.txt` (README : « No internet connection is needed, because the raw BPS files are included » ; « No random numbers are drawn, so the results are deterministic »). Aucune modification du code ni des données. `00_download.py` (optionnel, clé BPS, réseau) n'est pas exécuté.

Sorties de référence livrées, régénérées par `run_all.py` (`grep_ecritures.log`) : `data/processed/panel.csv`, `data/processed/regions.csv`, `results/descriptives.csv`, `results/sigma.csv`, `results/club_atlas.csv`, `results/club_hdi_2014_2024_all514.csv`, `results/robustness.csv` (CSV) ; `results/results.json` (JSON). Couverture visée : **régénération**.

Tolérance annoncée par le paquet : aucune numérique (le README dit « deterministic »). C'est donc le défaut du contrat qui s'applique : CSV par `bin/compare_csv.py --rtol 1e-6 --atol 1e-9` ; JSON par `bin/compare_json.py` avec les mêmes `--rtol 1e-6 --atol 1e-9` ; tout le reste (texte, structure, valeurs manquantes) identique.

Verdict, fixé avant l'exécution :
- **reproduit** : `run_all.py` se termine par le code 0 et les huit fichiers ci-dessus régénérés sont identiques aux fichiers livrés sous ce critère.
- **divergent** : `run_all.py` va jusqu'au bout mais au moins une valeur, un nom de colonne, une ligne, un texte ou une clé d'un de ces huit fichiers diffère au-delà du critère ; le rapport donne l'ordre de grandeur de chaque écart. Un seul écart suffit.
- **inexécutable** : `run_all.py` échoue avant d'avoir écrit ses sorties, avec l'erreur telle que le journal la donne ; une correction minimale et nommée éventuelle va en section « Hors paquet ».

Hors verdict, nommés : les figures `results/figures/*.png` et `*.tif` (images ; leurs `sha256sum` sont relevés à titre d'information, les images ne se comparent pas) ; `Club_Atlas.xlsx` et `analysis_plan.md` (non régénérés par `run_all.py` : le code n'écrit aucun xlsx) ; `data/raw/bps/*.json` (entrée du calcul, non régénérée). Si le contenu d'un des huit fichiers contient une date ou un chemin, il sort comme différence et le rapport l'explique ; rien n'est écarté d'avance.

Environnement : image `python:3.12-slim-bookworm` par empreinte (`image_base.log`), dépendances épinglées de `requirements.txt` du paquet, versions résolues relevées (`pip freeze`, `build.log`), image archivée sur l'exécuteur (`~/images/zenodo-25474031.tar`) ; construction avec réseau, exécutions `--network none`, racine en lecture seule, sur une copie du paquet (`pkg/` reste intact). Deux exécutions successives (run1 = celle du verdict, run2 = variation d'exécution à exécution) ; si elles diffèrent, c'est rapporté.
