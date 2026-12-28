# Rapport zenodo-25642455 — état : publiable

Verdict : **reproduit** — portée : **paquet**

Couverture : *régénération* — `code/reproduce.py` est exécuté tel que livré ; les 19 fichiers de `data/` (18 CSV et `checks.json`) sont régénérés et comparés aux fichiers livrés. Les figures PNG sont hors verdict.

Ce rapport fait suite à la publication par l'auteur de cette version (v2) d'un paquet déjà réexécuté (rapport 25577605, publié, non modifié) ; décision de la tâche n° 1 de la revue n° 9. Il ne reprend pas les constats de ce rapport.

Critère de *reproduit* : `CRITERE.md`, commité avant toute exécution (commit e000b01). Tolérance annoncée par le paquet (README, « What to expect on re-running ») : CSV à 10⁻⁶ relatif, soit le défaut du contrat (`bin/compare_csv.py --rtol 1e-6 --atol 1e-9`) ; `checks.json` : défaut du contrat (`bin/compare_json.py --rtol 1e-6 --atol 1e-9`) sauf trois contrôles d'arrondi (`h_cell_mean_FE`, `reciprocity_maxdiff`, `ligament_net_traction_change`) que le README dit n'être utilisés que par leurs bornes (5·10⁻⁵, 10⁻¹², 10⁻⁵) : pour ces trois seules entrées, la valeur régénérée doit être sous la borne. Hors verdict, nommé avant l'exécution : `figures/Figure_*.png`. Rien d'autre n'est écarté.

## Paquet

- Zenodo 25642455 (`FICHE.md`, `fiche_zenodo.json`), type jeu de données, trois créateurs. La fiche et le README disent l'article « Submitted to *SPE Journal* » ; aucun DOI de revue. Portée *article* non revendiquée : l'article n'est pas lu.
- Langage : Python, données et solveur inclus, aucun accès réseau (le `grep` de réseau, de sous-processus et d'URL sur `code/` : code 1, aucune occurrence, `telechargement.log`, fin).
- Archive téléchargée : MD5 `e3c75fa03dc5a32bcf628cba59039521`, celui de la fiche (`telechargement.log` ligne 4 ; `fiche_zenodo.json`).

## Environnement

- sd-92569, podman sans root, `--network none`, `--cap-drop all`, racine en lecture seule, copie du paquet montée en écriture. Image de base `docker.io/library/python@sha256:1284ed9f6807edb3fb05db99bce501971395b964ea445bc6d19d4eb5712ffeb6` (Python 3.13.18) ; numpy 2.5.3, scipy 1.18.1, matplotlib 3.11.2, exactement les versions du `requirements.txt` livré (`requirements_pin.txt`) ; versions résolues dans `build.log` (`pip freeze`).
- Image archivée `~/images/zenodo-25642455.tar`, sha256 `4a51614498a10c2c44eb9e5789087fd43d9c1db8a953d9ebabbc258f28e7952c`, identifiant d'image `25e1bb15bc5e…` (`build.log`).

## Commandes

- Téléchargement et lecture : `telecharge_extrait.sh` (appel dans son en-tête ; code 1 du log = le `grep` final n'a rien trouvé, voulu).
- Construction : `lance_build.sh`, code 0, 43 s (`build.log`).
- Exécution : `lance_run.sh` (détaché), `python -B code/reproduce.py output`, deux copies (`run1`, verdict ; `run2`) : code 0 et 473 s, puis code 0 et 470 s (`run_total.log`).
- Comparaison : `scp bin/compare_csv.py bin/compare_json.py rapports/zenodo-25642455/compare.sh sd-92569:work/z25642455/` puis `bin/capture.sh rapports/zenodo-25642455/compare.log 'cd ~/work/z25642455 && sh compare.sh'` (code 0).

## Résultats

1. **Exécution** : `reproduce.py` se termine par le code 0 dans les deux copies (`run_total.log`).
2. **CSV** : les 18 CSV régénérés sont « RESULTAT: identique (atol=1e-09, rtol=1e-06) » aux livrés, dans `run1` (`compare.log` lignes 10 à 80) et `run2` (lignes 115 à 185). `cmp` n'est identique à l'octet que pour `table1_shi2020.csv` ; les 17 autres diffèrent par des écarts de décimales sous le critère.
3. **`data/checks.json`** : une seule entrée diffère sous le défaut du contrat, `ligament_net_traction_change` (livré 7,467768162173975·10⁻⁶, régénéré 5,22029301560099·10⁻⁶, `compare.log` lignes 6 et 7 ; lignes 111 et 112 pour `run2`). C'est l'un des trois contrôles d'arrondi du critère, jugé contre sa borne. Les trois contrôles, régénérés (`run1`, identiques dans `run2` ; `compare.log` lignes 84 à 89 et 189 à 194) :
   - `h_cell_mean_FE` : 4,27·10⁻¹⁴ (livré 4,92·10⁻¹⁴), borne 5·10⁻⁵ : sous la borne ;
   - `reciprocity_maxdiff` : 2,20·10⁻¹³ (livré 1,05·10⁻¹³), borne 10⁻¹² : sous la borne ;
   - `ligament_net_traction_change` : 5,22·10⁻⁶ (livré 7,47·10⁻⁶), borne 10⁻⁵ : sous la borne. Le README annonce cette valeur (5,2·10⁻⁶) pour numpy 2.5.0 et scipy 1.18.0.
   Les autres entrées de `checks.json` sont identiques sous le critère par défaut.
4. **Liste des fichiers** : les fichiers de `data/` et de `figures/` régénérés sont exactement ceux livrés, `diff` des listes code 0 (`compare.log` lignes 82 et 187). Le fichier `sweep_curves.json`, livré dans la version précédente et non régénérable, n'est plus dans le paquet.
5. **Figures** (hors verdict) : neuf PNG, tous différents à l'octet des livrés dès l'octet 20 (`compare.log` lignes 91 à 108) ; le README dit qu'elles ne sont pas attendues identiques ; non comparées sur le fond.
6. **Variation d'une exécution à l'autre** (hors verdict) : `run1` contre `run2`, tolérance nulle, les 19 fichiers de `data/` sont identiques à l'octet (`compare.log` lignes 215 à 233).

Tous les CSV et toutes les entrées de `checks.json` hors les trois contrôles d'arrondi sont identiques sous le critère, et les trois contrôles sont sous leur borne : verdict **reproduit**, portée **paquet**, couverture **régénération**.

## Limites

- La portée est *paquet* : les nombres de l'article soumis ne sont pas lus ni comparés.
- Deux exécutions dans le même environnement : stabilité entre machines non mesurée.
- Les trois contrôles d'arrondi sont jugés contre leurs bornes annoncées, non contre les valeurs livrées (critère écrit d'avance) ; leur valeur régénérée diffère de la livrée.
- L'article n'étant pas paru, le paquet peut encore évoluer ; le verdict porte sur la version 25642455.
