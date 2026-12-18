# Rapport zenodo-24724932 — état : publiable

Verdict : **reproduit** — portée : **paquet**

Couverture : *régénération* limitée à quatre fichiers — `data/processed/cofer_2022q4.csv`, `panel_monthly_v33.csv`, `panel_notaB.csv`, `panel_v4_exante.csv`, réécrits par `python run_all.py` et comparés aux fichiers livrés — avec, en plus, les contrôles internes du paquet (les `assert` des scripts, qui comparent des valeurs recalculées à des valeurs publiées inscrites dans le code). Le paquet ne livre aucun dossier `outputs/` : les 27 autres fichiers écrits (JSON, tables `.tex`, figures PNG) n'ont aucun homologue livré et ne sont comparés à rien, sinon par ces `assert`.

Critère de *reproduit* : `CRITERE.md`, commité avant toute exécution (commit 9f12c26). Critère par défaut du contrat (6 ter) : `--rtol 1e-6 --atol 1e-9` ; le paquet n'annonce aucune tolérance numérique de comparaison (README relu, `readme.log`) ; ses `assert` ont leurs propres seuils, qui n'ont pas à être cités puisqu'aucun ne s'est déclenché. Hors verdict, nommés avant la comparaison : les PNG et PDF (aucun PNG n'a d'homologue livré hors `fof_autonomy_repression.png`, non réécrit). Rien d'autre n'est écarté.

## Paquet

- Zenodo 24724932, version 6.0.0, « Replication package for: Where the Gap Lies: Negative Real Sovereign Yields in Advanced and Emerging Economies, 2015–2024 », publié le 2026-12-01, type jeu de données, accès ouvert, CC BY 4.0, quatre créateurs (`fiche_zenodo.json`). La fiche le relie par `isSupplementTo` à l'article DOI 10.3390/economies14120636 (*Economies*) ; elle dit que la version révisée est soumise à la revue. L'article n'est pas lu : portée *article* non revendiquée.
- Choix : paquet lié par la fiche à un article de revue par un DOI de revue ; trouvé par la recherche Zenodo `("requirements.txt" OR "renv.lock" OR "Project.toml") AND (replication OR reproducibility) AND metadata.related_identifiers.scheme:doi` (`rapports/zenodo-recherche-20261218/req2_py.json`), après la collection `ej-replication-repository` (`req1_ej.json`) dont les paquets lus étaient sous Stata ou sans code (`liste_*.log` du même dossier). Aucune lecture des noms d'auteurs dans ce choix.
- Archive téléchargée : `repression_v6.0.0_replication_zenodo.zip`, md5 `ab24d2dcbb8894d22541540a0c476852`, identique à la somme de la fiche (`telecharge.log`). Contenu : `README.md`, `requirements.txt`, `run_all.py`, `scripts/` (dont `download_r1/`, réseau, hors `run_all.py`), `data/raw/`, `data/processed/` (`inventaire.log`).
- Sorties de référence livrées : les fichiers de `data/processed/` (CSV, un `.md`, un PNG) ; les valeurs attendues inscrites dans les `assert` (`script62.log`, `grep -n assert`).

## Environnement

- sd-92569, podman sans root, `--network none`, sans capacité, racine en lecture seule, seule la copie du paquet montée en écriture. Image de base `docker.io/library/python@sha256:1284ed9f6807edb3fb05db99bce501971395b964ea445bc6d19d4eb5712ffeb6` (Python 3.13.18). Le fichier de dépendances du paquet dit « Python 3.13.14, Windows 11 » : le patch de Python et le système diffèrent.
- Dépendances : `requirements.txt` du paquet, copié sans changement (pandas 2.3.3, numpy 2.3.3, scipy 1.16.2, matplotlib 3.10.8, openpyxl 3.1.5, xlrd 2.0.2), versions résolues dans `build.log` (dont pillow 13.0.0, fonttools 4.69.1, pytz 2026.6). Le README cite aussi PyMuPDF parmi les paquets principaux ; il n'est pas dans `requirements.txt` et aucun script exécuté ne l'importe (`imports.log`) : non installé, et la chaîne n'en a pas eu besoin.
- Image archivée : `~/images/zenodo-24724932.tar` sha256 `e92c948967cb011ba42c8cec4e02530bfab15e56fff97de0e538b5894102abcd`, identifiant d'image `ede82511219059e552763aecd37d593d52425351d3273861003ca6a2584ae742` (`build.log`).

