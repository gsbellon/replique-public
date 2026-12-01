# Rapport zenodo-24076071 — état : publiable

Verdict : **reproduit** — portée : **paquet**

Couverture : *régénération* (les deux tableaux LaTeX livrés par le paquet, `table1_simulations.tex` et `table2_forecasts.tex`, sont régénérés par la commande documentée et comparés à l'octet ; les 30 figures `.eps` et les journaux de durée sont hors verdict).

Critère de *reproduit* : écrit avant toute exécution, `CRITERE.md` (2026-11-29). Le paquet annonce lui-même que les tableaux `.tex` générés sont identiques à l'octet d'une plate-forme à l'autre (README, « Memory, Runtime, Storage Requirements », `readme.log` lignes 322-330) ; le critère est donc l'identité à l'octet (`cmp`) des deux fichiers. Aucun comparateur de `bin/` ne lit du `.tex` ; le 5 bis prescrit `cmp`/`sha256sum` pour les autres formats. Aucune modification du critère après exécution.

## Paquet

- Zenodo 24076071, « Replication package for Explosive Dynamics in Climate Time-Series: A Mixed Causal Non-Causal Model with Random-Walk Trend », publié le 2026-11-09, accès ouvert (`fiche_zenodo.json`). Créateurs : Mingoli, Gabriele ; Koopman, Siem Jan ; Blasques, Francisco. Article : la fiche le dit à paraître dans *The Econometrics Journal* (« forthcoming ») sans DOI de revue ; l'article n'est pas lu, portée *article* non revendiquée.
- Fichier `3-replication-package.zip`, 2 431 553 octets, MD5 de la fiche `fe867cb5d76e3983bc4f2284701dd6ed` concordant (`telechargement.log`). Il contient code Python, données brutes (Berkeley Earth TMAX, NOAA niveau de la mer), README, article et, dans `paper/figures/`, les deux tableaux `.tex` et 30 figures `.eps` livrés (« snapshot of the 32 files that run_all.py writes to output/ », README).
- Sorties de référence : `paper/figures/tables/table1_simulations.tex` et `table2_forecasts.tex`.

## Environnement

- sd-92569, podman sans root. Image `localhost/replab-mixcnc` (`Containerfile`, `lance_build.sh`, `build.log`) : base `docker.io/library/python@sha256:4a68d3169325c47e1bafbb86425220f03fbdff6f079a419e8d39407183288217` (python 3.12-slim, `image_base.log`) ; numpy 2.2.6, pandas 2.3.3, scipy 1.17.1, statsmodels 0.14.6, matplotlib 3.10.9, versions exactes de `requirements.txt` du paquet (relevées en fin de `build.log`). Identifiant d'image `697933f0c77facd28a53f6579d65072ad1543e50638b27de3fe8fa1b9738b3cc` ; archive `~/images/zenodo-24076071.tar`, sha256 `e5dae449065811b42fceee1528db7e6dfb42286bf0e53b975fdcf220714c175c` (`archive_image.log`).
- Exécution : conteneur sans réseau, sans capacité, racine en lecture seule, copie du paquet dans `run/` (`lance_run.sh`), détachée (`bin/lance_detache.sh`).

## Commandes

1. Exécution : `scp rapports/zenodo-24076071/lance_run.sh sd-92569:work/z24076071/` puis `bash bin/lance_detache.sh work/z24076071 lance_run.sh run_total.log`. La commande documentée (README, « Instructions to Replicators », étape 4) est `python run_parallel.py --workers 8`, 8 fils, 8 vCPU, durée annoncée 20 h 38 sous Linux. Lancée le 2026-11-29 à 20:02:09Z ; fin à 2026-11-30 23:21:55Z, code de sortie 0 (`run_total.log`, relevé par `ssh sd-92569 'tail -5 ~/work/z24076071/run_total.log'`). Durée totale 27,33 h (`compare.log`, « Total wall time »), plus que les 20 h 38 annoncées : machine partagée avec d'autres jobs ou plus lente, non investigué.
2. Les 33 étapes du sommaire sont `OK` (`compare.log`, « sommaire des étapes »).
3. Comparaison : `scp rapports/zenodo-24076071/compare.sh sd-92569:work/z24076071/` puis `bin/capture.sh rapports/zenodo-24076071/compare.log 'cd ~/work/z24076071 && sh compare.sh'`.

## Résultats

1. `table1_simulations.tex` : `cmp` sans écart (« IDENTIQUE »), sha256 `7dd5adee45c63e9c621dba0ecbef126a32d85099e6dc995a7d2a20de7c8f4d3e` des deux côtés (`compare.log`, lignes 4-7). `diff` vide.
2. `table2_forecasts.tex` : `cmp` sans écart, sha256 `5843f942a5bdf94a7ec592f29b12571433f665f535c038a6d93290966788becc` des deux côtés (`compare.log`, lignes 8-11). `diff` vide.
3. Figures `.eps` (hors verdict, indicatif) : les 30 empreintes régénérées diffèrent des livrées (`compare.log`, lignes 50-109) ; le critère les écarte (un EPS de matplotlib porte une date de création, et les figures sont des images). Non comparées visuellement ; les différences ne sont pas expliquées.

Aucun écart : verdict **reproduit**, portée **paquet**.

## Limites

- Seuls deux fichiers de référence sont livrés ; les résultats intermédiaires (CSV de simulation, pickles de prévisions) ne le sont pas et ne sont pas comparés. Les tableaux sont des valeurs arrondies : une différence plus petite que l'arrondi de l'affichage n'est pas visible.
- Les nombres de l'article ne sont pas lus ; les tableaux livrés sont l'« instantané » du paquet, dont le README dit qu'il correspond à l'article.
- Les figures ne sont pas comparées. La compilation LaTeX de l'article n'est pas faite.
- Les données brutes sont livrées dans le paquet ; aucun réseau pendant l'exécution, aucune donnée re-téléchargée.
- Durée de 27,33 h contre 20 h 38 annoncées : non expliquée.
