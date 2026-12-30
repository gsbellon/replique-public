# Rapport zenodo-24634933 — état : publiable

Verdict : **divergent** — portée : **paquet**

Les cinq commandes du README (section « Reproduce »), exécutées dans l'ordre, sans changement, dans un conteneur sans réseau (Python 3.12.16, NumPy 2.5.5, SciPy 1.18.1, scikit-learn 1.9.1, Matplotlib 3.11.2, les versions du `requirements.txt` du paquet), réécrivent 40 fichiers livrés. 31 sont identiques (26 CSV/JSON aux tolérances du critère, 5 TIFF à l'octet) ; 4 fichiers CSV/JSON dépassent le critère (`T4_relabeling_budgets.csv`, `extra_diagnostics.json`, `primary_transfer_results.json`, `requalification_budget_curves.json`) ; 5 PNG diffèrent à l'octet (hors verdict). Les quatre fichiers qui dépassent le critère portent tous sur le volet des avis publics du Federal Register ; la synthèse, l'exemple travaillé, le suivi et la charge de travail sont identiques.

Couverture : *régénération* : les sorties livrées de `results/`, `records/`, `data/processed/` et `paper_outputs/` sont toutes régénérées par l'exécution complète des cinq commandes et comparées (aucun fichier livré n'est resté non écrit : `ecarts.log`).

## Critère (écrit avant toute exécution : `CRITERE.md`, commit 09b930b)

Critère par défaut du 6 ter : `bin/compare_csv.py` et `bin/compare_json.py` avec `--rtol 1e-6 --atol 1e-9`, tout le reste identique. Le paquet n'annonce aucune tolérance pour la comparaison de ses sorties ; il annonce, pour `python -m src.benchmark_builder`, des fichiers « byte-identical to the stored files » (vérifié : `data/processed/*.json` identiques). Le critère n'a pas été modifié après l'exécution. Les figures (`.png`, `.tif`) ne se comparent pas (6 ter) : comparées par `cmp` et listées, hors verdict.

## Paquet

- Zenodo 24634933, v1.3, MIT, créateur unique ; archive `ASMBI_Zenodo_Replication_Package_v1_3.zip`, MD5 `43a6512c5f60c573a5b49f64bc1797ec` vérifié (`telechargement.log`). Fiche : `fiche_zenodo.json`.
- La fiche ne lie aucun article paru par un DOI de revue (elle dit que le manuscrit est destiné à une soumission et que l'enregistrement n'est pas un article évalué) : portée *paquet* seulement ; l'article n'est pas lu.
- Le README signale lui-même que le volet des avis publics est « less stable » entre plates-formes (un avis frontière classé autrement, lignes de budgets de réétiquetage différentes à la deuxième ou troisième décimale sous macOS/Python 3.9 ; fichiers dans `platform_check/macos_python39/`) et que les figures peuvent différer à l'octet. Il dit en revanche que, sous Linux, les résultats d'expérience étaient identiques sous scikit-learn 1.6.1, 1.8.0 et 1.9.1.

## Environnement

- sd-92569, podman sans root. Image `replab-24634933` (`Containerfile`, `lance_build.sh`, `build.log`) : base `python:3.12-slim-bookworm` par l'empreinte `sha256:1475c4f5b6bcb7d35e57661d6f5d7429ec4041275633c15f2b49350ac898276d` (`image_base.log`) ; versions résolues relevées dans `build.log` (dont joblib 1.6.0, threadpoolctl 3.8.0, pillow 13.0.0). Image archivée `~/images/zenodo-24634933.tar`, sha256 `10258f7a59756848b570085a3f1cc55d61e9ef1ffe25b9b193c93f0e2a6cd8ca`, identifiant d'image `7e46d9d16e54fd90ef970e188c6c42b5570ae3c816f7d8c75327f462f083d647` (`build.log`).
- Exécution : `--network none --cap-drop all --security-opt no-new-privileges --read-only --tmpfs /tmp`, copie propre du paquet, 8 cœurs (`run_total.log`) ; lancement `bash bin/lance_detache.sh work/z24634933 lance_run.sh run_total.log` ; script dans le conteneur : `run_in.sh`. Codes : `benchmark_builder` 0 (11 s), `pytest` 0 (6 passed), `run_all_experiments.py` 0 (399 s), `extra_diagnostics.py` 0 (61 s), `make_paper_outputs.py` 0 (4 s) ; conteneur 0, 481 s. `scripts/fetch_federal_register.py` (réseau) non exécuté, le README dit qu'il n'est pas nécessaire.
- Le paquet donne « Python 3.12 » sans version de correction ; le conteneur a 3.12.16.

## Résultats

Comparaison : `compare.sh` (lancé en fin de `lance_run.sh`) ; sortie : `compare.log` (la liste de `compare.log` est tronquée à 25 lignes par fichier : le détail complet de `requalification_budget_curves.json` est dans `detail.log`, produit par `bin/capture.sh rapports/zenodo-24634933/detail.log 'cd ~/work/z24634933 && python3 -I compare_json.py --rtol 1e-6 --atol 1e-9 --max-detail 200 pkg/AI_Evaluation_Transfer_Replication/results/requalification_budget_curves.json run/results/requalification_budget_curves.json'`). Décomptes : `ecarts.log` (`ecarts.sh`) : 40 fichiers écrits, 26 CSV/JSON identiques, 5 TIFF identiques, 9 qui diffèrent (5 PNG, 4 CSV/JSON).

