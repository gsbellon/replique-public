# Rapport zenodo-18589897 — état : publiable

Verdict : **divergent** — portée : **paquet**

Le script R livré, exécuté dans un conteneur sans réseau avec des tailles d'échantillon réduites (voir « Exécution partielle »), régénère identiques au critère du 6 ter les lignes comparables du Tableau 1 et du Tableau 2A (moyennes et écarts types), mais six valeurs du Tableau 2B (deux dans les moyennes, quatre dans les écarts types) dépassent le critère. Un seul écart suffit à un *divergent*. La cause n'est pas établie.

Couverture : *régénération*, partielle : les lignes n = 20 à 1000 et « Limit » du Tableau 1 et les lignes n = 100, 200, 500 des Tableaux 2A et 2B sont régénérées et comparées ; les lignes n = 2000 et 5000 (Tableau 1 et Tableaux 2A, 2B) ne le sont pas : le rapport ne prétend pas à elles.

## Critère (écrit avant toute exécution : `CRITERE.md`, commit 196e349)

Celui du contrat : `bin/compare_csv.py --rtol 1e-6 --atol 1e-9` après conversion des `.tex` en CSV par `tex_vers_csv.py` (conversion seule, les lignes `%` — horodatage xtable — sont ignorées). Le paquet n'annonce aucune tolérance (`readme.log`). Hors verdict, nommés d'avance : l'horodatage xtable, les durées. Rien d'autre n'est écarté. Les valeurs livrées et régénérées sont imprimées à trois décimales : la comparaison se fait sur ces valeurs imprimées.

## Paquet

- Zenodo 18589897, « Replication package for: "An Empirical Framework for Many-to-One Matching Markets" », publié le 2026-02-10, logiciel, accès ouvert, CC BY 4.0, communauté `es-replication-repository` (`fiche_zenodo.json`). Un fichier `Replication Package.zip` (`telechargement.log`). Le README (`readme.log`) cite l'article *Quantitative Economics* « forthcoming », sans DOI : pas de portée *article*.
- Un script R `simulations_manytoone.R` ; sorties livrées : `table_1.tex`, `table_2a_mean.tex`, `table_2a_sd.tex`, `table_2b_mean.tex`, `table_2b_sd.tex`.

## Environnement

- sd-92569, podman sans root. Image `replab-ederer` (`Containerfile`, `lance_build.sh`, `build.log`) : base `rocker/r-ver:4.3.0` par l'empreinte `sha256:ea752092695abe4f8895f22d2faae25c881b88efb688f49e3ff81e1d518f2c1c` (`image_base.log`) ; versions résolues relevées (`build.log`) : R 4.3.0, data.table 1.14.8, evd 2.3-6.1, randtoolbox 2.0.4, xtable 1.8-4, identiques au README. Image archivée `~/images/zenodo-18589897.tar`, sha256 `2c2c29b35fd781485344b299c4bcdec4cffc6c0b282854d27327f12e8ec67603` (`build.log`).
- Exécution : `--network none --cap-drop all --security-opt no-new-privileges --read-only --tmpfs /tmp`, seul `run/` en écriture (`lance_run.sh`). Lancement détaché : `bin/lance_detache.sh work/z18589897 lance_run.sh run_total.log`.
- Le README dit : dernière exécution sur un poste Windows 11 à 24 cœurs. L'exécuteur est Linux à 8 cœurs.

## Exécution partielle (décidée avant l'exécution, `CRITERE.md`)

Le README annonce 3 à 14 jours sur 24 cœurs ; l'exécuteur a 8 cœurs. `fabrique_sous_ensemble.py` (chaque remplacement avec son nombre exact d'occurrences) fait quatre changements au script livré : chemin de travail, `makeCluster(24)` → `makeCluster(8)`, tailles du Tableau 1 limitées à 20–1000, tailles des Tableaux 2A et 2B limitées à 100, 200, 500. Graines (`set.seed(x)`, x = numéro de réplication) et nombres de réplications (200, 100, 50) sont ceux du paquet. L'exécution a duré 7 354 s (`run_total.log`, code 0). Je n'établis pas que la réduction de la taille des tableaux ni le nombre de cœurs n'ont aucun effet sur les lignes comparées : les lignes de Tableaux 2B qui diffèrent ne sont pas attribuées à une cause.

## Résultats

Commande : `bin/capture.sh rapports/zenodo-18589897/compare.log 'cd ~/work/z18589897 && sh compare.sh'` (`compare.sh`, `tex_vers_csv.py`, `bin/compare_csv.py`). Valeurs ci-dessous : `compare.log`.

| Table | Lignes comparées | Résultat (critère) |
|---|---|---|
| `table_1.tex` | n = 20, 50, 100, 200, 500, 1000, Limit | identique (`compare.log` l. 5) |
| `table_2a_mean.tex` | n = 100, 200, 500 | identique (l. 7) |
| `table_2a_sd.tex` | n = 100, 200, 500 | identique (l. 9) |
| `table_2b_mean.tex` | n = 100, 200, 500 | **differe : 2 valeurs** (l. 11-13) |
| `table_2b_sd.tex` | n = 100, 200, 500 | **differe : 4 valeurs** (l. 15-19) |

Écarts du Tableau 2B (livré → régénéré ; « ligne » du comparateur compte l'en-tête CSV pour la ligne 1, donc ligne 3 = n = 200 et ligne 4 = n = 500 ; l'écart relatif est calculé à la main sur les valeurs imprimées) :

| Table | n | Colonne | Livré | Régénéré | Écart relatif |
|---|---|---|---|---|---|
| moyennes | 200 | c2 | 1.240 | 1.242 | 1,6e-3 |
| moyennes | 500 | c4 | 0.246 | 0.245 | 4,1e-3 |
| écarts types | 200 | c1 | 3.079 | 3.093 | 4,5e-3 |
| écarts types | 200 | c3 | 0.477 | 0.478 | 2,1e-3 |
| écarts types | 500 | c1 | 1.514 | 1.513 | 6,6e-4 |
| écarts types | 500 | c3 | 0.480 | 0.479 | 2,1e-3 |

Ordre de grandeur : un à quatorze millièmes en valeur absolue, de 6,6e-4 à 4,5e-3 en valeur relative, soit de 660 à 4 500 fois le seuil de 1e-6. Les 51 autres cellules comparées du Tableau 2B (57 au total : 30 dans le fichier des moyennes, dont les 3 cellules de la colonne n, et 27 dans celui des écarts types ; décompte : `bin/capture.sh rapports/zenodo-18589897/compte.log 'cd ~/work/z18589897 && sh compte.sh'`, script `compte.sh`, log `compte.log`) et toutes celles du Tableau 1 et du Tableau 2A sont identiques au critère.

Octets (`compare.log`, l. 21-30) : aucune des cinq tables régénérées n'est identique à l'octet à la livrée (l'horodatage et la mise en page xtable diffèrent) ; cela n'entre pas dans le verdict.

Non établi : la cause des écarts du Tableau 2B (plateforme, nombre de cœurs, version de bibliothèque numérique, ou autre). Aucune variante n'a été exécutée pour le déterminer.

## Hors périmètre du verdict

Lignes n = 2000 et 5000 des cinq tables : non régénérées. Horodatage xtable des `.tex` : change par nature.

## Historique

2026-12-10 (auteur n° 2) : suite à `RELECTURE.md`, décompte du Tableau 2B consigné (`compte.sh`, `compte.log`) : 57 cellules dont 3 de la colonne n du fichier des moyennes ; ligne de verdict mise sous sa forme canonique. Aucun nombre d'écart ni le verdict ne change.
