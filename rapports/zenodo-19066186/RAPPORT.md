# Rapport zenodo-19066186 — état : publiable

Verdict : **inexécutable** — portée : **paquet**
Couverture : *régénération*, sur la copie corrigée de la section « Hors paquet » et pour la cible `main` seulement ; le paquet tel que livré a échoué avant d'avoir écrit ses tables. *Inexécutable* est un fait sur le paquet, pas sur la science ; les nombres de l'article ne sont pas lus ni comparés (portée *paquet*, art. 6 ter).

## Paquet

- Zenodo 19066186, « Replication Package for: "Identification and Bayesian Inference for Synthetic Control Methods with Spillover Effects" » (Sakaguchi, Tagawa ; The University of Tokyo ; collection `ectj-replication-repository`), un fichier `03-replication-package.zip` (22 Mo) : R, C++ via Rcpp, données incluses (`fiche_zenodo.json`, obtenue par `curl -sS -m 60 https://zenodo.org/api/records/19066186` sur l'exécuteur ; `readme.log`).
- **Commande documentée** (README, section 3) : `Rscript code/99_run_all.R full all` ; durées annoncées : California 30-90 min, Sudan 60-180 min, simulation et Geweke « plusieurs heures chacune ». La cible exécutée ici est la cible documentée **`main`** (`Rscript code/99_run_all.R full main`, California et Sudan, mode `full`) ; `simulation` et `geweke` n'ont pas été exécutées (`CRITERE.md`, écrit avant toute exécution).

## Critère (écrit avant toute exécution : `CRITERE.md`)

Critère du contrat (6 ter) : `--rtol 1e-6 --atol 1e-9`, texte et structure identiques ; le README annonce de « petites différences numériques » possibles pour la Table S.2 (ESS) et la Table S.6 sans chiffrer de tolérance : le défaut s'applique, sans exception. Référence : les six tables `data/paper_tables/{ca,sudan}_{diag,sens,ppa_summary}_table.tex` livrées. Hors verdict, nommés d'avance : figures, journaux `output/logs/*.log`, dates, durées, chemins, version de R. Les tables de `simulation` et `geweke` ne sont pas régénérées.

## Environnement

- sd-92569, podman sans root. Image de base `docker.io/rocker/r-ver@sha256:22202dfb31f3a1b515936bac559a9f56b67585adce2c14d063f97478940d374a` (R 4.2.3 ; `image_base.log`) ; dix-huit paquets R aux versions exactes de `DEPENDENCY_LOCK.csv` (`Containerfile`, `build.log`, `build2.log`) ; image archivée `~/images/zenodo-19066186.tar`, sha256 `4beb99400ff3501a4141401105d765fafc9c591d79ad2fb1250ec911224ab86e` (`sha256sum ~/images/zenodo-19066186*.tar`).
- Images corrigées (Hors paquet) : `-corr`, `~/images/zenodo-19066186-corr.tar`, sha256 `503e339b10be063bb4f71784de115c3455561d4fad1ef3bada3cfd49ae521866` (`Containerfile.corr`, `build_corr_total.log`) ; `-corr2`, `~/images/zenodo-19066186-corr2.tar`, sha256 `095c73d693d7963b31b3f52a092792881af697109a711b55f7df026ab3feb6e9` (`Containerfile.corr2`, `run3_total.log`). Versions résolues des paquets ajoutés : limSolve 1.5.7.2, nloptr 2.2.1, quadprog 1.5-8, e1071 1.7-16, bayesplot 1.12.0, sf 1.0.21, units 0.8.7 (`build_corr_total.log`, `run3_total.log`).
- Conteneur : `--network none --cap-drop all --security-opt no-new-privileges --read-only --tmpfs /tmp:size=4g`, copie du paquet montée en écriture (`lance_run.sh`, `lance_run4.sh`).

## Résultats

- **Paquet tel que livré** (`lance_run.sh`, `run_total.log` : `run1 : code 1 durée 1927 s`) : `Rscript code/99_run_all.R full main` s'arrête à `code/01_california_main.R` : `ERROR: there is no package called 'limSolve'` (`run1_livre.log`). Le script cherchait `limSolve::` à `R/50_plots_paper.R:937`. `limSolve`, `nloptr`, `quadprog`, `e1071` et `bayesplot` sont appelés par le code (`paquets_utilises.log`, produit par `grep -rnoE` sur `code` et `R`) et ne figurent ni dans `DEPENDENCY_LOCK.csv` ni dans le README ni dans `code/00_setup.R`. Le code s'arrête avant d'avoir produit les tables de Sudan et la plupart de celles de California ; la comparaison ci-dessous ne s'appuie que sur l'exécution corrigée.
- **Deuxième défaillance**, après installation des cinq paquets (`run2_total.log`, `run2.log` : code 1, 10 767 s) : `library(sf)` (`R/61_processed_california.R:12`, paquet `sf` non déclaré) charge `units`, qui échoue : `libudunits2.so.0: cannot open shared object file`.
- **Exécution corrigée** (run3, code 124 : plafond de 8 h atteint, exécuteur saturé, `run3_total.log` ; puis run4, `run4_total.log` : **code 0, 81 632 s**, plafond de 24 h) : `run4.log` : « Completed: code/01_california_main.R », « Completed: code/02_sudan_main.R », « Full run completed ». Le temps est très supérieur aux 30-90 et 60-180 min annoncés, sur un exécuteur saturé (charge de l'ordre de 13 à 21 sur 8 cœurs pendant l'exécution).

## Hors paquet

Deux corrections minimales, sur l'image d'exécution ; le verdict reste celui du paquet tel que livré.
1. Installer limSolve, nloptr, quadprog, e1071 et bayesplot (`Containerfile.corr` : `install.packages(c("limSolve","nloptr","quadprog","e1071","bayesplot"), repos = "https://packagemanager.posit.co/cran/__linux__/jammy/2025-06-01", dependencies = TRUE)`).
2. Installer `sf` et ses bibliothèques système : `apt-get install -y --no-install-recommends libudunits2-0 libproj22 libgdal30 libgeos-c1v5` (`Containerfile.corr2`). `sf` 1.0.21 et `units` 0.8.7 se chargent après cette correction (`run3_total.log`, essai de chargement) ; avant elle, seule leur bibliothèque système manquait (`run2.log`).

Ce que cela produit : `main` va à son terme (run4, code 0). Comparaison aux six tables livrées :

- **Mise en page** (`compare.sh`, `compare.log`, `bin/compare_txt.py --rtol 1e-6 --atol 1e-9`, appel dans l'en-tête de `compare.sh`) : les six fichiers différent par la forme ; p. ex. `\begin{table}[H]` livré contre `[!h]` régénéré, `\label` placé avant `\centering` et sous la forme `tab:ca_diag` livrée contre `\caption{\label{tab:tab:ca_diag}…}` régénérée, `\footnotesize` et `\setlength{\tabcolsep}{2pt}` livrés absents, `\addlinespace` placés autrement, nombre de lignes 28 → 22 (`ca_diag_table`), 27 → 22 (`ca_sens_table`, `sudan_sens_table`), 26 → 21 (`ca_ppa_summary_table`, `sudan_ppa_summary_table`), 33 → 28 (`sudan_diag_table`). `cmp` : six fichiers différents à l'octet. Le comparateur par lignes est dominé par ces décalages ; les valeurs sont donc mesurées à part. Le verdict *inexécutable* ne dépend pas de cette mesure : il tient à la commande documentée qui échoue (`run1_livre.log`, `run2.log`). Les 52 valeurs ci-dessous décrivent seulement ce que produit la copie corrigée ; elles sont mesurées par `ecarts_nombres.py`, script propre au dossier (pas un comparateur commun de `bin/`), et ne portent aucune conclusion sur les tables livrées.
- **Valeurs** (`ecarts_nombres.py`, appelé par `ecarts.sh`, `ecarts.log` ; lignes appariées par leur clé, 269 valeurs numériques) : **52 valeurs au-delà du critère**, relatif maximal **1,85·10⁻²**.
  - `ca_diag_table` : 6 sur 63, toutes dans la colonne ESS, relatif de 3,95·10⁻⁶ à 1,08·10⁻⁴.
  - `sudan_diag_table` : 36 sur 98, six lignes `alpha[…]` (moyenne, écart-type, quantiles et ESS) et deux ESS de `beta`, relatif de 3,35·10⁻⁶ (ESS de `beta[beta5]`) à 1,85·10⁻² (ESS de `alpha[Cameroon]` : 18 294,93 livré, 17 962,16 régénéré).
  - `ca_sens_table` : 10 sur 36, toutes dans la ligne `a0=2, b0=0,5, ρ∈[-0,7 ; 0,7]` (`rho`, `sigma2`, `beta[1]`), relatif de 1,77·10⁻⁶ à 2,54·10⁻⁴.
  - `ca_ppa_summary_table`, `sudan_ppa_summary_table`, `sudan_sens_table` : 0 écart (18, 18 et 36 valeurs).

Si l'on appliquait le critère à la copie corrigée comme à un paquet, son verdict serait *divergent* (mise en page et 52 valeurs) ; ce n'est pas le verdict du rapport, qui porte sur le paquet livré.

## Hors verdict

Figures (12 PDF/PNG régénérés, `sha256sum` dans `compare.log`), journaux (`output/logs`), `Rplots.pdf` ; tables de `simulation` et `geweke` (cibles non exécutées).

## Limites

- Le verdict porte sur le paquet tel que livré : la commande documentée échoue avant d'écrire les tables. L'exécution corrigée ne le change pas.
- Couverture limitée à la cible `main` et à six tables ; les nombres de l'article n'ont pas été lus.
- Les écarts de valeur ont plusieurs sources possibles (version des paquets, échantillonnage, ordre des opérations sur un exécuteur de 8 cœurs) que ce rapport ne sépare pas ; il mesure, il ne tranche pas.
- Les différences de mise en page ne sont pas expliquées par une commande : la mise en page des tables livrées diffère de celle que le code régénère, et le rapport ne l'explique pas.
