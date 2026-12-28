# Critère de comparaison — zenodo-25165100 (écrit le 2026-12-13 avant toute exécution)

Paquet : « Replication package: Programming practice around national-team matches (Codeforces, 2010-2025) » (Zenodo 25165100, v1.4.3), Python. Le README le relie à un manuscrit de 2026, non à un article paru : aucun DOI de revue (voir `fiche_zenodo.json`). Portée visée : *paquet*.

**Sorties de référence livrées** : les fichiers du dossier `results/` du paquet (CSV, JSON, TXT, deux PNG). Le README dit que « tous les nombres peuvent être vérifiés sans ré-exécution ». Le paquet n'annonce aucune tolérance ; il écrit seulement « Compare draws by seed because run order varies » (README, point 9) pour les tirages bootstrap.

**Étapes régénérées (décidées avant exécution, `lance_run.sh`)**, toutes sans bootstrap ni tirage placebo, sur une copie propre du dossier du paquet, dans le conteneur verrouillé, sans réseau :
1. `main_analysis_v1.py main 0 results/main_estimates_v1.csv` ; `event_study_v1.py` ;
2. `ext_analysis_v1.py` en modes `main`, `event`, `wild`, `split` sur l'échantillon élargi (sorties `results/expansion/ext_v1/`), les fichiers de sortie livrés de ces quatre modes étant d'abord retirés de la copie (sinon `run_ext_v1.sh` les saute) ;
3. les scripts de nombres sans argument qui relisent des résultats livrés : `fresh_r1_numbers`, `fresh_r2_checks`, `fresh_r2_numbers`, `fresh_r3_numbers`, `fresh_r4_numbers`, `fresh_r5_text_numbers`, `fresh_r6_numbers`, `fresh_close_numbers`, `fresh_ext_numbers`, `fresh1209_support_v1`, `fresh1209_numbers`, `fresh1209_r2_ties`, `fresh1209_r4_holm`, `ext1210_numbers`, `eb71_numbers` (ces scripts relisent des intermédiaires livrés, non régénérés : la couverture de cette étape est dite telle au rapport) ;
4. `eb71_verify.py tables.md` (contrôle interne du paquet, hors régénération) ;
5. `python -X utf8 code/fig_event_study_EB_v7_1.py results` (README, point 6) : les PNG régénérés ne se comparent pas (6 ter) : ils sont listés et comparés par `cmp`, hors du verdict.

**Non régénérés, décidé d'avance** : tous les modes bootstrap, placebo, `levels`, `split_placebo` (milliers de tirages, dont certains conçus pour Windows avec `psutil` et un nombre de processus propre) ; `expansion_pull_v1.py` (interroge l'API Codeforces, exclu par le README lui-même) ; `build_cricket_results_v1.py` (export ESPN non redistribué) ; les scripts qui exigent des arguments non documentés pour cette étape. Un script de l'étape 3 qui échoue (code non nul) est signalé au rapport avec son code : ce n'est pas un écart de valeur et il ne compte pas dans le verdict, mais le fichier qu'il devait produire ne compte alors pas comme régénéré.

**Comparaison.** Tout fichier écrit par l'exécution (`find -newer` un repère posé avant) est comparé à son homologue livré : `.csv` par `bin/compare_csv.py --rtol 1e-6 --atol 1e-9`, `.json` par `bin/compare_json.py --rtol 1e-6 --atol 1e-9`, tout autre format par `cmp`. Un fichier écrit sans homologue livré est listé. Les fichiers qui changent par nature (date, durée, chemin, journal d'exécution `*.log`, `run_log.txt`) sont nommés au rapport, hors du verdict, mais leurs différences sortent quand même dans le log.

**Critère de *reproduit*** (6 ter, valeurs par défaut) : chaque valeur numérique régénérée égale la valeur livrée à 1e-6 en valeur relative (1e-9 en valeur absolue près de zéro) ; tout le reste (texte, structure, valeurs manquantes) identique. Un seul écart au-delà fait un *divergent* ; l'ordre de grandeur de chaque écart est donné au rapport. Les fichiers non comparables (PNG) sont hors verdict.

**Couverture visée** : *régénération* partielle (étapes 1 et 2 régénèrent depuis les données d'entrée ; l'étape 3 régénère des nombres depuis des intermédiaires livrés ; bootstrap et placebo non régénérés).

**Environnement** : Python 3.14.2 (README), image de base `python:3.14.2-slim-bookworm` par l'empreinte `sha256:34bb71a7de6dbecc839d8d6f8aaff8c4bf67ce01634764eaf929cb64d3ae315e` (`image_base.log`), NumPy 2.5.2, SciPy 1.18.0, pandas 3.0.5, Matplotlib 3.11.1, psutil 7.2.2 (versions du README ; le paquet ne livre aucun fichier de dépendances), versions résolues dans `build.log`.