- **Identiques (31)** : `data_manifest.json`, `data/processed/*.json` (3), `records/*.json` (2), `results/exploratory_post_lock.json`, `monitoring_and_workflow_results.json`, `transfer_decision_matrix.json`, `worked_example_results.json`, `paper_outputs/number_register.csv`, 15 des 16 tables de `paper_outputs/tables/`, 5 `.tif`.
- **Différents au-delà du critère (4 fichiers)** :
  1. `results/primary_transfer_results.json` : 26 différences (`compare.log`), toutes dans `risk_coverage_curves` des flux `FR_Source_Procure`, `FR_Target_Extension_Correction`, `FR_Target_Transport_Safety`. Exemples : `FR_Target_Extension_Correction[1].selective_risk` 0,076923 → 0,09434 (+22,6 % relatif) ; `[14].cluster_ci_95[1]` 0,527129 → 0,45072 (−14,5 %) ; `[16].coverage` 0,018519 → 0,0 et `selective_risk` nombre → `null` ; `n_accepted` ±1 dans six courbes (+1 ou −1 sur 4 à 53). Écarts relatifs de la liste de `compare.log` : de 2,6 % (`FR_Source_Procure[11].n_accepted` 38 → 39) à 22,6 %, et un cas nombre → `null`.
  2. `results/requalification_budget_curves.json` : 127 différences (`detail.log`), tous dans deux scénarios : `S6_Multilingual_Transport` (`Full_Target_Requalification`, tous les budgets : `n_accepted` 175 → 177, `coverage` 0,583333 → 0,59, bornes de confiance de 1 % à 2 % environ) et `FR_Real_Combined_Targets` (stratégies `Limited_Recalibration`, `SGSR_Slice_Aware`, `Full_Target_Requalification` : `n_accepted` 31 → 32, 41 → 40 ; `coverage` 0,347458 → 0,338983 ; `selective_risk` 0,04878 → 0,05 ; `zero_acceptance_rate` 0,3 → 0,25 et 0,1 → 0,05 (−17 % et −50 %) ; `sd_selective_risk` 0,02052 → 0,02626 (+28 %)). Aucun écart n'est inférieur au critère : toute ligne listée dépasse 1e-6 relatif.
  3. `results/extra_diagnostics.json` : 6 différences, des décomptes de tirages (par ex. `B_20.uniform_draws_deferring_everything` 5 → 4 ; `B_20.slice_aware_flagged_stratum_deferred_entirely` 13 → 11 ; `B_40.slice_aware_flagged_stratum_deferred_entirely` 7 → 4 ; `B_80.uniform_draws_settled_by_test` 2 → 3).
  4. `paper_outputs/tables/T4_relabeling_budgets.csv` : 28 cellules (lignes 24 à 29) : p. ex. `0.000 at coverage 0.583` → `0.590 (1,044 labels; exact test)`, `Uniform: mean coverage` 0.469 → 0.478, `Slice-aware: draws accepting nothing` 30.0 % → 25.0 %. Cette table est la Table 3 de l'article selon le README (« Table S9 : all columns and rows ») ; seules les lignes 24 à 29 diffèrent.
- **Empreintes du paquet** (`sha256sum -c SHA256SUMS.txt` après exécution, `run_total.log`) : 9 FAILED (les 5 PNG, `T4_relabeling_budgets.csv`, `extra_diagnostics.json`, `primary_transfer_results.json`, `requalification_budget_curves.json`) ; avant exécution : OK. Rapporté, sans faire le verdict.
- **Hors verdict, nommés** : les 5 `.png` diffèrent à l'octet (`cmp`, `compare.log`) ; les 5 `.tif` sont identiques à l'octet. Les images ne se comparent pas (6 ter). Aucune durée ni date n'a été trouvée dans les sorties comparées : rien d'autre n'est écarté.

Lecture : le critère écrit d'avance fait un *divergent* au premier écart au-delà de 1e-6. Ici les écarts sont des changements d'un ou deux cas acceptés sur un échantillon public de 540 avis (classifieur entraîné sur 32 avis selon le README), et leur ordre de grandeur va d'environ 1 % (bornes de confiance) à 50 % (`zero_acceptance_rate` 0,1 → 0,05), sur des taux fondés sur de petits décomptes. Le README annonce une instabilité de ce volet entre plates-formes, mais ne l'annonce pas sur Linux/Python 3.12 avec les versions de `requirements.txt` ; il dit que « the paper reports the Linux run ».

## Ce que ce rapport ne dit pas

- La cause des écarts n'est pas établie. **Non testé** : autre version de Python 3.12 (correctif), autre version de scikit-learn ou de joblib/threadpoolctl, seconde exécution sur la même machine pour mesurer la variation d'une exécution à l'autre, nombre de cœurs. Les dépendances indirectes (joblib, threadpoolctl, pillow, etc.) ne sont pas épinglées par le paquet ; elles sont celles résolues par `pip` le 2026-12-15 (`build.log`).
- Le rapport n'établit pas si les conclusions de l'article tiennent : l'article n'est pas lu, et la nature (tirage, version de bibliothèque, plate-forme) de ces écarts n'est pas établie.
- Les fichiers `platform_check/macos_python39/*.json` n'ont pas été comparés aux sorties régénérées.
- `scripts/fetch_federal_register.py` (réseau) n'est pas exécuté.

## Historique

Rapport créé le 2026-12-15 ; aucun verdict antérieur.
