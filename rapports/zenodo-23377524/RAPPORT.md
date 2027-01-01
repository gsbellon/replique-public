# Rapport zenodo-23377524 — état : publiable

Verdict : **reproduit** — portée : **paquet**

Couverture : *régénération*, **limitée** — trois des huit sorties de référence chiffrées ou textuelles livrées (`grid_table.csv`, `eqm_table.csv`, `dense_K10_lambda092.csv`) sont régénérées et comparées ; les autres (`full_tables_per_K.csv`, `text_numbers_section3_4.txt`, trois tableaux `.tex`) ne le sont pas, parce que l'exécution complète n'a pas été menée à terme (voir « Ce qui n'a pas été exécuté »). Le verdict ne porte que sur ce qui a été comparé.

Critère de *reproduit* : `CRITERE.md`, commité avant toute exécution (commit 794a7fb). Le paquet n'annonce aucune tolérance numérique (le README dit seulement que la reproduction exacte entre plateformes « may fail ») ; défaut du contrat : `bin/compare_csv.py --rtol 1e-6 --atol 1e-9`, tout le reste identique. Hors verdict, nommés d'avance : figures PDF/PNG, journaux `logs/`.

## Paquet

- Zenodo 23377524, « Replication package for: Learning from Viral Information », publié le 2026-10-14, type logiciel, accès ouvert, CC-BY-4.0, communauté `restud-replication` (`fiche_zenodo.json`, `FICHE.md`). La fiche dit l'article « to be published in the *Review of Economic Studies* », sans DOI : portée *article* non revendiquée, article non lu.
- Langage : R 4.6.0. README : quatorze étapes (`Rscript run_all.R`), « about 36 h » sur 13 processus (`readme.log`).
- Choix : paquet de la collection `restud-replication`, Python/R/Julia libre.

## Environnement

- sd-92569, podman sans root, `--network none`, sans capacité, racine en lecture seule, copie du paquet seule montée en écriture (`lance_run.sh`). Image `rocker/r-ver:4.6.0` par empreinte (`image_base.log`), archivée `~/images/zenodo-23377524.tar`, sha256 `16b85ac4c152129d51ab11c28126d80fb39b2aa126e8b48bb71a20ad9cd85899` (`build.log`).
- Machine : 8 cœurs, 62 Go (`machine.log`) ; elle a été partagée avec d'autres exécutions pendant toute la durée (charge 10 à 16 sur 8 cœurs, `journal/JOURNAL.md`).
- `run/` est une copie sans `results/` : aucune valeur livrée n'est relue. `pkg/results/` est la référence.

## Commandes

- Téléchargement, README : `telecharge_extrait.sh`, `telechargement.log`, `readme.log`. Construction : `lance_build.sh`, `build.log`.
- Exécution : `lance_run.sh` (appel en en-tête), journal `run_total.log`, commandes du README découpées par `--only`/`--from`/`--to`, sans modification du code : `--smoke-test` (code 0, 113 s) ; étape 1 (code 0, 11 s) ; étapes 4 à 8 avec `VIRAL_N_CORES=7` (code 0, 126 171 s ≈ 35 h) ; étapes 2 à 3 avec `VIRAL_N_CORES=13` (code 124, coupée à 400 001 s par le `timeout 400000` de `lance_run.sh`) ; étapes 9 à 14 (code 1 en 2 s : « stage 3 output incomplete: the last retest run did not reach 'Retest complete' », `run_total.log`).
- Comparaison : `bash bin/capture.sh rapports/zenodo-23377524/compare_partiel.log 'cd ~/work/z23377524 && sh compare_partiel.sh'` après `scp bin/compare_csv.py rapports/zenodo-23377524/compare_partiel.sh sd-92569:work/z23377524/` (`compare_partiel.sh`, fait le 2026-12-27, code 0). Sommes des figures : `sha_figures.log`.

## Résultats

1. **Trois CSV de l'étape 8** : `grid_table.csv`, `eqm_table.csv`, `dense_K10_lambda092.csv` — « RESULTAT: identique (atol=1e-09, rtol=1e-06) » pour chacun, code 0 (`compare_partiel.log`). Aucun écart à signaler.
2. **Étape 2** (balayage des stratégies pures) : terminée, « stage 2 done in 3793.6 min », 49 fichiers de sortie (`etapes_logs.log`). Ses sorties (`simulation_output/`) ne sont pas livrées : rien à leur comparer.
3. **Étape 3** (nouveau test de haute précision de trois cas limites) : interrompue par le `timeout` de `lance_run.sh` ; son journal (`simulation_output/pure_sweep_results/retest_log.txt`, `etapes_logs.log`) donne le premier des trois cas à 15 segments sur 20 après 2 679 min ; aucun fichier `retest_*.RData` n'a été écrit. Aucun point de reprise n'existe à l'intérieur d'un cas (le README du script dit qu'un fichier existant est sauté, un fichier n'étant écrit qu'à la fin d'un cas).
4. **Figures** (hors verdict) : six figures régénérées par les étapes 1 et 8 ; les six `sha256sum` diffèrent de ceux des figures livrées (`sha_figures.log`). Les PDF embarquent des métadonnées ; elles ne se comparent pas et ne sont pas examinées.

## Ce qui n'a pas été exécuté

- Étape 3 au-delà de 75 % de son premier cas, puis étapes 9 à 14 : cause, la limite `timeout 400000` que l'auteur de ce rapport a posée dans `lance_run.sh` pour l'étape 3, trop courte sur une machine chargée (le README annonce environ 20 h pour cette étape ; elle en a demandé plus de 110 h de horloge). Ce n'est pas un échec du paquet.
- En conséquence ne sont pas régénérés : `full_tables_per_K.csv`, `text_numbers_section3_4.txt`, `tables/table_eqm_all.tex`, `tables/table_diagnostics.tex`, `tables/table1_standalone.tex` et les figures des étapes 9 à 14. Une reprise complète de l'étape 3 demanderait, à la vitesse observée, plusieurs jours de plus pour les deux cas restants.
- Le rapport ne dit donc rien de ces sorties.

## Limites

- Portée *paquet* ; aucun nombre de l'article n'est lu.
- Plateforme : Linux x86-64 contre macOS Apple silicon pour les sorties livrées (`sessionInfo.txt`) ; le critère du contrat s'applique sans exception, il est tenu sur les trois CSV.
- Une seule exécution de chaque étape ; la stabilité d'une exécution à l'autre n'est pas mesurée.
- **Point pour le relecteur** : *reproduit* avec couverture limitée à trois fichiers sur huit est un verdict étroit ; si le relecteur juge qu'il l'est trop, le rapport peut rester en `brouillon` en attendant une exécution complète de l'étape 3.
