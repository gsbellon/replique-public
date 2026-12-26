# Rapport zenodo-21712473 — état : publiable

Verdict : **reproduit** — portée : **paquet**
Couverture : *régénération* (les sorties livrées sont régénérées et comparées : six CSV, un JSON, quatre fichiers texte, quatre binaires relus). Portée *paquet* : les nombres de l'article ne sont ni lus ni comparés (art. 6 ter).

## Paquet

- Zenodo 21712473, « Replication package for "The exact variance of the average treatment effect estimator in cluster randomised controlled trials" » (Fang, Yue — Chinese University of Hong Kong, Shenzhen ; Ridder, Geert — University of Southern California ; collection `ectj-replication-repository`), un fichier `3-replication-package.zip` (42 727 831 octets), CC-BY-4.0 (`fiche_zenodo.json`, `bin/capture.sh rapports/zenodo-21712473/fiche_zenodo.json "curl -sS -m 60 https://zenodo.org/api/records/21712473"`). La fiche ne porte aucun identifiant lié ; l'article est paru dans *Econometrics Journal* (DOI 10.1093/ectj/utag026, trouvé par Crossref : `crossref_titre.log`), mais ce rapport est de portée *paquet*.
- Commandes documentées (README, « Instructions to Replicators », `readme.log`) : `python application/run_application.py`, `python application/run_application.py --full-sample`, `python simulation/run_sim.py`, depuis `3-replication-package/` ; dépendances de `requirements.txt` (versions exactes). Graines fixes annoncées (`DGP_SEED = 500`, `SAMPLING_SEED = 42`, `FIXED_SEED = 399`), aucune tolérance annoncée (`CRITERE.md`).
- Choix du paquet : collection `ectj-replication-repository`, requêtes consignées dans `rapports/zenodo-recherche-20261226/` (trois requêtes ; écartés après lecture : 22015944 Matlab, 23066393 aucun code, 19751269 R sans sortie, 22100314 Stata, 20563927 Matlab, 22643167 R sans sortie).

## Critère (écrit avant toute exécution : `CRITERE.md`, commit adcaa22 ; appliqué ici tel que le contrat le fixe)

`CRITERE.md` a écrit d'avance `--rtol 1e-6 --atol 1e-9` pour CSV, JSON et textes (comparateurs communs) et « binaires identiques à l'octet ». Cette seconde clause est plus stricte que l'article 6 ter (chaque valeur numérique régénérée égale la valeur livrée à un millionième près, un milliardième en absolu près de zéro) ; le contrat fait autorité, comme la relecture du 2026-12-26 (`RELECTURE.md`) l'a rappelé. Le critère du verdict est donc celui du 6 ter : `--rtol 1e-6 --atol 1e-9` sur toute valeur numérique, y compris celles contenues dans les binaires relus ; texte, structure et valeurs manquantes identiques. Dates, durées, chemins et `python_version` sont nommés hors verdict. Un seul écart au-delà du critère ferait un *divergent*. Les différences à l'octet sont toutes listées ci-dessous.

## Environnement

- sd-92569, podman sans root. Image de base `python:3.13-slim-bookworm` par empreinte `sha256:1284ed9f6807edb3fb05db99bce501971395b964ea445bc6d19d4eb5712ffeb6` (`Containerfile`) ; Python 3.13.18 (les métadonnées livrées donnent 3.13.11 : patch différent) ; `numpy==2.1.3`, `pandas==3.0.0`, `scipy==1.17.0`, `statsmodels==0.14.6`, `tqdm==4.67.1`, `jinja2==3.1.6` (`requirements.txt` du paquet) et leurs dépendances résolues (`build.log`, lignes 57-68). Image `localhost/replab-21712473`, archivée `~/images/zenodo-21712473.tar`, sha256 `567239d0d7de0b14a3f79fe96aefa36d94d81e41be73920b9b0329bd83e22cbc` (`build.log`, ligne 78).
- Conteneur : `--network none --cap-drop all --security-opt no-new-privileges --read-only --tmpfs /tmp`, copie du paquet montée en écriture (`run1/`), `pkg/` intact (`lance_run.sh`). Machine chargée par une autre exécution (7 cœurs) pendant le run.

## Résultats

Exécution détachée (`lance_run.sh`, `run_total.log`, début 20:04:10Z, fin 20:45:47Z) : les trois commandes documentées vont à leur terme, **code 0** : application 9 s, application `--full-sample` 12 s, simulation 2 476 s (41 min ; le README annonce 30 à 90 min).

