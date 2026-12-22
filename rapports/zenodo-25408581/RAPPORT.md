# Rapport zenodo-25408581 — état : publiable

Verdict : **reproduit** — portée : **paquet**

Couverture : *régénération* — le panel de données (`release_panel.csv`) est reconstruit depuis les cinq entrées archivées, puis les trois fichiers de résultats livrés (`estimates.csv`, `headline_decomposition.csv`, `table_rows.tex`) sont régénérés et comparés aux fichiers livrés. La figure PDF est hors verdict (voir le critère) ; elle est identique à l'octet à titre d'information.

Critère de *reproduit* : `CRITERE.md`, commité avant toute exécution (commit 1e98cdc). Le paquet n'annonce aucune tolérance chiffrée (il propose une somme de contrôle exacte) : défaut du contrat, `bin/compare_csv.py --rtol 1e-6 --atol 1e-9` pour les CSV, `cmp` pour `table_rows.tex`, tout le reste identique. Hors verdict, nommé avant l'exécution : `Results/cpi_yield_sensitivity.pdf` (figure, PDF), `README.pdf`, `README.tex`. Rien d'autre n'est écarté. Une précision : le critère prévoyait `release_panel.csv` comme sortie de reconstruction ; la sortie a été nommée `rebuilt_panel.csv` pour ne pas écraser le panel livré, qui alimente l'analyse (dit au critère).

## Paquet

