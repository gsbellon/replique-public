# Rapport zenodo-24586480 — état : publiable

Verdict : **reproduit** — portée : **paquet**

`python REPRODUCE.py`, la commande documentée par le README, exécuté dans un conteneur sans réseau (R 4.3.3, Python 3.12.16), code 0 deux fois, régénère les sorties de `outputs/` ; au critère annoncé par le paquet lui-même (relatif 1e-10, absolu 1e-7), les 12 tables CSV, les 3 CSV techniques, `Figure_1_data.csv`, les 2 JSON techniques et les 57 feuilles des deux classeurs (51 + 6) sont identiques aux fichiers livrés, pour les deux exécutions (`compare.log`).

Couverture : *régénération* : les sorties numériques livrées de `outputs/` sont régénérées par l'exécution complète du pipeline et comparées ; limites ci-dessous.

## Critère (écrit avant toute exécution : `CRITERE.md`, commits 01f2f49 et 5ae19a2)

Tolérance annoncée par le paquet : `docs/VERIFICATION_REPORT.md`, « Numerical comparison tolerance : Relative 1e-10 ; absolute 1e-7 » ; selon le 6 ter c'est elle qui s'applique : `--rtol 1e-10 --atol 1e-7`. Le défaut du contrat (`--rtol 1e-6 --atol 1e-9`) est passé aussi, à titre d'information. Tout le reste (structure, texte, valeurs manquantes) identique. Hors verdict, nommés d'avance : figures (PDF, PNG, TIFF), `outputs/R_sessionInfo.txt`, `validation/*`, classeurs octet par octet. Le critère n'a pas été modifié après exécution.

## Paquet

- Zenodo 24586480, « Replication package for: "Delayed-Retirement Incentives in Spain: Lump-Sum Commutation and Actuarial Neutrality" », publié le 2026-11-27, logiciel, CC BY 4.0 (`fiche_zenodo.json`) ; archive `pkg.zip`, MD5 `4c2cf1e6fcfe89b54940b770eec03cc9` (`telechargement.log`).
- La fiche et le README ne donnent pas de DOI de revue : le README dit l'article en cours d'évaluation (« independent of its journal review process »). Portée *paquet* seulement ; l'article n'est pas lu.
- Limites dites par le paquet (README, « Reproduction scope ») et reprises ici : les 125 cellules MCVL sont des entrées, non régénérées ; les microdonnées individuelles et le programme d'extraction ne sont pas livrés ; l'incidence de 7,96 % citée dans le manuscrit n'est pas recalculée. Les Tables 2 et 3 sont non numériques.

## Environnement

- sd-92569, podman sans root. Image `replab-24586480` (`Containerfile`, `lance_build.sh`, `build_v3.log` ; `build.log` et `build_v2.log` sont des constructions antérieures, la première avec les dernières versions des paquets R, la seconde arrêtée sur `tibble`). Base `docker.io/rocker/r-ver@sha256:20ede1f846d2423b483b1019a499cc0f8c1d15192f47812c92d0900af4029039` (`image_base.log`), R 4.3.3 ; paquets R ramenés aux versions de `environment/R_packages_tested.csv` par `pin_versions.R` : « aucun écart » (`build_v3.log`) ; Python 3.12.16 copié de `python@sha256:139b4d7d…`, numpy 2.3.5, pandas 2.2.3, openpyxl 3.1.5 (`requirements.txt` du paquet). Image archivée `~/images/zenodo-24586480.tar`, sha256 `b8fdffb332f0351b1e456c8565c5501624043145307a47e4ca01394c80d2783a`, identifiant d'image `a16721b5d2c8ccf35b34c2c4af740cd6ca08505dd8595e05dead678fcb1b4a9d` (`build_v3.log`).
- Exécution : `lance_run.sh` (`bash bin/lance_detache.sh work/z24586480 lance_run.sh run_total.log`) : `--network none --cap-drop all --security-opt no-new-privileges --read-only --tmpfs /tmp`, copie propre du paquet pour chaque exécution (`pkg/` intact). run1 : code 0, 1 566 s ; run2 : code 0, 1 544 s (`run_total.log`) ; le paquet annonce 12,13 minutes sur sa machine. Le journal du paquet termine par « PASS: independent technical validation and manuscript checks completed » (`compare.log`, fin).

