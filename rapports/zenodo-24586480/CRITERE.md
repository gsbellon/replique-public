# Critère de verdict — zenodo-24586480 (écrit le 2026-12-24, avant toute exécution du paquet)

Portée visée : **paquet**. La fiche dit que l'article (SERIEs, manuscrit SERI-D-26-00076R2) est « conditionnellement accepté », non paru ; aucun DOI de revue ; l'article n'est pas lu pour ses nombres.

Commande documentée (README.md, « Quick start ») : `Rscript install_dependencies.R`, `python -m pip install -r requirements.txt`, puis `python REPRODUCE.py` depuis la racine du paquet (trois étapes : `python/prepare_ine.py`, `Rscript RUN_ALL.R`, `python/RUN_VALIDATION.py`). Le paquet arrête l'exécution si l'une de ses propres vérifications échoue ; ce code de sortie est cité au rapport mais n'est pas le verdict (celui-ci vient de la comparaison ci-dessous). Le README ne dit pas que `REPRODUCE.py` écrit dans `outputs/` : il le fait ; la copie propre du paquet sert à cela, `pkg/` reste intact.

Sorties de référence livrées : le contenu de `outputs/` tel qu'il est dans l'archive (« results of the recorded execution », README) et, à titre d'information, `reference/` (cibles de la soumission).

Tolérance annoncée par le paquet : `docs/VERIFICATION_REPORT.md`, ligne « Numerical comparison tolerance » : **relative 1e-10, absolue 1e-7** (README : « Numerical equivalence is checked with both absolute and relative tolerances; equality of binary Excel files is not expected »). Selon le 6 ter, c'est cette tolérance qui s'applique : `--rtol 1e-10 --atol 1e-7` pour chaque comparaison numérique du verdict. Par information, chaque comparaison est aussi faite au défaut du contrat (`--rtol 1e-6 --atol 1e-9`) ; elle n'entre pas dans le verdict.

Comparaisons du verdict (`reproduit` seulement si toutes sont identiques à ce critère) :
- Chaque CSV de `outputs/tables/` et `outputs/figures/Figure_1_data.csv` et `outputs/technical/*.csv` régénérés contre le livré : `bin/compare_csv.py`.
- Chaque `outputs/technical/*.json` : `bin/compare_json.py`.
- `outputs/Supplementary_Workbook.xlsx` (51 feuilles) et `outputs/Technical_Validation_Workbook.xlsx` : aucun comparateur commun ne lit l'xlsx ; `xlsx_vers_csv.py` (versionné dans ce dossier) écrit une feuille par CSV, sans rien omettre ni arrondir, et chaque feuille est comparée par `bin/compare_csv.py` au même critère. Feuilles écartées du verdict, nommées d'avance parce qu'elles décrivent par nature la nouvelle exécution (README et rapport de vérification : « provenance and validation-summary sheets describe this new execution; their text is intentionally not a copy ») : les feuilles de provenance et de résumé de validation du classeur technique. Elles sont comparées et leurs différences listées, hors verdict. Tout autre écart de feuille compte.
- Tout le reste (texte, structure, valeurs manquantes) identique. Un seul écart au-delà du critère fait un *divergent*.

Hors verdict, nommés : les figures (PDF, PNG, TIFF), comparées par `sha256sum` à titre d'information ; `outputs/R_sessionInfo.txt` (version de R, système, fuseau, dates : par nature) ; `validation/*` (journaux d'exécution, durées, chemins, plateforme) ; les classeurs xlsx comparés octet par octet (le paquet dit qu'ils diffèrent par nature : métadonnées, formats, chemins).

Limites dites d'avance (du paquet) : les 125 cellules MCVL sont des entrées, non régénérées ; les microdonnées individuelles et le programme d'extraction ne sont pas livrés ; l'incidence de 7,96 % citée dans le manuscrit n'est pas recalculée. Ces limites sont inscrites au rapport.

Couverture attendue : *régénération*.

Environnement : `rocker/r-ver:4.3.3` par empreinte (R 4.3.3, comme `outputs/R_sessionInfo.txt` du paquet), paquets R de `install_dependencies.R` installés par ce script du paquet, versions résolues relevées et comparées à `environment/R_packages_tested.csv` ; Python 3.12 (python 3.12.16 de l'image `python@sha256:139b4d7d…` déjà utilisée par d'autres rapports, copiée dans l'image, le README demandant Python 3.11 ou plus) et numpy 2.3.5, pandas 2.2.3, openpyxl 3.1.5 (`requirements.txt` du paquet, versions exactes). Exécutions sans réseau, deux fois (run1 fait le verdict, run2 contrôle la stabilité à tolérance nulle).