Comparaison (`compare.sh`, lignes d'appel en en-tête ; `compare.log`, comparateurs communs `bin/compare_csv.py`, `bin/compare_json.py`, `bin/compare_txt.py` avec `--rtol 1e-6 --atol 1e-9`, puis `cmp`) :

| Fichier livré | Comparateur | `cmp` |
|---|---|---|
| `outputs/simulation/final_table_simulation.csv` | identique | diffère |
| `outputs/application/final_table_application.csv` | identique | diffère |
| `outputs/application/final_table_application_fullsample.csv` | identique | diffère |
| `data/simulation/simulation_fixed_populations.csv` | identique | diffère |
| `data/simulation/simulation_fixed_populations_codebook.csv` | identique | identique |
| `data/application/intermediate_analysis_ready/selected_schools_drawS100.csv` | identique | identique |
| `outputs/simulation/simulation_run_metadata.json` | **diffère (1)** : `$.python_version` `'3.13.11' -> '3.13.18'` | diffère |
| `final_table_simulation.tex`, `final_table_application.tex`, `final_table_application_fullsample.tex`, `application_design_metadata_drawS100.txt` | identiques (0 ligne de représentation différente) | identiques |
| `outputs/simulation/simulation_results.pkl` | — | **diffère** |
| `outputs/simulation/simulation_run_metadata.pkl` | — | **diffère** |
| `data/simulation/simulation_fixed_populations.dta` | — | **diffère** |
| `data/application/intermediate_analysis_ready/selected_schools_drawS100.dta` | — | **diffère** |

Les quatre CSV dont `cmp` diffère le font par des derniers chiffres de flottants (`diff` dans `relit_binaires.log`, fin : par exemple `0.4216983135125018` livré, `0.421698313512502` régénéré) : sous le critère numérique (1e-6) ce sont des nombres égaux.

**Binaires relus** (`relit_binaires.sh`, `relit_binaires.py`, dans l'image du rapport, sans réseau, copies en lecture seule ; `relit_binaires.log`) :
- `simulation_run_metadata.pkl` : un seul objet diffère, `$['python_version']`, `'3.13.11' -> '3.13.18'` : changement de nature nommé d'avance, hors verdict.
- `selected_schools_drawS100.dta` : les DataFrames lus par `pandas.read_stata` sont identiques (`equals` exact, écart 0,0) ; seul l'horodatage d'en-tête diffère (`17 Jul 2026 18:35` livré, `26 Dec 2026 20:04` régénéré) : changement de nature nommé d'avance, hors verdict.
- `simulation_results.pkl` : **28 valeurs numériques diffèrent**, aucune autre différence d'objet ; toutes aux derniers chiffres, par exemple `$[(1, 0)]['ate_var']` `0.17782946761928828` → `0.1778294676192884`. Mesure complète des 28 (`bin/capture.sh rapports/zenodo-21712473/relit_binaires_complet.log 'cd ~/work/z21712473 && sh relit_binaires_complet.sh'` ; `relit_binaires_complet.py`, `relit_binaires_complet.sh`, `relit_binaires_complet.log`) : écart relatif maximal **2,025e-15** (`$[(1, 1)]['v_cs_direct_mean']`), écart absolu maximal **5,684e-14**, **0 valeur au-delà du critère** (rtol 1e-6, atol 1e-9).
- `simulation_fixed_populations.dta` : mêmes dimensions (80 000 × 7), colonnes non numériques égales, écart absolu maximal des colonnes numériques **3,98e-13** (valeurs de l'ordre de la dizaine à la centaine, soit de l'ordre de 1e-15 en relatif), en plus de l'horodatage d'en-tête.

Fichiers ajoutés par l'exécution : `simulation/__pycache__/functions.cpython-313.pyc` (liste `diff`, `compare.log`), non une sortie du paquet.

## Verdict

Sous le critère du contrat (6 ter), aucune valeur régénérée n'est au-delà de `--rtol 1e-6 --atol 1e-9` : CSV, JSON et textes identiques par les comparateurs communs (hors `python_version`) ; 28 valeurs de `simulation_results.pkl` à 2,0e-15 relatif au plus (0 au-delà du critère) ; `simulation_fixed_populations.dta` à 3,98e-13 absolu au plus (environ 1e-15 relatif) ; `selected_schools_drawS100.dta` égal (écart 0,0). **reproduit**. Ne sont pas des écarts : `python_version` (JSON et pickle de métadonnées), horodatages d'en-tête des deux `.dta`, derniers chiffres de flottants (environ 1e-15) dans les deux binaires.

## Historique

Première rédaction (auteur, 2026-12-26 21:00Z) : *divergent*/paquet, parce que `CRITERE.md` exigeait des binaires identiques à l'octet et que deux binaires différaient aux derniers chiffres. Raison de la correction : ce critère d'auteur était plus strict que le 6 ter ; le contrat s'applique (relecture du 2026-12-26, `RELECTURE.md`). La `NOTIFICATION.md` rédigée (`To: non établie`, jamais envoyée) est retirée du dossier.

## Hors verdict

`python_version` (JSON et pickle de métadonnées), horodatages d'en-tête des deux `.dta`, durées des journaux (`logs/*.log`, non comparés) : changements de nature, nommés d'avance.

## Limites

- Python 3.13.18 en conteneur Linux, non l'environnement de l'auteur (3.13.11, plateforme inconnue) ; les différences de derniers chiffres peuvent venir de la plateforme ou des bibliothèques numériques, non établi ici.
- Une seule exécution (run1) ; la stabilité d'une exécution à l'autre sur cette machine n'a pas été mesurée.
- Les tableaux et figures de l'article n'ont pas été lus ni comparés.
