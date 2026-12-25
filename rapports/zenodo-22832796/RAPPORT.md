# Rapport zenodo-22832796 — état : publiable

Verdict : **reproduit** — portée : **paquet**

Couverture : *régénération* — pour la piste E seulement (le modèle Julia) : les deux fichiers de résultats numériques livrés (`output/figures/model/summary_stats.txt`, `output/figures/model/output_by_M_exportdata.csv`) sont régénérés et comparés. Les pistes A, B, C, D (Stata, MATLAB) ne sont ni exécutées ni couvertes (voir « Limites »). Les 61 figures PDF sont hors verdict, identiques à l'octet aux fichiers livrés une fois la date de création masquée.

Critère de *reproduit* : `CRITERE.md`, commité avant toute exécution (commit 955b19e). Le paquet n'annonce aucune tolérance numérique : défaut du contrat, `bin/compare_csv.py --rtol 1e-6 --atol 1e-9` pour le CSV, `bin/compare_txt.py --rtol 1e-6 --atol 1e-9` pour `summary_stats.txt`. Hors verdict, nommé avant l'exécution : les PDF, les journaux `logs/`, la variante `promotion_steps = 2`. La plateforme (Linux x86-64, le README ne teste que Windows 11) n'est pas une tolérance.

## Paquet

- Zenodo 22832796, « Job Levels and Wages - Replication Material », publié le 2026-10-07, type logiciel, accès ouvert, CC BY 4.0, deux créateurs (nom, affiliation et ORCID : `FICHE.md`), communauté `restud-replication`, aucun article ni identifiant lié dans la fiche (`fiche_zenodo.json`). Le README annonce l'article *Job Levels and Wages* (*Review of Economic Studies*, manuscrit accepté) sans DOI : portée *article* non revendiquée, l'article n'est pas lu.
- Choix : paquet de la collection `restud-replication` (requête `rapports/zenodo-recherche-20261225/req5_restud1.json`, lue par `bin/liste_zenodo.sh`) ; aucun DOI de revue dans la fiche, dépôt récent, dit comme tel. Quatre README lus cette nuit (`readme_*.log`) ; les paquets 23195869 (environ 25 h sur 32 cœurs) et 23479159 (Stata) ont été laissés. Aucune lecture des noms d'auteurs dans ce choix.
- Ce que le README annonce : 58 sorties, dont 11 reproductibles sans donnée restreinte (`run_all.do`, environ 40 min), 47 qui exigent des microdonnées allemandes non distribuées (SES, SOEP, SIAB-R, VSKT, BIBB/BAuA), 0 « non reproductibles » ; les pistes A, B, D en Stata exigent ces données, la piste C (BLS, Stata + sorties MATLAB livrées) est publique mais en Stata. La piste E (modèle Julia, figures 5 à 9, colonnes « Model » de la Table 7) est la seule sans logiciel payant ni donnée restreinte : c'est elle qui est exécutée (`README.md`, « Instructions to replicators », lu dans `readme_22832796.log`).

## Environnement

- sd-92569, podman sans root, `--network none`, sans capacité, racine en lecture seule, copie du paquet montée en écriture, dépôt Julia inscriptible en `/tmp` (`lance_run.sh`).
- Image `docker.io/library/julia:1.12.6@sha256:b11ce0cc9e3f7e341947116aa7d4e813e7014a93b5883164bd727a11d1e3add9` (`image_base.log` ; Julia 1.12.6 comme le README, `build.log`), `Project.toml` et `Manifest.toml` livrés par le paquet (254 paquets figés, `julia_version = "1.12.6"` : `manifest_resume.log`) instanciés et précompilés à la construction ; un PDF d'essai y est écrit (`build.log`, 4 860 octets). Image archivée, `~/images/zenodo-22832796.tar`, sha256 `eda104db190fdddc3af25bee37917fde4a9860b146893be5832f2d69dbe048f8`, identifiant d'image `af29dcb8f93595f7af2bc2b52ed2659b990a382705cddb7fc956dfe064d84a0b` (`build.log`). Les versions résolues sont celles du `Manifest.toml` livré (le `Pkg.instantiate` de l'exécution rend le code 0 sans réseau : `run_total.log`). Note : la commande `Pkg.status` de fin de `lance_build.sh` a échoué (`build.log`, « read-only file system » : dépôt de l'image en lecture seule sans dépôt inscriptible) ; elle n'a aucun effet sur l'exécution, qui a un dépôt inscriptible.
- Archive téléchargée du paquet : MD5 `f385e5fb7fba07caf2463fdd4b9b1372`, identique à celui de la fiche Zenodo (`telechargement.log` ligne 4 ; `fiche_zenodo.json`).

