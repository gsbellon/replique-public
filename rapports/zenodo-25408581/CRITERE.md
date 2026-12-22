# Critère de *reproduit* — zenodo-25408581 (écrit le 2026-12-22, avant toute exécution du paquet)

Portée visée : **paquet** (article 6 ter). La fiche Zenodo ne lie aucun article par un DOI de revue (aucun `related_identifiers` ; recherches consignées dans `rapports/zenodo-recherche-20261222/`) ; aucune prétention de portée *article*.

Commandes documentées (README.md du paquet, depuis le dossier `AEL_Replication/`, Python 3.13 et versions de `requirements.txt`) :
1. `sha256sum -c SHA256SUMS_Inputs.txt` (le README écrit `shasum -a 256 -c`, équivalent sous Linux) : les cinq entrées archivées sont celles de l'analyse d'origine.
2. `python -B rebuild_release_panel.py <sortie>` : reconstruit le panel depuis les cinq entrées (le README écrit `release_panel.csv` comme sortie ; la sortie est ici un autre nom, pour ne pas écraser le panel livré, qui sert à l'étape 3). Le programme vérifie lui-même l'empreinte du panel.
3. `python -B run_analysis.py --panel release_panel.csv --output-dir Results` (panel livré).
4. `sha256sum -c SHA256SUMS_Results.txt` (le contrôle propre au paquet, rapporté tel quel).
Aucune modification du code ni des données.

Sorties de référence livrées, régénérées : `Results/estimates.csv`, `Results/headline_decomposition.csv` (CSV), `Results/table_rows.tex` (texte), `release_panel.csv` (CSV, régénéré à l'étape 2). Couverture visée : **régénération**.

Tolérance annoncée par le paquet : le README propose une somme de contrôle exacte et dit qu'un écart de formatage (1.20 contre 1.200) échouerait la somme sans changer l'estimation : aucune tolérance numérique chiffrée. C'est donc le défaut du contrat qui s'applique : CSV par `bin/compare_csv.py --rtol 1e-6 --atol 1e-9` ; `table_rows.tex` identique à l'octet (`cmp`) ; tout le reste (texte, structure, valeurs manquantes) identique.

Verdict, fixé avant l'exécution :
- **reproduit** : les étapes 2 et 3 se terminent par le code 0 et les quatre fichiers ci-dessus régénérés sont identiques aux livrés sous ce critère.
- **divergent** : les programmes vont jusqu'au bout mais au moins une valeur, colonne, ligne ou un texte d'un de ces fichiers diffère au-delà du critère ; le rapport donne l'ordre de grandeur de chaque écart. Un seul écart suffit.
- **inexécutable** : un programme échoue avant d'avoir écrit ses sorties, avec l'erreur telle que le journal la donne ; une correction minimale et nommée éventuelle va en section « Hors paquet ».

Hors verdict, nommé : `Results/cpi_yield_sensitivity.pdf` (figure, PDF ; ne se compare pas). Le contrôle de somme du paquet et un `cmp` du PDF sont relevés à titre d'information. `README.pdf`, `README.tex` : documentation, non régénérée.

Environnement : image `python:3.13-slim-bookworm` par empreinte (même empreinte que `rapports/zenodo-25501463/Containerfile`), dépendances épinglées de `requirements.txt` du paquet, versions résolues relevées (`pip freeze`), image archivée sur l'exécuteur (`~/images/zenodo-25408581.tar`) ; construction avec réseau, exécutions `--network none`, racine en lecture seule, sur une copie du paquet (`pkg/` reste intact). Deux exécutions successives (run1 = celle du verdict, run2 = variation d'exécution à exécution) ; si elles diffèrent, c'est rapporté.
