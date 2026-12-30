# Critère écrit avant toute exécution — zenodo-19066186

Écrit le 2026-12-26, avant la construction de l'image et avant toute exécution du code du paquet. Paquet : « Replication Package for : "Identification and Bayesian Inference for Synthetic Control Methods with Spillover Effects" » (Sakaguchi, Tagawa ; collection `ectj-replication-repository` ; R + C++ via Rcpp ; `fiche_zenodo.json`, `readme.log`).

## Ce qui est exécuté

Commande documentée (README, section 3) : `Rscript code/99_run_all.R full all`. Les durées annoncées (`readme.log`) : California 30-90 min, Sudan 60-180 min, simulation et Geweke « plusieurs heures chacune ». L'exécuteur est occupé par un autre paquet (7 cœurs) : cette session lance la cible documentée **`Rscript code/99_run_all.R full main`** (California et Sudan, mode `full`), commande de la même famille documentée (« target : all, main, simulation, geweke », README 3 et `99_run_all.R`). Les cibles `simulation` et `geweke` ne sont pas exécutées dans cette passe : si elles ne le sont pas ensuite, la couverture du rapport est *régénération* limitée à `main`, et le dit.

## Sorties de référence (livrées dans le paquet) et comparateur

- Tables : `data/paper_tables/*.tex` livrés ↔ `output/tables/*.tex` régénérés, pour chaque nom présent des deux côtés (`ca_diag_table`, `ca_sens_table`, `ca_ppa_summary_table`, `sudan_diag_table`, `sudan_sens_table`, `sudan_ppa_summary_table`) : `python3 -I bin/compare_txt.py --rtol 1e-6 --atol 1e-9`.
- Ni les figures (PNG, PDF) ni les journaux livrés `output/logs/*.log` ne sont comparés (images ; journaux datés et chronométrés) : nommés hors verdict. Les `.csv` livrés dans `tables/mc_result/` relèvent de la cible `simulation`, hors cette passe.

## Critère de *reproduit* (6 ter)

Défaut du contrat : `--rtol 1e-6 --atol 1e-9`, texte et structure identiques. Le README annonce des « petites différences numériques » possibles entre systèmes dans la Table S.2 (ESS) et la Table S.6 (quantiles de sensibilité a priori), « limitées aux chiffres de bas ordre », **sans chiffrer de tolérance** : le défaut du contrat s'applique, et ces deux tables n'ont aucune exception. Un seul écart au-delà du critère fait un *divergent*.

Changent par nature, hors verdict : dates et heures, durées, chemins, version de R et plateforme dans les en-têtes de journaux.

## Verdicts d'avance

- **reproduit** : les six tables régénérées égales aux livrées au critère ; couverture *régénération* limitée à `main`.
- **divergent** : au moins une valeur au-delà du critère ; ordre de grandeur de chaque écart donné.
- **inexécutable** : une commande documentée échoue avant d'avoir écrit ses sorties ; correction minimale et nommée éventuelle en « Hors paquet ».

## Environnement

Image de base `rocker/r-ver:4.2.3` par empreinte (R 4.2.3 comme `DEPENDENCY_LOCK.csv`) ; paquets R aux versions exactes de `DEPENDENCY_LOCK.csv` (installés depuis l'archive CRAN, dépendances d'un instantané P3M daté ; versions résolues relevées) ; image archivée `~/images/zenodo-19066186.tar`. Construction avec réseau, exécution `--network none`, racine en lecture seule, copie du paquet montée en écriture.
