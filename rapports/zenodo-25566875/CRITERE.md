# Critère de *reproduit* — zenodo-25566875 (écrit le 2026-12-24, avant toute exécution du paquet)

Contexte : version 1.1 du paquet du rapport 25474031 (même auteur), que son auteur invite à réexécuter ; décision du propriétaire du 2026-12-24 (journal/TACHES.md). Le rapport 25474031 n'est pas modifié. Aucune indulgence ni sévérité particulière.

Portée visée : **paquet** (article 6 ter). La fiche Zenodo ne lie qu'un préprint Zenodo (10.5281/zenodo.25474020), qui ne compte pas comme article paru ; aucune prétention de portée *article*.

Commande documentée (README.md du paquet, « How to run », point 2) : `python code/run_all.py`, depuis `replication_package/`, avec Python 3.12.16 et les versions de `requirements.txt` (README : « No internet connection is needed, because the raw BPS files are included »). Aucune modification du code ni des données. `00_download.py` (optionnel, clé BPS, réseau) n'est pas exécuté. `run_all.py` supprime d'abord `results/*.*` et `data/processed/*.csv`, régénère, puis lance `verify.py` (comparaison à `reference/`, qui doit afficher `VERIFIED`).

Sorties de référence livrées, régénérées par `run_all.py` (`grep_reseau.log`) : `data/processed/panel.csv`, `data/processed/regions.csv`, `results/descriptives.csv`, `results/sigma.csv`, `results/club_atlas.csv`, `results/club_hdi_2014_2024_all514.csv`, `results/robustness.csv` (CSV) ; `results/results.json` (JSON). Couverture visée : **régénération**.

Tolérance annoncée par le paquet : 1e-6 relatif, 1e-9 absolu près de zéro (README, « Reproducibility » ; description Zenodo). Elle coïncide avec le défaut du contrat : CSV par `bin/compare_csv.py --rtol 1e-6 --atol 1e-9` ; JSON par `bin/compare_json.py --rtol 1e-6 --atol 1e-9` ; tout le reste (texte, structure, valeurs manquantes) identique. Le contrôle propre du paquet (`verify.py`) est relevé mais ne tient pas lieu de comparaison : le verdict repose sur la comparaison des fichiers régénérés aux fichiers livrés de `results/` et `data/processed/` par les comparateurs communs.

Verdict, fixé avant l'exécution :
- **reproduit** : `run_all.py` se termine par le code 0 et les huit fichiers ci-dessus régénérés sont identiques aux fichiers livrés sous ce critère.
- **divergent** : `run_all.py` va jusqu'au bout mais au moins une valeur, un nom de colonne, une ligne, un texte ou une clé d'un de ces huit fichiers diffère au-delà du critère ; le rapport donne l'ordre de grandeur de chaque écart. Un seul écart suffit. Un même nombre écrit autrement n'est pas un écart (contrat 6 ter).
- **inexécutable** : `run_all.py` échoue avant d'avoir écrit ses sorties, avec l'erreur telle que le journal la donne ; une correction minimale et nommée éventuelle va en section « Hors paquet ».

Hors verdict, nommés : les figures `results/figures/*` (images ; `sha256sum` relevés à titre d'information) ; `Club_Atlas.xlsx`, `analysis_plan.md`, `CHANGELOG.md` (non régénérés par `run_all.py`) ; `data/raw/bps/*.json` (entrée du calcul). Si le contenu d'un des huit fichiers contient une date ou un chemin, il sort comme différence et le rapport l'explique ; rien n'est écarté d'avance.

Environnement : image `python:3.12-slim-bookworm` par empreinte (`sha256:139b4d7d…`, relevée dans `image_base.log`), dépendances épinglées de `requirements.txt` du paquet, versions résolues relevées (`pip freeze`, `build.log`), image archivée sur l'exécuteur (`~/images/zenodo-25566875.tar`) ; construction avec réseau, exécutions `--network none`, racine en lecture seule, sur une copie du paquet (`pkg/` reste intact). Deux exécutions successives (run1 = celle du verdict, run2 = variation d'exécution à exécution) ; si elles diffèrent, c'est rapporté.
