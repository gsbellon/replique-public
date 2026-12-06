# Rapport zenodo-19182002 — état : publiable

Verdict : **reproduit** — portée : **paquet**

Couverture : *régénération* — les seize CSV de `Output/` produits par `Main.sh` (huit `Total-w_*.csv`, quatre `<loi>-REP=1000000.csv`, quatre `…-Power.csv`) et `Table1.csv` sont régénérés par une exécution complète de `Main.sh` (exécution A) et comparés aux CSV livrés ; `Table1.csv` l'est aussi à partir des CSV livrés (exécution B). Les cinq PDF de `Output-Fig/` et `Figure1S.pdf` sont hors verdict ; `TableS1.csv`, `TableS2.csv` et `Figure1S.pdf` n'ont pas de référence livrée.

Critère de *reproduit* : `CRITERE.md`, commité avant toute exécution (commit b4fb98b). Critère par défaut du contrat (6 ter) : `--rtol 1e-6 --atol 1e-9` ; le paquet n'annonce aucune tolérance. Les écarts entre `Output-Win/` et `Output/` livrés ne sont pas utilisés comme tolérance. Hors verdict, nommés avant la comparaison : les PDF, le bloc `R.version` de `NumIllustration.log`. Rien d'autre n'est écarté.

## Paquet

- Zenodo 19182002, « Replication Package for: "A Finite Sample Augmented LR Test for Mediation" », publié le 2026-03-23, type logiciel, accès ouvert, CC BY 4.0, collection `ectj-replication-repository`, deux créateurs (`fiche_zenodo.json`). La fiche cite l'article (*The Econometrics Journal*) sans DOI de revue : l'article n'est pas lu, portée *article* non revendiquée.
- Choix : trois requêtes consignées (pages 2 de `ej-replication-repository`, `ectj-replication-repository`, `restud-replication`, `rapports/zenodo-recherche-20261205/`) : aucune fiche ne lie un article par un DOI de revue ; dépôt récent, donc. Aucune lecture des noms d'auteurs dans ce choix.
- Sorties de référence livrées : `Output/` (huit `Total-w_*.csv`, huit CSV de simulation, `Table1.csv`, `NumIllustration.log`), `Output-Fig/` (cinq PDF), et `Output-Win/` (résultats Windows de `Main.sh`).

## Environnement

- sd-92569, podman sans root, sans réseau, sans capacité, racine en lecture seule. Image Julia : `docker.io/library/julia@sha256:8877544d9f298e969cf9938ecadba3f1f7486c426d24a45efa2c8ddc7b93809d` (Julia 1.12.5, comme le README), dépendances du `Manifest.toml` livré ; image R : `docker.io/library/r-base@sha256:fe0a52868f4f0eef7808fd8ea226368c556a6af1357867dec355682e279b716b` (R 4.5.2 comme le README). Images archivées sur l'exécuteur : `~/images/zenodo-19182002.tar` sha256 `975a34c001213c44cd31760954aa450ef4093236fd7de785e5d6927410d943fc`, `~/images/zenodo-19182002-r.tar` sha256 `8effbecd68661b438071886c8086a55d3c6db0c2a7006da0f885b5984b402dbf` (`build.log`).

## Commandes

- Exécution A : `lance_A.sh` (appel dans l'en-tête du script), lancée détachée le 2026-12-05 à 20:08:35Z, finie le 2026-12-06 à 00:50:18Z (`run_A_total.log` : seize programmes de `Main.sh` à code 0, durées de 31 s à 9 639 s, puis Figure3 à 7, Table1, Figure1S, TableS1andS2 et le script R, tous à code 0). Les programmes de `Main.sh` ont été lancés sept à la fois, un fil Julia chacun, au lieu des six lots `Main-a`…`Main-f` du paquet : ordonnancement seul, aucune modification de code.
- Exécution B : `lance_B.sh`, tout à code 0 en 3 minutes (`run_B_total.log`).
- Comparaison : `scp bin/compare_csv.py rapports/zenodo-19182002/compare.sh sd-92569:work/z19182002/` puis `bin/capture.sh rapports/zenodo-19182002/compare.log 'cd ~/work/z19182002 && sh compare.sh'` ; `NumIllustration.log` : `scp rapports/zenodo-19182002/numillu.sh sd-92569:work/z19182002/` puis `bin/capture.sh rapports/zenodo-19182002/numillu.log 'cd ~/work/z19182002 && sh numillu.sh'`.

## Résultats

1. **Seize CSV de `Main.sh` et `Table1.csv`, exécution A** : `bin/compare_csv.py --rtol 1e-6 --atol 1e-9` (avec `--sans-entete` pour les huit `Total-w_*.csv`, qui n'ont pas de ligne d'en-tête : leur première ligne est comparée comme les autres) : « RESULTAT: identique » pour chacun des seize fichiers (`compare.log`, section 1). Aucun écart au-delà du critère.
2. **`Table1.csv`, exécution B** : « RESULTAT: identique » (`compare.log`, section 2).
3. **`NumIllustration.log`** : `cmp` brut : différent (octet 44, ligne 1), pour A et B (`compare.log`, section 4). Cause : le bloc `R.version` (plate-forme `x86_64-w64-mingw32` contre `x86_64-pc-linux-gnu`, ligne `crt ucrt`, `version.string`), hors verdict. Après retrait de ce bloc, le corps (57 lignes) diffère encore à `cmp` à cause des fins de ligne : 57 octets CR dans le livré, 0 dans le régénéré ; après suppression des seuls CR (`tr -d '\r'`), `cmp` : identique pour A et pour B (`numillu.log`). Aucune autre différence : ni valeur, ni texte.
4. **Information : `Output-Win/` contre `Output/` livrés** (deux plates-formes du livré lui-même, aucun rôle dans le verdict) : les huit CSV de simulation sont identiques sous le critère ; les `Total-w_df1=…` (colonne 4) diffèrent pour 2 à 37 lignes par fichier, d'environ 6e-6 à 1,3e-4 en valeur absolue (lecture des lignes de `compare.log`) (par exemple `4.849908638000486` contre `4.849902343749999`) (`compare.log`, section 3). Le régénéré sous Linux est identique à `Output/` (point 1), pas à `Output-Win/`.
5. **Sans référence livrée, hors verdict** : `TableS1.csv` et `TableS2.csv` sont identiques entre A et B (sha256 `25d6eee4…`, `c0955826…`) ; PDF : sha256 différents du livré (cinq figures) et entre A et B (`compare.log`, section 5), non comparés visuellement.

Aucune valeur au-delà du critère : verdict **reproduit**, portée **paquet**.

## Limites

- Les PDF ne sont pas comparés. `TableS1.csv`, `TableS2.csv` et `Figure1S.pdf` n'ont pas de référence livrée.
- La comparaison du corps de `NumIllustration.log` suppose que le bloc `R.version` est exactement les lignes 1 à « nickname » ; le bloc est nommé hors verdict dans `CRITERE.md`, avant l'exécution. Les fins de ligne CRLF du livré sont une différence de format, pas de valeur (décompte ci-dessus).
- Les écarts de point 4 montrent que le livré lui-même n'est pas reproductible à 1e-6 d'une plate-forme à l'autre pour les `Total-w_*` ; sous Linux dans cet environnement, ils sont retrouvés à 1e-6 près.
- Une seule exécution complète de A : la stabilité d'une exécution à l'autre n'est pas mesurée.
