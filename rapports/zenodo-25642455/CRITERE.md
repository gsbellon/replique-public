# Critère de *reproduit* — zenodo-25642455 (écrit le 2026-12-28, avant toute exécution du paquet)

Portée visée : **paquet** (article 6 ter). La fiche Zenodo ne lie aucun article publié par un DOI de revue (l'article est dit « submitted to *SPE Journal* » ; aucun `related_identifiers`). Aucune prétention de portée *article*.

Ce dépôt est la version « v2 » (fiche : « removes an intermediate file (sweep_curves.json) included by mistake; pins library versions; README notes which checks are round-off checks ») d'un paquet déjà réexécuté dans un rapport publié (rapport 25577605, auteurs identiques) ; l'exécution fait suite à la publication de cette version par l'auteur, sur décision de la tâche n° 1 de la revue n° 9. Le rapport 25577605 n'est pas modifié.

Commande documentée (README.md, section « Running ») : `python code/reproduce.py output`. Aucune modification du code ni des données.

Sorties de référence livrées, régénérées : `data/*.csv` (15 CSV, dont `table1_shi2020.csv`) et `data/checks.json` (JSON), comparés à `output/data/`. Couverture visée : **régénération**.

## Tolérance annoncée par le paquet (README, « What to expect on re-running »)

- CSV : « reproduce the shipped values to within 10⁻⁶ relative » : identique au défaut du contrat (`--rtol 1e-6`), `--atol 1e-9` du défaut conservé.
- `data/checks.json` : trois entrées sont des contrôles d'arrondi dont la valeur doit être nulle et dont « the paper uses only their bounds » : `h_cell_mean_FE` (borne 5 × 10⁻⁵), `reciprocity_maxdiff` (borne 10⁻¹²), `ligament_net_traction_change` (borne 10⁻⁵). Pour ces trois seules entrées, le critère est : valeur absolue régénérée sous la borne annoncée. Leur écart à la valeur livrée ne compte pas dans le verdict, mais est mesuré et rapporté. Toutes les autres entrées de `checks.json` : défaut du contrat (`bin/compare_json.py --rtol 1e-6 --atol 1e-9`), sans exception.
- Figures : « not expected to be byte-identical » ; ce sont des images : hors verdict, `cmp` relevé à titre d'information.

Hors verdict, nommé : `figures/Figure_*.png`. Les durées éventuelles écrites par le script sortiraient comme différences et seraient expliquées au rapport.

Verdict, fixé avant l'exécution :
- **reproduit** : `reproduce.py` se termine par le code 0, tous les CSV et toutes les entrées de `checks.json` hors les trois ci-dessus sont identiques aux livrés sous ce critère, et les trois contrôles d'arrondi sont sous leur borne.
- **divergent** : le programme va jusqu'au bout mais au moins une valeur, colonne, ligne ou clé diffère au-delà du critère (ou une des trois entrées dépasse sa borne) ; ordre de grandeur de chaque écart donné. Un seul écart suffit.
- **inexécutable** : le programme échoue avant d'avoir écrit ses sorties ; une correction minimale et nommée éventuelle va en section « Hors paquet ».

## Environnement

Image `python:3.13-slim-bookworm` par empreinte (celle de `rapports/zenodo-25577605/Containerfile`, déjà publiée) ; `numpy==2.5.3`, `scipy==1.18.1`, `matplotlib==3.11.2`, exactement les versions du `requirements.txt` livré (copié en `requirements_pin.txt`) ; versions résolues relevées (`pip freeze`) ; image archivée sur l'exécuteur ; construction avec réseau, exécutions `--network none`, racine en lecture seule, sur une copie du paquet. Deux exécutions successives (run1 = celle du verdict, run2 = variation d'exécution à exécution). Durée annoncée : 2 à 5 minutes.
