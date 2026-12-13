# Rapport zenodo-24498719 — état : publiable

Verdict : **divergent** — portée : **paquet** (les fichiers de résultats JSON fournis dans le dépôt de réplication sont régénérés par son code ; les nombres cités dans la publication liée ne sont pas comparés, art. 6 ter). Sous le critère du contrat (ci-dessous), 2 des 5 fichiers JSON régénérés diffèrent de la référence livrée, les 3 autres sont identiques à l'octet : `ijpas_r2.json` (17 différences) et `tracka_tables.json` (138 différences). Ce rapport décrit des écarts mesurés ; il n'en infère ni cause ni intention, et la cause n'est pas établie.

**Critère de « reproduit »** (art. 6 ter, écrit avant toute exécution : `CRITERE.md`, commit f758121) : le paquet n'annonce aucune tolérance numérique (le README parle de « 0 disagreements » et de figures « pixel-identical », sans seuil : `readme.log`) ; critère par défaut : chaque valeur numérique régénérée égale la livrée avec `--rtol 1e-6 --atol 1e-9` du comparateur commun (`bin/compare_json.py`), chaînes, clés, longueurs et valeurs manquantes identiques. Hors verdict, nommés avant l'exécution : la clé `date` et les deux clés `versions` (`champs_nature.log`) ; aucune des trois n'apparaît parmi les différences. Une clé `_meta.generated` (horodatage de génération, `'2026-11-08 19:39' -> '2026-11-25 20:54'`) apparaît parmi les différences de `ijpas_r2.json` : elle change par nature et n'avait pas été nommée ; elle est comptée dans le décompte brut ci-dessous et le verdict n'en dépend pas.

Couverture : *régénération* (5 fichiers de résultats livrés sont régénérés et comparés ; voir Limites pour ceux qui ne le sont pas).

## Paquet

- Zenodo 24498719, « Replication package: Does technical performance decline after a goal? … » (Jeong, Hongwon ; Center for Creative Convergence Education, Hanyang University ERICA ; ORCID 0009-0003-7908-7478), type logiciel, MIT pour le code et CC BY 4.0 pour le reste. La fiche lie par DOI l'article *International Journal of Performance Analysis in Sport*, 10.1080/24748668.2026.2769735 (`isSupplementTo`) : non lu ici (portée *paquet*). Fiche : `fiche_zenodo.json` ; README : `readme.log`.
- Téléchargement et somme de l'archive : `telechargement.log`. Données : dérivées, incluses dans l'archive ; le brut StatsBomb n'est pas redistribué.

## Environnement reconstruit

