# Rapport zenodo-24021488 — état : publiable

Verdict : **reproduit** — portée : **paquet**

Couverture : *régénération* pour les quatre tableaux du paquet (Tableaux 1 à 4), reconstruits par la « route 1 » du README à partir des intermédiaires livrés (`expected_output/`) et comparés aux tables livrées ; ces intermédiaires eux-mêmes (simulations Monte Carlo, réseaux entraînés) ne sont **pas** régénérés. S'y ajoutent les *contrôles internes* du paquet (27 nombres du texte, bornes du tamis, pentes IV/MCO), cités tels qu'imprimés. Les quatre PNG de la Figure 1 sont hors verdict.

Critère de *reproduit* : écrit avant toute exécution, `CRITERE.md` (commité avant la première exécution, commit 959839d). Critère par défaut du contrat, `--rtol 1e-6 --atol 1e-9` pour les valeurs numériques, tout le reste identique ; le paquet n'annonce aucune tolérance numérique, mais annonce, pour ses tables, une comparaison par `diff --strip-trailing-cr` (README.txt, route 1, « The tables are compared with `diff --strip-trailing-cr` »), citée au critère et reprise ci-dessous (voir « Limites »).

## Paquet

- Zenodo 24021488, « Replication package for: "Nonparametric identification, estimation, and inference with discrete instruments" », publié le 2026-11-06, type logiciel, accès ouvert, CC BY 4.0, un créateur : Loh, Isaac (`fiche_zenodo.json` ; commande : `bin/capture.sh rapports/zenodo-24021488/fiche_zenodo.json "curl -sS -m 60 https://zenodo.org/api/records/24021488"`). La fiche cite l'article (*Quantitative Economics*, « conditionally accepted ») sans DOI de revue : l'article n'est pas lu, portée *article* non revendiquée.
- Choix : aucune fiche des collections `restud-replication`, `es-replication-repository` et `ej-replication-repository` (trois requêtes consignées, `rapports/zenodo-recherche-20261204/req1_restud.json`, `req2_es.json`, `req3_ej.json`, lues par `bash bin/liste_zenodo.sh <fichier>`) ne lie un article par un DOI de revue : dépôt récent, donc. Écartés : 22257013 (Stata et SAS, `liste_zip.log`), 24111758 (R, mais volet simulations conçu pour grappe ; non examiné plus avant), les paquets de plus de 100 Mo. Retenu : Python libre, données incluses, sorties de référence livrées, route de vérification documentée en minutes. Aucune lecture des noms d'auteurs dans ce choix.
- Une archive de 26 977 970 octets, MD5 de la fiche `3b1463e4bd076c54c65e559cb68bfe0f` concordant (`telechargement.log`, « pkg.zip: OK »), extraite sur l'exécuteur sans rien exécuter (`telecharge_extrait.sh`). README.txt lu (`readme.log`, `readme_expected.log`).
- Sorties de référence : `expected_output/` — `rmse_table.tex`, `rej_prob_table.tex`, `acceptance_prob_table.tex`, `application_table.csv`, quatre PNG, et les intermédiaires dont elles dérivent (`combined_grid_*.csv`, `combined_hyp_summary.csv`, `inf_results.csv`).

## Environnement

