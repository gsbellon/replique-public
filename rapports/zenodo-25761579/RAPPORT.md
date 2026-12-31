# Rapport zenodo-25761579 — état : publiable

Verdict : **reproduit** — portée : **paquet**

Couverture : *régénération* — les trois commandes du README (`ev_rule_sim.py table1`, `table2`, `table3`) sont exécutées telles que livrées ; les trois JSON écrits sont comparés aux trois JSON livrés. Les quatre scripts de `extra/` ne livrent aucune sortie de référence : *exécution seule*, hors verdict.

Critère de *reproduit* : `CRITERE.md` (écrit le 2026-12-29 avant toute exécution, addendum du 2026-12-30 avant la seconde exécution). Le README annonce « Seeds are fixed, so runs are reproducible » sans tolérance numérique : défaut du contrat, `bin/compare_json.py --rtol 1e-6 --atol 1e-9`, structure et textes identiques. Hors verdict, nommé d'avance : durées, dates, chemins ; les JSON ne contiennent aucune durée.

## Paquet

Titre : Code for: The explained-variance rule for choosing the number of principal components when the dimension is comparable to the sample size (Zenodo 25761579, 2026-12-29, MIT ; `fiche_zenodo.json`). Article lié : le manuscrit soumis à *Statistics & Probability Letters*, sans DOI (README) : portée *paquet* seulement, ce rapport ne dit rien des nombres de l'article.

## Environnement

Image de base `python@sha256:1284ed9f…ffeb6` (Python 3.13.18), `numpy==2.5.3`, `scipy==1.18.1` (versions du README, résolues dans `build.log`) ; image archivée `~/images/zenodo-25761579.tar`, sha256 `b2860812ce705c7ad6c5cc478759487e2563a4191eaee5dd20bc3dcbef9152e9` (`build.log`). Exécution : `--network none`, `--read-only`, `--cap-drop all`, sans secret (`lance_run2.sh`).

## Exécutions

1. Première exécution (`lance_run.sh`, `run_total.log`) : `table1`, `table2`, `table3` coupées à `timeout 7200` (code 124, exécuteur saturé), sans JSON écrit ; la comparaison alors obtenue (`compare.log`) comparait les JSON livrés à eux-mêmes (ils avaient été recopiés avec le code) : **sans valeur, aucun verdict n'en sort**. Les scripts de `extra/` y ont tourné : `boundary_case.py` code 0 (6 238 s et 6 247 s sur les deux copies), `appendix_D_spikes_sqrt_p.py` code 0 (4 576 s et 4 571 s), `table2_spike_check.py` coupé à 7 200 s (code 124), `appendix_B_heavy_tails.py` code 1 en 1 s (`run_total.log`) : le script attend un argument que le README n'indique pas ; non diagnostiqué plus avant, hors verdict.
2. Seconde exécution (`lance_run2.sh`, `run2_total.log`, lancée 2026-12-30T20:00:59Z, finie 2026-12-31T00:31:45Z) : copie `run3` du code **sans** les JSON livrés (supprimés avant, `rm -f` ligne 10 ; `ls` ligne 11 ne trouve rien), trois commandes en parallèle, plafond 36 h : `table2` code 0 en 10 822 s, `table3` code 0 en 14 519 s, `table1` code 0 en 16 246 s. Les trois JSON portent des dates d'écriture du 2026-12-31 (`compare3.log`, dernières lignes) : ils ont été écrits par les commandes.

## Comparaison (`compare3.sh`, `compare3.log`)

Appel : `scp bin/compare_json.py rapports/zenodo-25761579/compare3.sh sd-92569:work/z25761579/` puis `bin/capture.sh rapports/zenodo-25761579/compare3.log 'cd ~/work/z25761579 && sh compare3.sh'`.

| Fichier | `bin/compare_json.py --rtol 1e-6 --atol 1e-9` | `cmp` | sha256 (livré = régénéré) |
|---|---|---|---|
| `results_table1.json` | identique | 0 | `60c5c105…7d85` |
| `results_table2.json` | identique | 0 | `6806ec4e…3515` |
| `results_table3.json` | identique | 0 | `b611e790…eba2` |

Aucun écart : les trois fichiers sont identiques à l'octet. Aucune valeur n'est écartée.

## Limites

Une seule exécution complète (`run3`) a produit les JSON ; la répétabilité n'est pas mesurée, sauf que l'égalité à l'octet avec les fichiers livrés en est une preuve plus forte. Les sorties à l'écran des scripts de `extra/` n'ont pas été conservées au dépôt et ne sont pas comparées (pas de référence). Les durées observées (3 à 4,5 h par table) dépassent de beaucoup celles du README (1,5 à 5 min) : l'exécuteur était saturé (charge 13 à 61 sur 8 cœurs, `journal`), les trois tables tournant de front avec d'autres paquets ; cela n'entre pas dans le verdict.
