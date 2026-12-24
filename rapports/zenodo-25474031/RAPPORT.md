# Rapport zenodo-25474031 — état : publiable

Verdict : **divergent** — portée : **paquet**

`python code/run_all.py`, tel que livré, exécuté dans un conteneur sans réseau (Python 3.12.16, versions exactes du `requirements.txt` livré), se termine par le code 0 (deux fois) et régénère les 7 CSV et le JSON de résultats que le paquet livre. Les 7 CSV (`panel.csv`, `regions.csv`, `descriptives.csv`, `sigma.csv`, `club_atlas.csv`, `club_hdi_2014_2024_all514.csv`, `robustness.csv`) sont identiques aux fichiers livrés aux tolérances du critère (`--rtol 1e-6 --atol 1e-9`). `results/results.json` ne l'est pas : 96 valeurs numériques régénérées dépassent le critère, dans cinq ensembles de résultats (modèles logit ordonnés : `ologit`, `ologit_dec`, `ologit_dec_lin`, `no_papua_pos`, `no_jakarta`) ; le plus grand écart relatif est 9,5·10⁻⁴ (`ologit_dec_lin.p[14]` : 0,001051 livré, 0,001052 régénéré), le plus grand écart absolu 6,8·10⁻⁴ (`ologit_dec_lin.cuts[10]` : 348,2409 contre 348,2402, relatif 2,0·10⁻⁶). Un seul écart suffit à faire un *divergent*.

Couverture : *régénération* : les sorties livrées (CSV et JSON) sont régénérées par la commande documentée et comparées ; les figures (images) ne sont pas comparées.

## Critère (écrit avant toute exécution : `CRITERE.md`, commit 28f3506)

Défaut du 6 ter : CSV par `bin/compare_csv.py --rtol 1e-6 --atol 1e-9`, JSON par `bin/compare_json.py --rtol 1e-6 --atol 1e-9`, un appel par fichier ; le reste (texte, structure, valeurs manquantes) identique. Le README annonce que « the results are deterministic » mais aucune tolérance numérique : le défaut s'applique. Figures (PNG, TIFF), `Club_Atlas.xlsx`, `analysis_plan.md` et `data/raw/` hors verdict, nommés. Le critère n'a pas été modifié après l'exécution.

## Paquet

