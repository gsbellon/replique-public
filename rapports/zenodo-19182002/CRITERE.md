# Critère de *reproduit* — zenodo-19182002 (écrit le 2026-12-05, avant toute exécution du paquet)

Portée visée : **paquet** (article 6 ter). La fiche Zenodo (collection `ectj-replication-repository`) et le README citent l'article (*The Econometrics Journal*) sans DOI de revue ; l'article n'est pas lu : aucune prétention de portée *article*.

Commandes documentées (README.pdf, « Instructions for Replicators ») : `bash ./Main.sh` (Linux) puis `bash ./Main_figs_tables.sh` dans `replication_package_main_paper/`, puis `bash ./Supplement_figs_tables.sh` dans `replication_package_supplement/`, puis `Rscript Numerical-illustration.R`. Aucune modification du code n'est prévue. Environnement : image `julia:1.12.5` (Julia 1.12.5 comme le README), dépendances du `Manifest.toml` livré (versions exactes), image `r-base:4.5.2` (R 4.5.2 comme le README) ; toutes deux désignées par empreinte.

Deux exécutions, chacune dans une copie propre du paquet (`pkg/` reste intact : c'est le livré) :
- **B, courte** : `Main_figs_tables.sh`, `Supplement_figs_tables.sh` et le script R sur les CSV de `Output/` livrés (aucun recalcul de `Main.sh`). Régénère `Output/Table1.csv`, `TableS1.csv`, `TableS2.csv`, `NumIllustration.log` et les PDF à partir des sorties livrées.
- **A, complète** : `Main.sh` (seize programmes indépendants, lancés en parallèle sur l'exécuteur, un processus Julia à un fil chacun, comme les `Main-a`…`Main-f` du paquet), puis `Main_figs_tables.sh`, `Supplement_figs_tables.sh` et le script R sur les CSV régénérés. C'est l'exécution qui donne le verdict pour les CSV de `Main.sh` ; B donne celui des tableaux dérivés.

Sorties de référence livrées : dans `Output/` — les huit `Total-w_*.csv`, les huit CSV de simulation (`<loi>-REP=1000000.csv` et `…-Power.csv`), `Table1.csv`, `NumIllustration.log` ; dans `Output-Fig/` cinq PDF. Le paquet livre aussi `Output-Win/` (résultats Windows de `Main.sh`) : il sert à mesurer l'écart entre deux plates-formes du livré lui-même, à titre d'information, et jamais de référence. `TableS1.csv`, `TableS2.csv` et `Figure1S.pdf` ne sont pas livrés : leurs régénérations sont listées, sans verdict.

Comparaison (comparateur commun, 5 bis) : chaque CSV régénéré contre le CSV livré de même nom par `python3 -I bin/compare_csv.py --rtol 1e-6 --atol 1e-9`. Les CSV `Total-w_*.csv` n'ont pas d'en-tête : la première ligne est comparée comme les autres. `NumIllustration.log` se compare octet par octet (`cmp`) puis `diff` ; ce qui change par nature (bloc `R.version` : plate-forme, version, date) sort comme différence et c'est le rapport qui l'explique ; les lignes numériques restantes sont comparées telles quelles. Les PDF ne se comparent pas (`sha256sum` à titre d'information).

Tolérance annoncée par le paquet : aucune. Les trois ordres de grandeur du livré lui-même (Windows contre Linux) ne sont pas utilisés comme tolérance : le critère du contrat s'applique sans exception. En particulier, des écarts de l'ordre de l'incertitude Monte Carlo ou de la tolérance d'optimisation `_tol = 1e-6` du paquet, s'ils dépassent le critère, font un *divergent*.

Hors verdict, nommés : les PDF ; le bloc `R.version` de `NumIllustration.log`. Rien d'autre n'est écarté. Un seul écart au-delà du critère fait un *divergent*.

Couverture attendue : *régénération* (les CSV et le journal livrés sont régénérés et comparés). Si un programme dépasse son délai ou échoue, le fichier correspondant est non régénéré : le rapport le dit et la couverture est dite partielle.