## Commandes

- Téléchargement : `telecharge_extrait.sh` (appel dans son en-tête), code 0 (`telechargement.log`).
- Construction : `lance_build.sh` (appel dans son en-tête), code 0, 518 s (`build.log`).
- Exécution : `lance_run.sh` (appel dans son en-tête), détachée, code 0 pour chaque étape (`run_total.log`) : `Pkg.instantiate()` 3 s ; `StaticModelGraphs.jl` 35 s ; `StaticModelOutputByM.jl` 32 s ; `CareerDynamicsModel.jl` 3 415 s (le README annonce environ 36 min ; exécuté pendant qu'un autre job occupait sept des huit cœurs de l'exécuteur). Le dossier `output/figures/model/` est retiré de la copie d'exécution avant le lancement : aucune valeur livrée n'est relue par le code. Sortie standard du modèle se termine par `TRACK E MARKER: CareerDynamicsModel.jl completed`.
- Comparaison : `scp bin/compare_csv.py bin/compare_txt.py rapports/zenodo-22832796/compare.sh sd-92569:work/z22832796/` puis `bash bin/capture.sh rapports/zenodo-22832796/compare.log 'cd ~/work/z22832796 && sh compare.sh'` (code 0) ; PDF : `pdf_date.sh` (appel dans son en-tête, `pdf_date.log`, code 0) ; `pdf_diff.log` : une figure examinée à la main (`cmp -l`, `strings`).

## Résultats

1. **`output_by_M_exportdata.csv`** (65 lignes, `manifest_resume.log`) : « RESULTAT: identique (atol=1e-09, rtol=1e-06) » (`compare.log`, lignes 5 et 6).
2. **`summary_stats.txt`** (48 lignes ; cibles de calibration, rendement de l'éducation, effets « silverback » et d'ancienneté, dont la valeur 2,0 « Pooled regression » et 1,6 d'ancienneté des colonnes « Model » de la Table 7 selon le README) : « RESULTAT: identique » sous le critère, 0 ligne de représentation différente, et `cmp` code 0 : identique à l'octet (`compare.log`, lignes 8 à 11). Ordre de grandeur des écarts : zéro.
3. **Fichiers** : 63 fichiers livrés dans `output/figures/model/`, 63 régénérés, mêmes noms (`compare.log`, lignes 12 à 16).
4. **PDF** (61, hors verdict) : aucun n'est identique à l'octet tel quel (`compare.log`, ligne 79), contrairement à ce que le README annonce pour les figures du modèle (« byte-identical (SHA-256) ») ; les différences sont au plus 10 octets par fichier et se réduisent à la valeur de `/CreationDate` (par exemple `D:20260918155425` livré, `D:20261225204308` régénéré, `pdf_diff.log`) : après remplacement de cette seule valeur dans les deux fichiers, 61 sur 61 sont identiques à l'octet (`pdf_date.log`, ligne 4). La date est un champ qui change par nature (6 ter) ; le fait est consigné parce que le README annonce une identité à l'octet que seule la date contredit.

Aucune valeur au-delà du critère : verdict **reproduit**, portée **paquet**, couverture **régénération** (piste E).

## Limites

- Portée *paquet* : les nombres de l'article ne sont pas lus. Le rapport ne dit rien de la correspondance entre `summary_stats.txt` et ce que l'article imprime.
- Seule la piste E est couverte. Le README compte 11 sorties reproductibles sans donnée restreinte, parmi lesquelles celles de la piste C, qui est en Stata : le rapport n'en couvre que la partie Julia. Les pistes A, B, C, D (Stata 18, MATLAB pour l'ingestion de C) sont hors périmètre (article 1) ; leurs logs livrés (`logs/`) ne sont pas régénérés ni lus. Le rapport n'affirme rien de ces sorties, ni des trois nombres que le README dit corrigés dans la version publiée.
- Une seule exécution de la piste E (le README note deux exécutions identiques de leur côté) ; la stabilité entre machines n'est mesurée que par cette comparaison avec la sortie livrée, produite sous Windows 11.
- La variante `promotion_steps = 2` (note de bas de page de la calibration ; `logs/model_run_promotion_steps2.log` livré) n'est pas exécutée : elle exige de modifier le code.
- Les données embarquées dans `CareerDynamicsModel.jl` (cinq moyennes de log-salaires, deux séries d'âge, README) viennent de données restreintes ; leur exactitude à la source n'est pas vérifiée.