- Zenodo 25408581, « Replication materials for Core Inflation News and Treasury Yields after Fed Liftoff », publié le 2026-12-19, type logiciel, accès ouvert, CC BY 4.0, un créateur (nom, affiliation et ORCID : `FICHE.md`), aucun article ni identifiant lié dans la fiche (`fiche_zenodo.json`). Portée *article* non revendiquée : aucun article paru n'est lié, l'article n'est pas lu.
- Choix : les quatre requêtes consignées plus tôt la même nuit (`rapports/zenodo-recherche-20261222/` : collection EJ page 5, ECTJ page 3, restud page 3, recherche Zenodo `"replication package" AND (python OR julia OR "R scripts")`) n'ont donné aucune fiche liée à un article paru par un DOI de revue ; dépôt récent, donc, pris dans la liste de la quatrième requête (`liste_zenodo.sh` sur `req4_python.json`) ; archives lues : `liste_25408581.log` et `liste_25537437.log` (ce dernier, mêlant R, Python et Stata, non retenu). Aucune lecture des noms d'auteurs dans ce choix.
- Langage : Python 3.13, données incluses (cinq entrées archivées et panel assemblé), aucun accès réseau nécessaire (`grep_reseau.log` : aucune occurrence de réseau, de sous-processus ni d'horloge dans `run_analysis.py` et `rebuild_release_panel.py`).
- Réserve du README : « the data files are obtained separately » (fiche Zenodo) ; or l'archive `Replication.zip` contient les cinq entrées et le panel (`liste_25408581.log`), et leurs sommes de contrôle sont celles de `SHA256SUMS_Inputs.txt` (voir plus bas). Le paquet s'exécute donc sans rien obtenir d'ailleurs.

## Environnement

- sd-92569, podman sans root, `--network none`, sans capacité, racine en lecture seule, copie du paquet montée en écriture. Image `docker.io/library/python@sha256:1284ed9f6807edb3fb05db99bce501971395b964ea445bc6d19d4eb5712ffeb6` (Python 3.13.18, `build.log` ligne 91), dépendances de `requirements.txt` du paquet en versions exactes (numpy 2.5.5, pandas 2.2.3, scipy 1.18.1, statsmodels 0.15.0, matplotlib 3.11.2 ; versions résolues complètes par `pip freeze` : `build.log`) ; image construite archivée, `~/images/zenodo-25408581.tar`, sha256 `1418c3f4d3ca387b4bbefa890b05403f158da4adcabfedd470ec907ee427cace`, identifiant d'image `9fe0f42fc8a9…` (`build.log`).
- Archive téléchargée du paquet : MD5 `687a26742a0f90a2b510a7d8434b1f57`, identique à celui de la fiche Zenodo (`telechargement.log` ligne 4 ; `fiche_zenodo.json`).

## Commandes

- Téléchargement et lecture du README : `telecharge_extrait.sh` (appel dans son en-tête), code 0 (`telechargement.log`).
- Construction : `lance_build.sh` (appel dans son en-tête), code 0, 36 s (`build.log`).
- Exécution : `lance_run.sh` (appel dans son en-tête), code 0, 5 s par exécution (`run_total.log`), sur deux copies du paquet (`run1`, `run2`) ; `run1` est celle du verdict. Quatre étapes par copie, celles du README : `sha256sum -c SHA256SUMS_Inputs.txt` ; `python -B rebuild_release_panel.py rebuilt_panel.csv` ; `python -B run_analysis.py --panel release_panel.csv --output-dir Results` ; `sha256sum -c SHA256SUMS_Results.txt`.
- Comparaison : `scp bin/compare_csv.py rapports/zenodo-25408581/compare.sh sd-92569:work/z25408581/` puis `bin/capture.sh rapports/zenodo-25408581/compare.log 'cd ~/work/z25408581 && sh compare.sh'` (code 0).

## Résultats

1. **Entrées** : les cinq fichiers archivés passent `sha256sum -c SHA256SUMS_Inputs.txt` : cinq « OK », dans `run1` et `run2` (`compare.log`, lignes 54 à 59 et 70 à 75).
2. **Reconstruction du panel** : le programme du paquet affiche « 121 releases. Rebuilt panel matches the archived panel byte for byte. » (`compare.log`, ligne 61) ; `release_panel.csv` livré contre `rebuilt_panel.csv` : « identique » sous `--rtol 1e-6 --atol 1e-9` et `cmp` code 0, pour `run1` (lignes 6 et 7) et `run2` (lignes 26 et 27).
3. **Analyse** : `run_analysis.py` écrit « 105 overlapping-window releases and 121 extended-panel releases. All regression checks passed. » (`compare.log`, ligne 64).
4. **Fichiers de résultats** : `Results/estimates.csv` et `Results/headline_decomposition.csv` : « RESULTAT: identique » sous `--rtol 1e-6 --atol 1e-9`, et `cmp` code 0, c'est-à-dire identiques à l'octet (lignes 9 et 10, 12 et 13) ; `Results/table_rows.tex` : `cmp` code 0 (ligne 15) ; mêmes résultats pour `run2` (lignes 29 à 35). Aucune différence : ordre de grandeur des écarts, zéro.
5. **Somme de contrôle du paquet** : `sha256sum -c SHA256SUMS_Results.txt` : quatre « OK », dont la figure PDF (`compare.log`, lignes 66 à 69 et 82 à 85). La figure `cpi_yield_sensitivity.pdf` est identique à l'octet à la figure livrée (`cmp` code 0, sha256 `fcc9eb8320c4…`, lignes 17 à 19) ; hors verdict.
6. **Variation d'une exécution à l'autre** (hors verdict) : `run1` contre `run2`, tolérance nulle, trois CSV « identique », `table_rows.tex` et PDF identiques (`compare.log`, lignes 44 à 52).
7. **Fichiers** : la seule différence de liste entre le paquet livré et la copie exécutée est `rebuilt_panel.csv`, ajouté par l'étape 2 (`compare.log`, lignes 20 à 23).

Aucune valeur au-delà du critère : verdict **reproduit**, portée **paquet**, couverture **régénération**.

## Limites

- La portée est *paquet* : les nombres de l'article que le README désigne par son titre (aucun DOI lié dans la fiche) ne sont pas lus ni comparés. Le rapport ne dit rien de la correspondance entre `Results/estimates.csv` et ce qu'imprime la publication.
- Deux exécutions dans le même environnement, de cinq secondes chacune : la stabilité entre machines ou entre versions de bibliothèques n'est pas mesurée. Le README dit que Python 3.13 est la version avec laquelle les résultats ont été vérifiés ; c'est celle qui a été utilisée.
- Le README écrit `shasum -a 256 -c` : `sha256sum -c`, équivalent sous Linux, a été utilisé.
- Les entrées (calendrier de consensus, séries de rendements) sont les copies archivées du paquet ; leur exactitude à la source n'est pas vérifiée, et le README lui-même note que les sources actuelles peuvent avoir changé.
- Le paquet est publié le 2026-12-19 et l'exécution a lieu le 2026-12-22 : aucune réponse de l'auteur n'est attendue, le verdict n'étant pas *divergent*.