- Zenodo 25474031, « Replication code for "Narrowing but not merging" : Phillips–Sul club convergence of Indonesian regency and city human development (Python) », publié le 2026-12-21, logiciel, accès ouvert, CC-BY-4.0, un fichier `Nuril_2026_convergence_clubs_replication_package_v1.0.zip` (5 529 888 octets, MD5 `dc571943ff9c306c70f26ef9ad30386e` vérifié contre la fiche : `telechargement.log`, `fiche_zenodo.json`). La fiche lie un préprint Zenodo (`isSupplementTo`) et un jeu de données Zenodo ; aucun article paru par un DOI de revue : portée *paquet* seulement, l'article n'est pas lu.
- README (`telechargement.log`) : Python 3.12.16, `python code/run_all.py`, sans réseau (les réponses brutes de l'API BPS sont livrées), « No random numbers are drawn, so the results are deterministic », « reproduces every estimate, table and figure ».
- Les scripts exécutés (`01_prepare.py`, `02_analyse.py`, `03_figures.py`, `logt.py`) ne contiennent aucun appel réseau, sous-processus ni date : `grep_reseau.log` (seule ligne qui ressort : l'écriture de `results.json`). Les écritures du code : `grep_ecritures.log`. `00_download.py` n'est pas exécuté.

## Environnement

- sd-92569, podman sans root. Image `replab-25474031` (`Containerfile`, `lance_build.sh`, `build.log`) : base `python:3.12-slim-bookworm` par l'empreinte `sha256:139b4d7d7a59d354cc889099e972f4b3e1652b71ee03209024e74c76660d8ac7` (`image_base.log`, Python 3.12.16), dépendances de `requirements.txt` livré copiées telles quelles ; versions résolues (`pip freeze`) dans `build.log` : numpy 2.5.5, pandas 3.1.2, scipy 1.18.1, statsmodels 0.15.0, matplotlib 3.11.2, pillow 13.0.0, openpyxl 3.1.5, requests 2.34.2. Image archivée `~/images/zenodo-25474031.tar`, sha256 `d0880de1313f6c9e06101c643917c16808ac3219f1ffc8cc44791ec65726c9b2`, identifiant d'image `c7fd09f875df1457614229775c2832e3675e5462105aab1a23ae6afa508b4350` (`build.log`).
- Exécution : `bin/capture.sh rapports/zenodo-25474031/run_total.log 'cd ~/work/z25474031 && sh lance_run.sh'` (`lance_run.sh`) : `--network none --cap-drop all --security-opt no-new-privileges --read-only --tmpfs /tmp`, copies propres du paquet (`run1/`, `run2/`), `pkg/` intact. run1 : code 0, 42 s ; run2 : code 0, 44 s (`run_total.log`).

## Résultats

Comparaison : `bin/capture.sh rapports/zenodo-25474031/compare.log 'cd ~/work/z25474031 && sh compare.sh'` (`compare.sh`).

- **CSV (7)** : « RESULTAT: identique » pour les 7, run1 et run2 contre le livré (14 comparaisons) ; run1 contre run2 avec `--rtol 0 --atol 0` : identiques (7) (`compare.log`).
- **`results/results.json`** : `compare_json.py` : « RESULTAT: differe (96) » pour run1 comme pour run2 ; liste complète : `compare_json_complet.log` (`bin/capture.sh rapports/zenodo-25474031/compare_json_complet.log 'cd ~/work/z25474031 && python3 -I compare_json.py --rtol 1e-6 --atol 1e-9 --max-detail 0 pkg/replication_package/results/results.json run1/results/results.json'`). Ordre de grandeur de chaque écart : `ecarts_json.py`, `ecarts_json.log` (`bin/capture.sh rapports/zenodo-25474031/ecarts_json.log 'cd ~/work/z25474031 && python3 -I ecarts_json.py pkg/replication_package/results/results.json run1/results/results.json'`) :

  | ensemble | écarts | plus grand relatif |
  |---|---|---|
  | `ologit` | 11 | 6,3·10⁻⁵ |
  | `ologit_dec` | 9 | 6,2·10⁻⁶ |
  | `ologit_dec_lin` | 44 | 9,5·10⁻⁴ |
  | `no_papua_pos` | 21 | 9,3·10⁻⁵ |
  | `no_jakarta` | 11 | 2,8·10⁻⁵ |

  Les écarts portent sur des coefficients (`b`), erreurs types (`se`), valeurs p (`p`), seuils (`cuts`) et rapports de cotes (`or_city`, `or_city_hi`) des modèles logit ordonnés. Dans la plupart des cas les valeurs livrées sont écrites à six décimales et l'écart est de un à quelques millionièmes en valeur absolue ; la plupart des écarts relatifs sont de l'ordre de 10⁻⁶ à 10⁻⁵, les plus grands (5,8·10⁻⁴ et 9,5·10⁻⁴) concernent deux valeurs p de l'ordre de 10⁻³ (`ologit_dec_lin.p[11]` : 0,001719 → 0,00172 ; `p[14]` : 0,001051 → 0,001052). Les écarts absolus les plus grands sont ceux des seuils `ologit_dec_lin.cuts[0..10]` (6,2·10⁻⁴ à 6,8·10⁻⁴ sur des valeurs de 320 à 348) et de `ologit_dec_lin.b[15]` (1,6·10⁻⁴ sur 81,6). Les autres clés de `results.json` sont identiques aux tolérances.
- **run1 contre run2** : `results.json` identique avec tolérance nulle (`compare.log`, dernière ligne) : l'exécution est déterministe dans cet environnement ; les écarts avec le livré ne viennent pas d'une variation d'une exécution à l'autre.
- **Hors verdict, nommés** : figures (7 PNG et 7 TIFF dont le résumé graphique) : `sha256sum` livré et régénéré tous différents (`compare.log`) ; les images ne se comparent pas (6 ter). `Club_Atlas.xlsx`, `analysis_plan.md` : non régénérés par `run_all.py` (`grep_ecritures.log` : aucun xlsx écrit). `data/raw/` : entrée du calcul, non comparée.
- **Fichier en plus** : `code/__pycache__/logt.cpython-312.pyc`, écrit par l'exécution, absent du paquet livré ; aucun fichier livré (hors `data/raw/`) n'est resté non régénéré (`compare.log`, section « Fichiers livrés absents ou ajoutés »).

## Ce que ce rapport ne dit pas

- La cause des écarts n'est pas établie. Le paquet pose des versions exactes de ses dépendances et nous les avons utilisées ; nous ne savons pas dans quel environnement les fichiers livrés ont été produits (ni versions, ni plateforme : le paquet ne les enregistre pas) et nous n'avons testé aucune autre version ni plateforme.
- Les figures ne sont pas comparées, ni leur contenu.
- Le contenu scientifique du préprint n'est pas examiné ; ce rapport ne dit rien de ses conclusions, ni de l'effet de ces écarts sur elles.
- **Réserve** : les écarts sont petits (de l'ordre du dernier chiffre imprimé des valeurs à six décimales ; le plus grand écart relatif est 9,5·10⁻⁴ sur une valeur p de 0,001). Le critère, tel qu'il est écrit avant l'exécution, est le défaut du contrat (un millionième en relatif) et le paquet n'annonce pas d'autre tolérance : 96 valeurs le dépassent. Retenir une tolérance plus large reviendrait à la choisir après avoir vu les écarts ; je ne la retiens pas.

## Historique

Rapport créé le 2026-12-22 ; aucun verdict antérieur.