## Résultats

Comparaison : `scp bin/compare_csv.py bin/compare_json.py rapports/zenodo-24586480/compare.sh rapports/zenodo-24586480/xlsx_vers_csv.py sd-92569:work/z24586480/` puis `bash bin/capture.sh rapports/zenodo-24586480/compare.log 'cd ~/work/z24586480 && sh compare.sh'` (282 s). Les classeurs sont convertis en une feuille par CSV par `xlsx_vers_csv.py`, puis comparés par `bin/compare_csv.py`.

Au critère du verdict (`--rtol 1e-10 --atol 1e-7`), run1 comme run2 contre le livré :
- `outputs/tables/` : 12 fichiers, 12 identiques ;
- `outputs/technical/*.csv` : 3 fichiers, 3 identiques ; `outputs/figures/Figure_1_data.csv` : identique ;
- `outputs/technical/*.json` (`independent_reconciliation.json`, `reference_reconciliation.json`) : identiques ;
- `Supplementary_Workbook.xlsx` : 51 feuilles, 51 identiques ; `Technical_Validation_Workbook.xlsx` : 6 feuilles, 6 identiques (les feuilles de provenance et de résumé, écartées d'avance du verdict, sortent donc elles aussi identiques) ;
- les mêmes comparaisons au défaut du contrat (`1e-6`, `1e-9`) : mêmes décomptes, aucun écart ;
- run1 contre run2 à tolérance nulle : tables 12/12, feuilles 51/51 et 6/6, CSV et JSON techniques, `Figure_1_data.csv` : identiques ;
- fichiers de `outputs/` : aucun fichier livré n'est absent de run1 ; run1 en écrit quatre de plus (`all_tables.rds`, `table8.rds`, deux CSV de `ine/`), qui n'ont pas de livré (README : « generated automatically »).

Hors verdict, nommés :
- Figures (sha256 des 16 premiers caractères, livré puis run1, `compare.log`) : les six fichiers (PNG, TIFF, PDF de la Figure 1 et de la Figure S1) diffèrent à l'octet ; les images ne se comparent pas (6 ter). Les données de `Figure_1_data.csv` sont identiques.
- `outputs/R_sessionInfo.txt` : `diff` dans `compare.log` : système (Ubuntu 24.04.3 livré, 22.04.5 ici), BLAS/LAPACK, locales, fuseau horaire ; par nature.
- Classeurs `.xlsx` : sha256 différents (livré, run1, run2 tous différents) ; le paquet dit que l'égalité binaire n'est pas attendue.
- Information : contre `reference/` (cibles de la soumission), 50 des 51 feuilles du classeur principal sont identiques ; la feuille `04_Mortality_Source_Register` diffère par deux colonnes de plus et les six feuilles du classeur technique diffèrent par la structure (feuilles de provenance, sensibilités à l'âge terminal à nombre de lignes différent). Le README dit que `reference/` est la cible figée de la soumission et que le classeur technique décrit la nouvelle exécution ; ces écarts ne sont pas dans le verdict, qui compare aux sorties de `outputs/` (« results of the recorded execution »).

## Ce que ce rapport ne dit pas

- Les 125 cellules MCVL sont des entrées ; aucun résultat n'est établi sur leur construction, ni sur l'incidence de 7,96 %.
- Le contenu de l'article (jamais lu, non paru) n'est pas examiné : aucun nombre du manuscrit n'est vérifié ici, en dehors de ce que le paquet vérifie lui-même (85 groupes de contrôles, `validation_summary.csv` dans `compare.log`).
- Les versions des paquets R sont celles du paquet (`R_packages_tested.csv`) ; la plateforme diffère (voir `R_sessionInfo.txt`), sans effet constaté sur les valeurs numériques.
- Les figures ne sont pas comparées visuellement.

## Historique

Rapport créé le 2026-12-24 ; aucun verdict antérieur.
