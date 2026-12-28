# Rapport zenodo-25165100 — état : publiable

Verdict : **divergent** — portée : **paquet**

Les scripts du paquet, exécutés dans un conteneur sans réseau sur Python 3.14.2 avec les versions du README, régénèrent 24 fichiers de résultats sur 25 comparés à l'identique, au critère écrit avant exécution (`CRITERE.md`) ; le 25ᵉ, `results/main_estimates_v1.csv`, comporte trois valeurs hors critère, d'un écart relatif de 1,1·10⁻⁶ à 9,8·10⁻⁶ (écart absolu de 1,1·10⁻⁸ à 4,2·10⁻⁸). Un seul écart au-delà du critère fait un *divergent*.

Couverture : *régénération* (partielle) : les sorties de `main_estimates_v1.csv` et `event_study_v1.csv` sont régénérées depuis les données d'entrée ; les sorties de l'échantillon élargi pour quatre modes (`main`, `event`, `wild`, `split`) aussi ; 15 scripts de nombres relisent des intermédiaires livrés (non régénérés). Les modes bootstrap, placebo, `levels` et `split_placebo`, et l'extraction de données, ne sont pas régénérés (décidé d'avance).

## Critère (écrit avant toute exécution : `CRITERE.md`, commit 68dd2e2)

Critère par défaut du 6 ter : valeur régénérée égale à la valeur livrée à 1e-6 en valeur relative, 1e-9 en valeur absolue près de zéro ; commande : `python3 -I compare_csv.py --rtol 1e-6 --atol 1e-9` (CSV), `compare_json.py` avec les mêmes tolérances (JSON), `cmp` pour le reste. Le paquet n'annonce aucune tolérance. Le critère n'a pas été modifié après l'exécution. Les PNG ne se comparent pas (6 ter) : hors verdict.

## Paquet

- Zenodo 25165100, « Replication package: Programming practice around national-team matches (Codeforces, 2010-2025) », publié le 2026-12-13, type logiciel, accès ouvert, CC-BY-4.0, un fichier `national_team_matches_codeforces_practice_v1.4.3.zip` (4 959 798 octets, MD5 `180658dd70b9afeda60f07df11dac006` vérifié : `telechargement.log`). Fiche : `fiche_zenodo.json`.
- Le README cite un manuscrit (« manuscript, 2026 ») ; la fiche ne cite aucun article paru par DOI de revue. Portée *paquet* seulement ; l'article n'est pas lu.
- Le paquet ne livre aucun fichier de dépendances ; les versions sont celles du README (Python 3.14.2, NumPy 2.5.2, SciPy 1.18.0, pandas 3.0.5, Matplotlib 3.11.1, psutil 7.2.2). Le README dit que ses versions finales ont tourné sous Windows ; les premières exécutions, sous un conteneur Linux.

## Environnement

- sd-92569, podman sans root. Image `replab-25165100` (`Containerfile`, `lance_build.sh`, `build.log`) : base `python:3.14.2-slim-bookworm` par l'empreinte `sha256:34bb71a7de6dbecc839d8d6f8aaff8c4bf67ce01634764eaf929cb64d3ae315e` (`image_base.log`), versions résolues relevées dans `build.log` (numpy 2.5.2, scipy 1.18.0, pandas 3.0.5, matplotlib 3.11.1, psutil 7.2.2, python-dateutil 4.0.0, pillow 13.0.0…). Image archivée `~/images/zenodo-25165100.tar`, sha256 `02577e21ff54f1d8ea81ca216bfc79be93f4b4c81f6c700ba7004ca2b62029de`, identifiant d'image `ff2a0418795a86fb2d02d2be636e1e89866c0988d8f1cf6c01a7d8d165d81c3f`.
- Exécution : `--network none --cap-drop all --security-opt no-new-privileges --read-only --tmpfs /tmp`, copie propre du paquet (`run/`), `pkg/` intact, 8 cœurs (`run_total.log` l. 5) ; lancement `bash bin/lance_detache.sh work/z25165100 lance_run.sh run_total.log` ; étapes dans `run_in.sh`. Conteneur : code 0, 405 s.

## Résultats

Toutes les étapes de `run_total.log` ont rendu le code 0. Comparaison : `compare.sh` (lancé en fin de `lance_run.sh`) ; sortie : `compare.log` (relevé par `bin/capture.sh`).