- sd-92569, podman sans root. Image `replab-npiv` (`Containerfile`, `lance_build.sh`, `build.log`) : base `python:3.10.18-slim` désignée par l'empreinte `sha256:594ef156eb80e7992517eadae6c4561f4618b9c325212de8340092c240561c99` (`image_base.log`) ; Python 3.10.18, numpy 2.0.1, pandas 2.3.3, scipy 1.15.3, matplotlib 3.10.6, statsmodels 0.14.5, torch 2.5.1+cpu : les versions exactes de `requirements.txt` du paquet (`build.log`, relevé des versions résolues). Image archivée `~/images/zenodo-24021488.tar`, sha256 `46ef8b0971b95152320d0fd6a7526d596ebd10929e24c6a3a3c0a81f77431c97`, identifiant d'image `0f751d1ec30b9e8d386d10b2c5a0bb623ec5e3dbf02ad34a7e0f89c00d7b4335` (`build.log`).
- Exécution : conteneur sans réseau, sans capacité, racine en lecture seule, copie propre du paquet montée en écriture (`lance_run.sh`). Variables fixées : `MPLBACKEND=Agg`, `APP_USETEX=0` (pas de LaTeX dans l'image), `APP_DEVICE=cpu`, `MC_DEVICE=cpu`. Les auteurs ont vérifié Python 3.10.18 sous Windows et Linux (README).

## Commandes

Les commandes de la route 1 du README, sans modification, dans l'ordre (`etapes.sh`, lancé par `lance_run.sh`) : `python build_rmse_table.py …` ; `cp … mc_results.csv` puis `python process_mc_hist.py` ; `python build_application_table.py …` ; `python graph_ken.py` ; `python iv_ols_slopes.py` ; `python check_sieve_bounds.py` ; `python intext_numbers.py`. Appel : `scp rapports/zenodo-24021488/lance_run.sh rapports/zenodo-24021488/etapes.sh sd-92569:work/z24021488/` puis `bin/capture.sh rapports/zenodo-24021488/run.log 'cd ~/work/z24021488 && sh lance_run.sh'`. Les sept étapes rendent le code 0, le tout en 9 s (`run.log`).

## Résultats

Comparaison : `scp bin/compare_csv.py rapports/zenodo-24021488/compare.sh sd-92569:work/z24021488/` puis `bin/capture.sh rapports/zenodo-24021488/compare.log 'cd ~/work/z24021488 && sh compare.sh'` ; fins de ligne : `scp rapports/zenodo-24021488/octets_sans_cr.sh sd-92569:work/z24021488/` puis `bin/capture.sh rapports/zenodo-24021488/octets_sans_cr.log 'cd ~/work/z24021488 && sh octets_sans_cr.sh'`.

1. **Tableau 4** (`application_table.csv`, 12 lignes) : `bin/compare_csv.py --rtol 1e-6 --atol 1e-9` : « RESULTAT: identique » ; avec `--rtol 0 --atol 0` aussi (`compare.log`, lignes 4-7). Valeurs (p-valeurs, décision à 5 %) lues dans `run.log`, étape 3.
2. **Tableaux 1, 2 et 3** (`rmse_table.tex`, `rej_prob_table.tex`, `acceptance_prob_table.tex`) : `diff -q --strip-trailing-cr` : identiques pour les trois (`compare.log`). `cmp` sans normalisation : différent pour les quatre fichiers texte (tables et CSV), octet 20 ou 43 de la ligne 1 (`compare.log`).
3. **Fins de ligne.** Les quatre fichiers livrés portent des fins de ligne CRLF (13, 21, 22 et 46 octets CR), ceux du rejeu aucun ; après suppression des seuls CR (`tr -d '\r'`), `cmp` : identique pour les quatre fichiers (`octets_sans_cr.log`). Aucune autre différence : ni valeur, ni texte, ni ordre.
4. **Contrôles internes du paquet** (non régénération, cités tels qu'imprimés, `run.log`) : `check_sieve_bounds.py` : « All fitted generators lie inside the sieve. » ; `iv_ols_slopes.py` : pentes IV/MCO des trois catégories (par exemple durables 0,424 / 0,024) ; `intext_numbers.py` : « 27 of 27 in-text numbers reproduce the paper. » (27 lignes `ok`, 0 écart). Ces trois scripts lisent les intermédiaires livrés ; leur verdict est celui du paquet.
5. **Intacts.** Le dossier `expected_output/` de la copie exécutée est identique au livré (`diff -rq`, `compare.log`) : l'exécution n'a pas modifié les références.
6. **Images (hors verdict).** Les quatre PNG régénérés diffèrent à l'octet des PNG livrés (`compare.log`, empreintes sha256). Le README prévoit cette différence sans LaTeX (`APP_USETEX=0`, « Its PNGs are then not byte-identical to the shipped ones »). Non comparés visuellement.

Aucune valeur au-delà du critère : verdict **reproduit**, portée **paquet**.

## Limites

- **Fins de ligne.** Le critère écrit avant l'exécution cite `diff --strip-trailing-cr` comme comparaison du paquet et dit que `cmp` aussi est rapporté, sans dire lequel décide pour les `.tex`. Le `cmp` brut échoue pour les quatre fichiers à cause des CRLF livrés (point 3), et seulement à cause d'eux. J'applique ici la comparaison annoncée par le paquet ; cette lecture est mienne, le relecteur peut la contester. Les valeurs numériques de `application_table.csv` sont de toute façon identiques sous le critère du contrat.
- **Ce que le verdict ne dit pas.** Les intermédiaires livrés (résultats des 136 000 simulations, réseaux `.pth`, intervalles de confiance) ne sont pas régénérés : routes 2, 2b et 3 du README non exécutées (de 12 minutes à environ 1 400 heures-cœur selon le README). Le paquet dit lui-même qu'un rejeu complet donnerait des estimations Monte Carlo égales à ces fichiers « up to simulation error, not exactly ». Le rapport atteste donc que les tableaux sont reconstruits de leurs intermédiaires livrés, non que ceux-ci sortent du code.
- Non faits : article non lu (portée *paquet*) ; `GE_HHLevel_ECMA.dta` et `kenya.csv` non rapprochés de la source Econometrica citée par le README ; `verify_tables.py` et `SMOKE=1 bash run_all.sh` non lancés ; Figure 1 non comparée visuellement.
- Données d'entrée : livrées dans le paquet (fichier `.dta` de 57,7 Mo), accès public déclaré par le README. Aucun réseau durant l'exécution.
