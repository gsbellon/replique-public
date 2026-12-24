# Rapport zenodo-25566875 — état : publiable

Verdict : **reproduit** — portée : **paquet**

Couverture : *régénération* — les sept CSV et le JSON de résultats que le paquet livre (`panel.csv`, `regions.csv`, `descriptives.csv`, `sigma.csv`, `club_atlas.csv`, `club_hdi_2014_2024_all514.csv`, `robustness.csv`, `results.json`) sont régénérés par la commande documentée et comparés aux fichiers livrés. Les figures (images) sont hors verdict.

Cette exécution fait suite à l'invitation de l'auteur à réexécuter la version 1.1 du paquet du rapport zenodo-25474031 (version 1.0, verdict *divergent*) ; ce rapport-là n'est pas modifié et celui-ci ne s'appuie sur aucune de ses conclusions : critère, environnement et comparaison sont refaits.

## Critère (écrit avant toute exécution : `CRITERE.md`, commit 01da47e)

Le paquet annonce sa propre tolérance : 1e-6 relatif, 1e-9 absolu près de zéro (README, « Reproducibility » ; description Zenodo, `fiche_zenodo.json`). Elle coïncide avec le défaut du 6 ter : CSV par `bin/compare_csv.py --rtol 1e-6 --atol 1e-9`, JSON par `bin/compare_json.py --rtol 1e-6 --atol 1e-9`, un appel par fichier ; le reste identique. Hors verdict, nommés avant l'exécution : figures `results/figures/*` (PNG, TIFF), `Club_Atlas.xlsx`, `analysis_plan.md`, `CHANGELOG.md`, `data/raw/bps/*.json`. Le critère n'a pas été modifié après l'exécution.

## Paquet

- Zenodo 25566875, version v1.1, « Replication code for "Narrowing but not merging" … (Python) », publié le 2026-12-23, logiciel, accès ouvert, CC-BY-4.0, un fichier `Nuril_2026_convergence_clubs_replication_package_v1.1.zip` (5 729 176 octets), MD5 `6a731bb654400505fca23b98a4411120` identique à celui de la fiche (`telechargement.log` ligne 4 ; `fiche_zenodo.json`). La fiche lie un préprint Zenodo et un jeu de données Zenodo ; aucun article paru par un DOI de revue : portée *paquet* seulement, l'article n'est pas lu.
- README (`telechargement.log`) : Python 3.12.16, `python code/run_all.py`, sans réseau (les réponses brutes de l'API BPS sont livrées). `run_all.py` supprime `results/*.*` et `data/processed/*.csv`, régénère puis exécute `verify.py`.
- Aucun appel réseau, sous-processus ni date dans les scripts exécutés ; les écritures sont celles de `results/` et `data/processed/` : `grep_reseau.log`. `00_download.py` n'est pas exécuté.

## Environnement

- sd-92569, podman sans root, `--network none`, sans capacité, racine en lecture seule, copie du paquet montée en écriture. Image `docker.io/library/python@sha256:139b4d7d7a59d354cc889099e972f4b3e1652b71ee03209024e74c76660d8ac7` (Python 3.12.16, `image_base.log`, `build.log` ligne 16), dépendances de `requirements.txt` du paquet en versions exactes (numpy 2.5.5, pandas 3.1.2, scipy 1.18.1, statsmodels 0.15.0, matplotlib 3.11.2, pillow 13.0.0, openpyxl 3.1.5, requests 2.34.2 ; `pip freeze` complet : `build.log`). Image archivée `~/images/zenodo-25566875.tar`, sha256 `9acf9ea9b57d700f84bb7be1eae59d68253b0ccfc3c43965b8c18755193bdcf8`, identifiant d'image `c7fd09f875df…` (`build.log`).

## Commandes

- Téléchargement et lecture du README : `scp rapports/zenodo-25566875/telecharge_extrait.sh sd-92569:work/` puis `bin/capture.sh rapports/zenodo-25566875/telechargement.log 'sh work/telecharge_extrait.sh'` (code 0).
- Construction : `lance_build.sh` (appel dans son en-tête), code 0, 9 s (`build.log`).
- Exécution : `lance_run.sh` (appel dans son en-tête), code 0 deux fois, 43 s par exécution (`run_total.log`), sur deux copies (`run1`, `run2`) ; `run1` est celle du verdict. Fins de journal (`logs_run.log`, produit par `bin/capture.sh rapports/zenodo-25566875/logs_run.log 'cd ~/work/z25566875 && tail -n 8 logs/run1.log logs/run2.log'`).
- Comparaison : `scp bin/compare_csv.py bin/compare_json.py rapports/zenodo-25566875/compare.sh sd-92569:work/z25566875/` puis `bin/capture.sh rapports/zenodo-25566875/compare.log 'cd ~/work/z25566875 && sh compare.sh'` (code 0).

## Résultats

1. **Exécution** : `python code/run_all.py` se termine par le code 0, deux fois (`run_total.log`, `logs_run.log`).
2. **Contrôle propre du paquet** : `verify.py` affiche « VERIFIED (relative tolerance 1e-06, absolute 1e-09) » pour `run1` et `run2` (`logs_run.log`, lignes 11 et 21) ; zéro valeur différente dans chaque fichier (248, 104 724, 3 605, 2 904, 150 et 112 valeurs pour les six fichiers que `verify.py` liste). Ce contrôle est celui du paquet ; le verdict repose sur la comparaison suivante.
3. **Fichiers de résultats** : les huit fichiers régénérés par `run1` sont « RESULTAT: identique (atol=1e-09, rtol=1e-06) » aux fichiers livrés de `results/` et `data/processed/` (`compare.log`, lignes 5 à 20) ; de même pour `run2` (lignes 56 à 71). Aucune valeur au-delà du critère ; ordre de grandeur des écarts au-delà du critère : aucun.
4. **Variation d'une exécution à l'autre** (hors verdict) : `run1` contre `run2`, tolérance nulle : sept CSV et JSON « identique (atol=0.0, rtol=0.0) » (`compare.log`, lignes 106 à 121).
5. **Figures** (hors verdict, images) : les `sha256sum` des 14 fichiers (PNG et TIFF) régénérés diffèrent de ceux des fichiers livrés, pour `run1` comme `run2` (`compare.log`, lignes 21 à 49 et 72 à 100) ; le README dit que les figures ne font pas partie du contrôle numérique. Les images ne sont pas comparées.
6. **Fichiers** : la seule différence de liste entre le paquet livré et la copie exécutée est l'ajout de deux fichiers `__pycache__/*.pyc` dans `code/` (`compare.log`, lignes 50 à 54), produits par l'exécution.

Aucune valeur au-delà du critère : verdict **reproduit**, portée **paquet**, couverture **régénération**.

## Limites

- La portée est *paquet* : les nombres du préprint ne sont ni lus ni comparés.
- Deux exécutions dans le même environnement (même machine, même image) : la stabilité entre processeurs n'est pas mesurée ici ; la description Zenodo en affirme l'essai sur Windows et douze machines Linux, ce que ce rapport ne vérifie pas.
- Les réponses brutes de l'API BPS sont celles du paquet ; leur exactitude à la source n'est pas vérifiée (`00_download.py` n'est pas exécuté).
- Le rapport zenodo-25474031 (version 1.0) reste tel qu'il est ; ce rapport ne le commente pas.