## Commandes

- Construction : `scp rapports/zenodo-24724932/lance_build.sh rapports/zenodo-24724932/Containerfile rapports/zenodo-24724932/requirements.txt sd-92569:work/z24724932/` puis `bin/capture.sh rapports/zenodo-24724932/build.log 'cd ~/work/z24724932 && sh lance_build.sh'`.
- Exécution : `scp rapports/zenodo-24724932/lance_run.sh rapports/zenodo-24724932/run_in.sh rapports/zenodo-24724932/compare.sh bin/compare_csv.py bin/compare_json.py sd-92569:work/z24724932/` puis `bash bin/lance_detache.sh work/z24724932 lance_run.sh run_total.log`. `lance_run.sh` copie le paquet, lance dans le conteneur `python run_all.py` (la commande du README, « How to reproduce »), puis `compare.sh`. Lancée le 2026-12-18 à 20:03:38Z, finie à 20:34:44Z : « run_all.py code 0 durée 1864 s » (`run_total.log`, ligne 794), « All steps finished » (ligne 793). Les 18 étapes ont terminé (« done in … s »), donc aucun `assert` ne s'est déclenché. Le README annonce environ 15 minutes ; la durée mesurée est de 31 minutes (étapes 39 : 385 s, 52 : 349 s, 65 : 604 s, 66 : 424 s).
- Comparaison : `compare.sh`, copiée par `scp sd-92569:work/z24724932/compare.log rapports/zenodo-24724932/compare.log` ; décompte des fichiers écrits : `ecrits.log` (32 lignes dans `.ecrits.txt`, dont ce fichier lui-même : 31 fichiers du paquet écrits, 4 + 27 ; 135 fichiers livrés).

## Résultats

1. **Quatre fichiers CSV livrés réécrits par l'exécution, comparés à leur homologue livré** : `bin/compare_csv.py --rtol 1e-6 --atol 1e-9` : « RESULTAT: identique (atol=1e-09, rtol=1e-06) » pour `cofer_2022q4.csv`, `panel_monthly_v33.csv`, `panel_notaB.csv`, `panel_v4_exante.csv` (`compare.log`, lignes 1 à 8). Aucun écart au-delà du critère.
2. **Fichiers livrés non réécrits** : `panel_monthly_v32.csv` (sha256 de la copie exécutée égal à celui du livré, `ecrits.log`) et les six fichiers de `fof_autonomy_2026-11-10/` ne sont pas écrits par `run_all.py` : non comparés.
3. **Vingt-sept fichiers écrits sans homologue livré** (`outputs/results_v5.json`, `results_r1.json`, `results_r1_datos.json`, deux fichiers `COTEJO`/`FUENTES`, 16 tables `.tex`, 6 PNG ; `grep -c "SANS HOMOLOGUE" compare.log` : 27) : non comparables ; leurs valeurs ne sont couvertes que par les `assert` des scripts (par exemple incidence 63,2 % et 19,8 %, `scripts/65_r1_analisis.py` lignes 18-19, `grep -n assert` dans `script62.log`), tous passés puisque chaque étape a rendu le code 0. Ce sont des contrôles du paquet, non une comparaison à une sortie livrée ; le verdict repose sur le point 1 et sur l'exécution complète sans échec, pas sur une comparaison de ces fichiers.

Aucune valeur au-delà du critère : verdict proposé **reproduit**, portée **paquet**.

## Limites

- La comparaison à un fichier livré ne porte que sur quatre fichiers de données intermédiaires ; les résultats des tables et figures du paquet ne sont vérifiés que par les `assert` internes, que le paquet a lui-même écrits. Le rapport ne dit rien des nombres de l'article, que je n'ai pas lus.
- Une seule exécution ; la stabilité d'une exécution à l'autre n'est pas mesurée. Environnement différent de celui de l'auteur (patch de Python, système, dépendances transitives).
- Le README annonce environ 15 minutes ; la mesure est de 31 minutes sur sd-92569 (nombre de cœurs : `run_total.log`, ligne 5).