- **Identiques** au critère (24 fichiers ; décompte : `decompte.log`, `grep -c "RESULTAT: identique" compare.log` sur l'exécuteur → 24 ; un fichier différent : `decompte_differe.log` → 1 ; soit 25 comparés, hors les deux PNG « sans homologue livré ») : `results/event_study_v1.csv` ; `results/expansion/ext_v1/{main_estimates,event_study,wild,split}.csv`, `levels_point.json` ; `results/expansion/numbers_ext.json` ; `results/ext1210/{numbers_ext1210,robust_summary}.json` ; `results/eb_v7_1/{distributions.csv,numbers_v7.json,robust_summary_v7.json}` ; `results/fresh_close/{holm6_fresh1209_r4,numbers_close,numbers_fresh1209,support_fresh1209,ties_fresh1209_r2}.json` ; `results/fresh_r1/numbers_v2.json`, `fresh_r2/{checks_v1,numbers_r2}.json`, `fresh_r3/numbers_r3.json`, `fresh_r4/numbers_r4.json`, `fresh_r5/numbers_r5_text.json`, `fresh_r6/numbers_r6.json`. Ces 24 fichiers sont identiques à `rtol 1e-6`, `atol 1e-9` ; aucune différence n'est sortie.
- **Différent** : `results/main_estimates_v1.csv` (commande : `python3 -I compare_csv.py --rtol 1e-6 --atol 1e-9 <livré> <régénéré>`, `main_diff.log`, code 1, « differe (3) ») :

| Ligne (colonne) | Spécification | Livré | Régénéré | Écart absolu | Écart relatif |
|---|---|---|---|---|---|
| 5 (`deltaC`) | `drop_India` | -0.010100959844467267 | -0.010100971012486248 | 1,1·10⁻⁸ | 1,1·10⁻⁶ |
| 13 (`flex_post72_b`) | `exploratory_outcome_OK_submissions` | -0.009053571065574324 | -0.009053546558466616 | 2,5·10⁻⁸ | 2,7·10⁻⁶ |
| 14 (`flex_post72_b`) | `exploratory_outcome_rated_problem_rating_sum` | -0.004283598999763756 | -0.004283641029235606 | 4,2·10⁻⁸ | 9,8·10⁻⁶ |

(Les écarts sont calculés d'après les valeurs affichées par le comparateur, `main_diff.log` ; toutes les autres valeurs de ce fichier sont identiques au critère.)

- **Hors verdict, nommés** : (i) les deux PNG écrits par `fig_event_study_EB_v7_1.py` (`results/figures/*_EB_v7_1.png`) n'ont pas d'homologue de même nom dans le paquet ; comparés par `cmp` aux deux PNG livrés (`results/fig1_event_study.png`, `results/figA1_event_study_initial.png`) : différents (premier octet différent : 137 ; tailles 103 754 → 118 299 et 106 000 → 120 593 octets ; `png.sh`, `png.log`). Les images ne se comparent pas (6 ter). (ii) Les journaux d'exécution des scripts ne sont pas comparés (aucun n'a été écrit dans un fichier livré comparé).
- Le contrôle interne du paquet `eb71_verify.py tables.md` rend le code 0 (« II 49 point and percentile triples OK », « IV 33… OK », « VIII 16 rows OK », « IX OK » ; `run_total.log`) : il compare les tableaux livrés aux résultats livrés, il ne régénère rien.

## Ce que ce rapport ne dit pas

- La cause des trois écarts n'est pas établie. Ils sont tous du même ordre (10⁻⁸ en valeur absolue sur des coefficients de l'ordre de 10⁻²) ; le README annonce que les exécutions finales ont eu lieu sous Windows, avec des bibliothèques numériques éventuellement différentes de celles de cette image Linux : **non testé** (aucune autre plateforme ni aucune autre version de NumPy/SciPy n'a été essayée, ni une seconde exécution pour mesurer la reproductibilité d'une exécution à l'autre).
- Les écarts ne portent que sur trois valeurs sur 13 lignes de `main_estimates_v1.csv` ; aucune autre sortie régénérée ne diffère. Si de tels écarts changent une conclusion de l'article : non examiné, l'article n'est pas lu.
- Non régénérés : tous les tirages bootstrap, placebo, `levels` et `split_placebo` (milliers de tirages), `expansion_pull_v1.py` (API Codeforces), `build_cricket_results_v1.py` (export ESPN non redistribué), Tables V à VIII hors le contrôle interne, `results/fresh_r5/table2_boot_*.csv`, `results/fresh_close/table2_additive_*.csv`. Les 15 scripts de nombres relisent des intermédiaires livrés : leur identité aux fichiers livrés montre que le code retrouve les nombres à partir de ces intermédiaires, non qu'il régénère les intermédiaires.
- Les tableaux de l'article (manuscrit) ne sont pas lus.

## Historique

Rapport créé le 2026-12-13 ; aucun verdict antérieur. Correction du 2026-12-13 (suite à `RELECTURE.md`) : le décompte « 25 sur 26 » était faux ; `compare.log` donne 24 fichiers identiques et 1 différent (25 comparés) ; le verdict n'en change pas.