- Hôte : sd-92569, podman sans root. Image `localhost/replab-ijpas`, `Containerfile` versionné : base `python:3.13-slim` par empreinte `sha256:e123d49d13f666b842ae2b925bf30703910481c67c89edc0a6b42e09d2b2168d` (`image_base.log`, `build.log` l. 4) ; versions exactes du `requirements.txt` du paquet : numpy 2.5.3, pandas 3.0.5, scipy 1.18.1, statsmodels 0.15.0, glum 3.4.1, pyarrow 26.0.1, matplotlib 3.11.2 ; versions résolues relevées dans `build.log` (l. 182 et 195).
- Image archivée : `~/images/zenodo-24498719.tar` sur sd-92569, sha256 `f6c49d09a3ccf9a7b6b319a933955d0fc2fc52c6ff43a8d445faee27abd36013` (`image_sha.log` : `bash bin/capture.sh rapports/zenodo-24498719/image_sha.log 'sha256sum ~/images/zenodo-24498719.tar; …'`) ; identifiant d'image 7037f4ad725a….
- Exécution : `--network none --cap-drop all --security-opt no-new-privileges --read-only --tmpfs /tmp`, deux fils (`OPENBLAS_NUM_THREADS=2`, le README dit « two cores »), copie de travail seule en écriture (`lance_run.sh`, ligne d'appel dans son en-tête).

## Commandes d'exécution

Commandes documentées du README, variante (b) « Every estimate from the derived data », après les copies de fichiers préalables du README, lancées détachées à 20:06:13Z le 2026-11-25 (`lance_run.sh`, journal `run_total.log`, relevé par `bash bin/capture.sh rapports/zenodo-24498719/run.log 'cat ~/work/z24498719/run_total.log'`), deux copies du paquet en parallèle :

- runA : `python3 -m analysis.momentum.run_ijpas_r2 all` (code 0, 2 853 s) ; `… run_ijpas_r2 clipgrid indpooled` (code 0, 248 s) ; `… r2_crosscheck` (code 0, 24 s ; sortie « ✓ all agree: True »).
- runB : `… r1_passes analyse` (code 0, 137 s) ; `… r1_heldout analyse` (code 0, 102 s) ; `… run_tracka_tables` (code 0, 395 s ; avertissements `SingularMatrixWarning` et `ConvergenceWarning` de statsmodels dans la sortie) ; `python3 -m pytest tests` (code 0, « 3 passed », contrôle interne).

## Résultats

Référence = fichiers du paquet tel que livré (`pkg/…/results/`, intact) ; obtenu = `runA/docs`, `runB/docs`. Comparaison : `bin/compare_json.py --rtol 1e-6 --atol 1e-9 --max-detail 0`, un fichier par paire, par
```
scp bin/compare_json.py rapports/zenodo-24498719/compare.sh sd-92569:work/z24498719/
bash bin/capture.sh rapports/zenodo-24498719/compare.log 'cd ~/work/z24498719 && bash compare.sh'
bash bin/capture.sh rapports/zenodo-24498719/cmp_ijpas_r2.txt 'cat ~/work/z24498719/cmp/ijpas_r2.txt'
bash bin/capture.sh rapports/zenodo-24498719/cmp_tracka_tables.txt 'cat ~/work/z24498719/cmp/tracka_tables.txt'
```

| Fichier | Résultat sous le critère | SHA-256 livré → régénéré (`compare.log`) |
|---|---|---|
| `R1/ijpas_r2_crosscheck.json` | identique | f1a67c91… = f1a67c91… (octet par octet) |
| `R1/ijpas_r2_passes.json` | identique | 52a32451… = 52a32451… |
| `R1/ijpas_r2_heldout.json` | identique | 4410ad1c… = 4410ad1c… |
| `R2/ijpas_r2.json` | **diffère (17)** | ac388dab… → cf103a1f… |
| `R2/tracka_tables.json` | **diffère (138)** | a8369699… → 861bf257… |

Les sommes livrées de ces cinq fichiers concordent avec la liste de hachages que donne le README (`readme.log`, l. 220-234 : `ac388dab6a207251`, `f1a67c91c235233e`, `4410ad1c4fa67aa4`, `52a324518b8e7ae0`, `a8369699f14d4044`).

**`ijpas_r2.json` — 17 différences** (`cmp_ijpas_r2.txt`) :
- 4 clés présentes dans la référence et absentes de la sortie : `score|variant|v2_own`, `concede|variant|v2_own`, `score|variant|v2_cont`, `concede|variant|v2_cont`. Le README dit que ces deux variantes d'adaptateur s'ajoutent par des commandes séparées (`run_ijpas_r2 variant v2_own <dir>`, qui exigent des fenêtres ré-ingérées depuis les événements bruts, `readme.log` l. 125-128, variante (c)) : elles n'ont pas été exécutées ici (pas de réseau), la commande « all » de la variante (b) ne les produit donc pas. C'est une limite du protocole d'exécution, comptée comme écart parce que la référence les contient.
- 1 horodatage (`_meta.generated`, voir plus haut).
- 12 différences : 2 dans `score|depend.crossed_unit_level` et 10 dans `concede|depend.lmm_team_unit` (modèle mixte). `score|depend.crossed_unit_level.p` 0,02818159632063425 → 0,028184644601385877 (relatif 1,1·10⁻⁴) ; `var_components.team` 0,01748 → 0,01749 ; `concede|depend.lmm_team_unit` : `params.Intercept` 0,0012 → 0,0016, `params.event` −0,1017 → −0,1019, `se.Intercept` 0,0045 → 0,004, `p.Intercept` 0,7896 → 0,6930, `llf` −25912,98 → −25786,4, `var_components.unit` 0,00591 → 0,0, `group_var` 4·10⁻⁵ → 0,0, `resid_var` 0,39276 → 0,39434, et deux champs non numériques : `method` `'lbfgs'` → `'powell'` et `boundary_variance` `False` → `True`. Autrement dit, pour ce seul modèle, l'optimiseur retenu et l'indicateur de variance à la frontière diffèrent de ceux de la référence.
- Les autres nombres de `ijpas_r2.json` (en particulier les estimations des tableaux principaux, repérées par les clés `score|…` et `concede|…` hors celles ci-dessus) sont dans le critère : aucune autre différence n'est listée.

**`tracka_tables.json` — 138 différences** (`cmp_tracka_tables.txt`) : aucune de structure, toutes numériques. Par blocs :
- `competitions` (20 différences) : les effectifs d'événements baissent dans les dix compétitions, par exemple Premier League `events_score` 419 → 350, `events_concede` 420 → 350 ; La Liga 410 → 358 ; FA Women's Super League 560 → 522 ; African Cup of Nations 56 → 53, 57 → 53. Le README dit que seule cette partie (`competitions`) de `tracka_tables.json` est utilisée dans l'article (`readme.log` l. 88, « Only the `competitions` part … is used in the article »).
- `metric_d` (69 différences) : estimations, bornes d'intervalle et effectifs (4ᵉ élément de chaque liste) ; les effectifs passent par exemple de 2 949 à 2 293 (`score|post15|short_pass_acc[3]`) ; les estimations bougent de quelques 10⁻³ à quelques 10⁻² (par exemple `concede|post10|miscontrol_rate[0]` −0,097 → −0,045).
- `raw_sp` (34 différences) : par exemple `score|post5[1]` 0,08 → −0,52 ; `concede|post10[0]` 0,06 → −0,13 ; effectifs 3 016 → 2 340.
- `lmm` (15 différences) : par exemple `score|post5[2]` 0,9137 → 0,6168 ; `concede|post10[2]` 4,34·10⁻¹¹ → 2,26·10⁻⁴ ; `concede|post15[2]` 4,36·10⁻¹⁰ → 4,35·10⁻⁶.
- Le journal d'exécution montre, pour cette étape, des avertissements de matrice de covariance singulière et de Hessienne non définie positive (`run.log`, l. 48-53) ; le paquet les émet lui-même, ils ne sont pas interprétés ici.

Décomptes : `compare.log` (17 et 138 « différences » d'après la dernière ligne de chaque `cmp_*.txt`) ; la répartition par blocs ci-dessus se lit ligne à ligne dans `cmp_tracka_tables.txt` (lignes 4-23, 24-92, 93-126, 127-141 du fichier, hors en-tête de capture, pour `competitions`, `metric_d`, `raw_sp`, `lmm`).

## Écarts et limites

- Une seule réexécution, une seule machine, deux fils ; le README prévoit « about 3 h on two cores » et la graine est annoncée fixée (« Random seeds are fixed in the scripts »). La cause des écarts (version de bibliothèque, nombre de fils, ordre des opérations, jeu de données d'entrée de `run_tracka_tables`, non-convergence d'un optimiseur) n'est pas établie.
- Non exécutés, donc non comparés : la variante (c) (télécharge les événements bruts StatsBomb ; pas de réseau) : `ijpas_r1_goals.json`, `ijpas_r2_timecourse.json`, `ijpas_r2_kickoff.json` ; la variante (a) (figures). Les autres fichiers livrés dans `results/` ne sont pas régénérés par la variante (b) exécutée et ne sont pas comparés.
- Les nombres de l'article ne sont pas lus : la portée est *paquet*. On ne dit donc rien de la concordance de l'article avec ses propres fichiers de résultats.
- Les trois fichiers identiques ne prouvent que ces trois-là ; `r2_crosscheck` et `pytest` sont des contrôles internes du paquet.

Toutes les commandes documentées de la variante (b) se sont terminées avec le code 0 : aucune correction n'a été nécessaire, il n'y a pas de section « Hors paquet ».
