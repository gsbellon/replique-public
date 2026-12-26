# Rapport zenodo-25577605 — état : publiable

Verdict : **divergent** — portée : **paquet**

Couverture : *régénération* — `code/reproduce.py` est exécuté tel que livré ; 19 des 20 fichiers de `data/` sont régénérés et comparés aux fichiers livrés (18 CSV et `checks.json` ; la dernière colonne de `table1_shi2020.csv` est recalculée par le script) ; `data/sweep_curves.json` n'est pas régénéré (voir Résultats). Les figures PNG sont hors verdict.

Critère de *reproduit* : `CRITERE.md`, commité avant toute exécution (commit d9abae2). Le paquet n'annonce aucune tolérance : défaut du contrat, `bin/compare_csv.py` et `bin/compare_json.py` avec `--rtol 1e-6 --atol 1e-9`, tout le reste (texte, structure, valeurs manquantes, fichiers livrés absents de la régénération) identique. Hors verdict, nommé avant l'exécution : `figures/Figure_*.png`. Rien d'autre n'est écarté.

## Paquet

- Zenodo 25577605, « Locked-in share of matrix swelling in fractured rock: scripts and figure data… », publié le 2026-12-23, type jeu de données, accès ouvert, CC BY 4.0, un créateur (`FICHE.md`). La fiche dit que l'article est « submitted to *Mechanics of Materials* » ; aucun DOI de revue ni identifiant lié (`fiche_zenodo.json`). Portée *article* non revendiquée : l'article n'est pas lu.
- Choix : trois requêtes consignées (`rapports/zenodo-recherche-20261223/` : collection EJ page 6, ECTJ page 4 — vide —, ES page 3) puis une recherche Zenodo (`req4_python.json`) n'ont pas fourni de paquet exécutable sous licence libre lié à un article paru ; dépôt récent, donc. Archives lues : `liste_17288377.log`, `liste_17167701.log` (Julia, de plusieurs heures, sorties livrées surtout des PDF), `liste_17187830.log` (Stata), `liste_25566239.log`, `liste_25577605.log`. Aucune lecture des noms d'auteurs dans ce choix.
- Langage : Python, données et solveur inclus, aucun accès réseau (le `grep` de réseau, de sous-processus et d'URL sur `reproduce.py` et `locked_share.py` ne trouve rien : `telechargement.log`, fin).

## Environnement

- sd-92569, podman sans root, `--network none`, sans capacité, racine en lecture seule, copie du paquet montée en écriture. Image `docker.io/library/python@sha256:1284ed9f6807edb3fb05db99bce501971395b964ea445bc6d19d4eb5712ffeb6` (Python 3.13.18, `build.log` ligne 62) ; numpy 2.5.0, scipy 1.18.0, matplotlib 3.11.0 (`requirements_pin.txt`, `build.log` lignes 62 à 75). Image archivée `~/images/zenodo-25577605.tar`, sha256 `8c7a99bba6c6047bd0836347f2c5dbec0e9acdc63a8706b3d60a735106e88e94`, identifiant d'image `527277794f73…` (`build.log`).
- Le `requirements.txt` du paquet ne donne que des minima (`numpy>=2.0`…) ; le README dit « Tested with Python 3.13, NumPy 2.5, SciPy 1.18, Matplotlib 3.11 » sans version de correctif. J'ai épinglé `.0` de chacune : ce choix est le mien et c'est une limite (ci-dessous).
- Archive téléchargée : MD5 `0a1e97afff9836709274b954ed48ce77`, identique à celui de la fiche (`telechargement.log` ligne 4 ; `fiche_zenodo.json`).

## Commandes

- Téléchargement et lecture : `telecharge_extrait.sh` (appel dans son en-tête ; code 1 du log = le `grep` final n'a rien trouvé, voulu).
- Construction : `lance_build.sh`, code 0, 23 s (`build.log`).
- Exécution : `lance_run.sh`, `python -B code/reproduce.py output`, deux copies (`run1`, verdict ; `run2`) : code 0 et 116 s, puis code 0 et 115 s (`run_total.log`).
- Comparaison : `scp bin/compare_csv.py bin/compare_json.py rapports/zenodo-25577605/compare.sh sd-92569:work/z25577605/` puis `bin/capture.sh rapports/zenodo-25577605/compare.log 'cd ~/work/z25577605 && sh compare.sh'` (code 0).
- Recherche du générateur de `sweep_curves.json` : `bin/capture.sh rapports/zenodo-25577605/grep_sweep_curves.log "cd ~/work/z25577605 && grep -rn -E 'sweep_curves|json.dump|ligament_net_traction' pkg/code pkg/README.md"` ; liste des sorties : `ls_output.log`.

## Résultats

1. **Exécution** : `reproduce.py` se termine par « done: output », code 0, dans les deux copies (`run_total.log` lignes 5 à 8 ; `ls_output.log`).
2. **CSV** : les 18 CSV régénérés sont « RESULTAT: identique (atol=1e-09, rtol=1e-06) » aux livrés, dans `run1` et `run2` (`compare.log`, lignes 10 à 85 et 115 à 190). `cmp` n'est identique à l'octet que pour `table1_shi2020.csv` ; les 17 autres diffèrent par des écarts de décimales sous le critère.
3. **`data/checks.json`** : une valeur est au-delà du critère. `ligament_net_traction_change` : livré 7,467768162173975·10⁻⁶, régénéré 5,22029301560099·10⁻⁶ (`compare.log` lignes 6 et 7, `run1` ; lignes 111 et 112, `run2`), écart absolu 2,25·10⁻⁶, relatif 30 % de la valeur livrée. Les neuf autres clés (`face_value`, `h_face_row_mean`, `h_cell_mean_FE`, `reciprocity_maxdiff`, `mesh_refinement_maxdiff`, `band_volume_fraction`, `perm_along_maxdiff_all_q`, `perm_along_maxdiff_q_gt_0p2`, `t50`) sont dans le critère. La clé écartée est une différence de deux champs de traction, de l'ordre de 10⁻⁶ en valeur absolue, qui est par construction sensible aux arrondis ; je ne l'ai pas tranché et ne l'écarte pas du verdict.
4. **`data/sweep_curves.json`** (371 252 octets, livré) : absent de la régénération. Aucune occurrence de `sweep_curves` dans `code/` ni dans le README, et le seul `json.dump` de `reproduce.py` écrit `checks.json` (`grep_sweep_curves.log` ; liste de `output/data` dans `ls_output.log`, 19 fichiers régénérés sur les 20 livrés). Sous le critère (tout fichier livré doit être retrouvé), c'est un écart : le README dit que `reproduce.py` « writes `data/` » mais ne cite pas ce fichier dans son tableau.
5. **Figures** (hors verdict) : neuf PNG, tous différents à l'octet des livrés dès l'octet 20 (`compare.log` lignes 91 à 108) ; non comparées sur le fond.
6. **Variation d'une exécution à l'autre** (hors verdict) : `run1` contre `run2`, tolérance nulle, les 19 fichiers régénérés sont identiques à l'octet (`compare.log` lignes 215 à 235 ; code 2 pour `sweep_curves.json` absent des deux).

Deux écarts au-delà du critère (une valeur de `checks.json`, un fichier livré non régénéré) : verdict **divergent**, portée **paquet**, couverture **régénération**. `divergent` décrit un écart mesuré ; il ne dit rien de la cause.

## Limites

- La portée est *paquet* : les nombres de l'article soumis ne sont pas lus ni comparés.
- Versions de correctif de numpy, scipy et matplotlib choisies par moi (`.0`) faute d'indication ; l'écart sur `ligament_net_traction_change` peut venir d'une autre version ou d'une autre plate-forme (les trois bibliothèques n'ont pas été variées). Cause non établie.
- Deux exécutions dans le même environnement : stabilité entre machines non mesurée.
- L'article n'étant pas paru (soumis), le paquet peut encore évoluer ; le verdict porte sur la version 25577605 du 2026-12-23.
