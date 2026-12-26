# Critère de *reproduit* — zenodo-21712473 (écrit le 2026-12-26, avant toute exécution du paquet)

Portée visée : **paquet** (article 6 ter). La fiche Zenodo ne lie aucun article par un DOI (aucun identifiant lié dans `fiche_zenodo.json`) ; aucune prétention de portée *article*.

Commandes documentées (README.md du paquet, « Instructions to Replicators ») : `python application/run_application.py`, `python application/run_application.py --full-sample`, `python simulation/run_sim.py`, depuis `3-replication-package/` (dans le conteneur, `python` remplace `make`/`python3`), avec les versions exactes de `requirements.txt`. Le README dit « Python 3 » sans plus ; les métadonnées livrées donnent `python_version` 3.13.11 : image Python 3.13 (choix du mainteneur, patch différent possible, nommé au rapport). Aucune modification du code ni des données. Le paquet annonce des graines fixes (`DGP_SEED = 500`, `SAMPLING_SEED = 42`, `FIXED_SEED = 399`) et aucune tolérance numérique.

Sorties de référence livrées, régénérées par ces commandes (fichiers écrits par `run_sim.py` et `run_application.py`) :
- CSV : `outputs/simulation/final_table_simulation.csv`, `outputs/application/final_table_application.csv`, `outputs/application/final_table_application_fullsample.csv`, `data/simulation/simulation_fixed_populations.csv`, `data/simulation/simulation_fixed_populations_codebook.csv`, `data/application/intermediate_analysis_ready/selected_schools_drawS100.csv` (`bin/compare_csv.py`).
- JSON : `outputs/simulation/simulation_run_metadata.json` (`bin/compare_json.py`).
- Texte : `outputs/simulation/final_table_simulation.tex`, `outputs/application/final_table_application.tex`, `outputs/application/final_table_application_fullsample.tex`, `outputs/application/application_design_metadata_drawS100.txt` (`bin/compare_txt.py`).
- Binaires, octet par octet (`cmp`, `sha256sum`) : `outputs/simulation/simulation_results.pkl`, `outputs/simulation/simulation_run_metadata.pkl`, `data/simulation/simulation_fixed_populations.dta`, `data/application/intermediate_analysis_ready/selected_schools_drawS100.dta`.
Couverture visée : **régénération**.

Critère (aucune tolérance annoncée par le paquet : défaut du contrat) : CSV, JSON et textes par les comparateurs communs avec `--rtol 1e-6 --atol 1e-9`, tout le reste (texte, structure, valeurs manquantes) identique ; binaires identiques à l'octet.

Verdict, fixé avant l'exécution :
- **reproduit** : les trois commandes se terminent par le code 0 et tous les fichiers ci-dessus sont identiques sous ce critère.
- **divergent** : les commandes vont jusqu'au bout mais au moins une valeur, un nom de colonne, une ligne, un texte ou une clé diffère au-delà du critère ; le rapport donne l'ordre de grandeur de chaque écart. Un seul écart suffit.
- **inexécutable** : une commande échoue avant d'avoir écrit ses sorties, avec l'erreur telle que le journal la donne ; une correction minimale et nommée éventuelle va en section « Hors paquet ».

Changent par nature, nommés au rapport, hors du verdict seulement s'ils sont de cette sorte : `python_version` dans les métadonnées (patch de l'interpréteur), durées et dates des journaux d'exécution (`logs/*.log`, non comparés), l'horodatage inscrit dans l'en-tête d'un `.dta` ou les octets de sérialisation d'un `.pkl` si la différence se réduit à cela (démontrée par une relecture des pickles et un décodage de l'en-tête, pas supposée). Rien d'autre n'est écarté d'avance.

Environnement : image `python:3.13-slim-bookworm` par empreinte (`Containerfile`), dépendances épinglées de `requirements.txt` du paquet, versions résolues relevées (`pip freeze`, `build.log`), image archivée sur l'exécuteur (`~/images/zenodo-21712473.tar`) ; construction avec réseau, exécutions `--network none`, racine en lecture seule, sur une copie du paquet (`pkg/` reste intact). Une exécution (run1) pour le verdict ; le temps de la simulation (30 à 90 min annoncés) la rend détachée.

Note du 2026-12-26 (après relecture, texte ci-dessus inchangé) : la clause « binaires identiques à l'octet » excède l'article 6 ter ; le verdict du rapport applique le critère du contrat (valeurs numériques à rtol 1e-6, atol 1e-9), voir `RELECTURE.md` et « Historique » du rapport.
