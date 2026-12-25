# Rapport zenodo-21030557 — état : publiable

Verdict : **reproduit** — portée : **paquet**

Couverture : *régénération* — les 61 CSV de `results/estimation/` et les 3 tableaux `.tex` de `results/tables/` que le paquet livre sont régénérés par les commandes documentées du README et comparés aux fichiers livrés. **Limite, dite d'emblée** : les 67 sorties de simulations de Monte Carlo (`results/simulations/**/summary.csv` et `summary.txt`, `liste_21030557.log`) ne sont pas régénérées par ces commandes : elles sont l'entrée des figures et des tableaux, lues telles que livrées (voir « Ce qui n'est pas régénéré »). Les 38 figures PDF sont hors verdict.

## Critère (écrit avant toute exécution : `CRITERE.md`, commit 512b49f)

Le paquet n'annonce aucune tolérance (README.txt, `RUN_ALL.py`) : défaut du 6 ter. CSV par `bin/compare_csv.py --rtol 1e-6 --atol 1e-9` ; tableaux `.tex` par `bin/compare_txt.py --rtol 1e-6 --atol 1e-9` (et `cmp`) ; le reste identique. Hors verdict, nommés avant l'exécution : figures `results/figures/*.pdf` ; `README.pdf`. Le critère n'a pas été modifié après l'exécution.

## Paquet

- Zenodo 21030557, « Replication package for "Double Machine Learning for Time Series" », publié le 2026-06-29, logiciel, accès ouvert, CC-BY-4.0, collection `ectj-replication-repository`, un fichier `3-replication-package.zip` (9 799 894 octets), MD5 `998ec4f7e5362229536e8cbd88adb466` identique à celui de la fiche (`telechargement.log` ligne 4 ; `fiche_zenodo.json`). La fiche ne lie aucun article par un DOI : portée *paquet* seulement.
- README (`telechargement.log`) : Python 3.12, `python RUN_ALL.py` (simulations de Monte Carlo, figures, tableaux, exemple empirique) ; pour sauter les simulations, `RUN_SIMULATIONS = False` : « Figures and empirical results will be reproduced from the existing simulation outputs » ; ou, section « RUNNING PARTS SEPARATELY », les trois commandes ci-dessous, qui sont celles exécutées.
- Les scripts n'appellent aucun réseau ; seules des mesures de durée (`time.time`) et des dates d'affichage sont présentes (`grep_reseau.log`). L'étape `00_run_generate_data_macroprudential.py` appelle le binaire `x13ashtml` livré (`utils/x13bin/linux-x86_64`).
- Les simulations (`RUN_SIMULATIONS = True`, comportement par défaut de `RUN_ALL.py`) comptent une cinquantaine d'expériences à 10 000 réplications chacune (`n_jobs=200` dans `101_properties_rcf_goldi_svar.py`, `102_…`) ; le paquet lui-même écrit, dans `results/simulations/102_properties_rcf_goldi_svar_mispecified/summary.txt`, « Total time: 459.41s » pour l'expérience 102 sur sa machine. Ces exécutions ne tiennent pas dans une nuit sur l'exécuteur de 8 cœurs : choix d'`RUN_SIMULATIONS = False`, annoncé au critère avant l'exécution.

## Environnement

- sd-92569, podman sans root, `--network none`, sans capacité, racine en lecture seule, copie du paquet montée en écriture. Image `docker.io/library/python@sha256:139b4d7d7a59d354cc889099e972f4b3e1652b71ee03209024e74c76660d8ac7` (Python 3.12.16, `build.log` ligne 179), dépendances de `requirements.txt` du paquet en versions exactes (numpy 1.26.4, pandas 2.3.0, matplotlib 3.9.4, scikit-learn 1.6.1, statsmodels 0.14.4, scipy 1.15.3, joblib 1.5.2, openpyxl 3.1.5) ; `ipykernel` n'est pas épinglé par le paquet : version résolue 7.4.0 ; `pip freeze` complet : `build.log`. Image archivée `~/images/zenodo-21030557.tar`, sha256 `e28d815f9ff2a46e0ff3614e49df7aa78d63d24fbeca7715ce9ee7d98720383c`, identifiant d'image `3cfc07f2d7c7…` (`build.log`).

## Commandes

- Téléchargement et lecture du README : `scp rapports/zenodo-21030557/telecharge_extrait.sh sd-92569:work/` puis `bin/capture.sh rapports/zenodo-21030557/telechargement.log 'sh work/telecharge_extrait.sh'` (code 0).
- Recherche du paquet : `rapports/zenodo-recherche-20261224/` (requêtes `req1_ej1.json`, `req2_ectj1.json`, `req3_python.json`, listes d'archives `liste_*.log` ; `bash bin/liste_zenodo.sh <req>.json`).
- Construction : `lance_build.sh` (appel dans son en-tête), code 0, 47 s (`build.log`).
- Exécution : `lance_run.sh` (appel dans son en-tête), lancé détaché à 20:14:49Z, fini 20:22:21Z ; trois commandes documentées, chacune depuis le dossier de son script comme le fait `RUN_ALL.py` : `python generate_figures.py` (`simulations/figures/`), `python generate_tables.py` (`simulations/tables/`), `python 00_run_all_empirical.py` (`replications/`) ; code 0 pour chacune, deux fois (`run1`, `run2`) ; 35 s, 1 s, 190 s environ (`run_total.log` donne les cumuls : run1 226 s). `run1` est celle du verdict.
- Comparaison : `scp bin/compare_csv.py bin/compare_txt.py rapports/zenodo-21030557/compare.sh sd-92569:work/z21030557/` puis `bin/capture.sh rapports/zenodo-21030557/compare.log 'cd ~/work/z21030557 && sh compare.sh'` (code 0).
- Contrôle que les fichiers comparés ont bien été réécrits par l'exécution et non copiés du paquet : `rapports/zenodo-21030557/regeneres.log`, produit par la commande de son en-tête (`find … -newermt '2026-12-24 20:14:49 UTC'`) : sur `run1`, 61 CSV sur 61, 3 `.tex` sur 3 et 38 PDF sur 38 sont plus récents que le début de l'exécution.

## Résultats

- **CSV de `results/estimation/`** (`estimation_results.csv`, `estimation_results_scaled.csv`, `estimation_residuals.csv`, `shock_comparison.csv`) : 61 comparés par `bin/compare_csv.py --rtol 1e-6 --atol 1e-9`, 0 différent, pour `run1` et pour `run2` (`compare.log`, lignes « CSV comparés : 61 ; différents : 0 »).
- **Tableaux `results/tables/table1.tex`, `table2.tex`, `tableS3.tex`** : `bin/compare_txt.py` : `RESULTAT: identique`, 0 ligne de représentation différente, et `cmp` code 0 (identiques à l'octet), pour `run1` et `run2`.
- **`data/data_macroprudential.csv`** : réécrit par l'étape `00_run_generate_data_macroprudential.py` ; `diff -rq` de `data/` contre le paquet : aucune différence (`compare.log`, « diff data : code 0 »).
- **`run1` contre `run2`** (`diff -r run1/results run2/results`, tolérance nulle) : seuls les 38 PDF diffèrent à l'octet ; aucun CSV, aucun `.tex`, aucun PNG ne diffère.
- **Figures PDF (hors verdict)** : les 38 diffèrent à l'octet du livré, et d'une exécution à l'autre ; `cmp` seulement, aucune comparaison de contenu (le PDF embarque en général une date de création) ; non examiné davantage.
- **Fichiers ajoutés** : chaque exécution écrit 420 fichiers que le paquet ne livre pas (journaux `horizon_*.log` et PNG sous `logs/` et `plots/` de chaque spécification de `results/estimation/`) ; aucun fichier livré n'est absent après exécution (`compare.log`, « Fichiers livrés absents ou ajoutés » : 420 lignes `>`, 0 ligne `<` par exécution).

## Ce qui n'est pas régénéré

Les sorties de simulations `results/simulations/**` (67 dossiers d'expériences, `summary.csv` et `summary.txt`) restent celles du paquet : `diff -r` de `results/simulations` contre le paquet, code 0, pour `run1` et `run2` (elles n'ont pas été écrites). Les figures et les tableaux comparés ci-dessus en sont dérivés : le verdict *reproduit* dit que, à ces entrées livrées, le code du paquet retrouve les tableaux livrés et l'exemple empirique livré ; il ne dit rien du recalcul des simulations. Une expérience (102, `python 102_properties_rcf_goldi_svar.py`, 27 configurations × 10 000 simulations) est lancée en variante détachée (`lance_sim102.sh`, `run_sim102.log`, copie `run3`) ; son résultat est donné dans la section suivante, sans changer le verdict ci-dessus.

## Variante : expérience de simulation 102 régénérée

- Commande : `python 102_properties_rcf_goldi_svar.py` (script du paquet, 27 configurations × 10 000 simulations), lancée détachée par `lance_sim102.sh` (journal `run_sim102.log`) : début 2026-12-24T20:24:44Z, fin 2026-12-25T00:50:06Z, code 0, 15 922 s (`run_sim102.log`, relevé par `ssh sd-92569 'tail -5 ~/work/z21030557/run_sim102.log'`). Le paquet donne 459,41 s sur sa machine ; durée hors verdict, par nature.
- Comparaison : `scp bin/compare_csv.py bin/compare_txt.py rapports/zenodo-21030557/compare_sim102.sh sd-92569:work/z21030557/` puis `bin/capture.sh rapports/zenodo-21030557/compare_sim102.log 'cd ~/work/z21030557 && sh compare_sim102.sh'` (code 0), au critère de CRITERE.md.
- `summary.csv` (régénéré, `run3`) contre le livré : `bin/compare_csv.py --rtol 1e-6 --atol 1e-9` : `RESULTAT: identique` (`compare_sim102.log`). Les deux fichiers diffèrent à l'octet (`cmp`, code 1), par l'écriture du dernier chiffre de valeurs flottantes (par exemple `0.4652731944625704` contre `0.4652731944625703`) ; écart relatif de l'ordre de 10⁻¹⁶, très en dessous du critère.
- `summary.txt` contre le livré : `bin/compare_txt.py` : une seule ligne diffère, la ligne 2, la durée (« 459 » contre « 15898 », « .41s » contre « .85s ») ; durée, hors verdict ; aucune autre différence.
- `results.csv` (73 258 896 octets) est écrit par l'exécution ; le paquet ne le livre pas : rien à comparer.
- Portée de cette variante : une expérience sur une cinquantaine ; les autres simulations ne sont pas régénérées.

## Historique

Rien à signaler (rapport nouveau). 2026-12-25 : section « Variante » ajoutée (auteur) ; verdict inchangé ; l'état repasse à `brouillon` pour relecture de l'ajout.
