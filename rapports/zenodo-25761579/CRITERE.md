# Critère écrit avant toute exécution — zenodo-25761579

Écrit le 2026-12-29, avant la construction de l'image et avant toute exécution du code du paquet. Paquet : « Code for: The explained-variance rule for choosing the number of principal components when the dimension is comparable to the sample size » (Python, numpy et scipy ; dépôt Zenodo du 2026-12-29, article soumis, aucun DOI de revue dans la fiche ; `fiche_zenodo.json`, `telechargement.log`). Choix : dépôt récent, aucune fiche à DOI de revue sur trois requêtes (`rapports/zenodo-recherche-20261229/`).

## Ce qui est exécuté

Les commandes du README (`telechargement.log`, lignes 52-54), dans l'ordre, depuis le dossier du code :

- `python ev_rule_sim.py table1 300 1600`
- `python ev_rule_sim.py table2 300 1000`
- `python ev_rule_sim.py table3 200 800`

Puis, pour l'exécution seule, les quatre scripts de `extra/` (`boundary_case.py`, `table2_spike_check.py`, `appendix_B_heavy_tails.py`, `appendix_D_spikes_sqrt_p.py`) : ils impriment à l'écran, le paquet ne livre aucune valeur de référence pour eux.

Deux exécutions indépendantes (copies `run1` et `run2`) ; `run1` est celle du verdict, `run2` mesure la répétabilité.

## Sorties de référence et comparateur

`results_table1.json`, `results_table2.json`, `results_table3.json` livrés (le README dit que ce sont les sorties des commandes ci-dessus) ↔ fichiers du même nom écrits par les commandes : `python3 -I bin/compare_json.py --rtol 1e-6 --atol 1e-9`. Sorties à l'écran des scripts de `extra/` : couverture *exécution seule*, nommées hors verdict.

## Critère de *reproduit* (6 ter)

Défaut du contrat : `--rtol 1e-6 --atol 1e-9`, structure et textes identiques (clés, ordre, entiers). Le README dit « Seeds are fixed, so runs are reproducible » sans annoncer de tolérance numérique : aucune exception. Un seul écart au-delà du critère fait un *divergent*.

Changent par nature, hors verdict : durées imprimées (les JSON n'en contiennent pas), dates, chemins.

## Verdicts d'avance

- **reproduit** : les trois JSON régénérés égaux aux livrés au critère ; couverture *régénération*.
- **divergent** : au moins une valeur ou une clé hors critère ; ordre de grandeur de chaque écart donné.
- **inexécutable** : une commande documentée échoue avant d'avoir écrit sa sortie ; correction minimale et nommée en « Hors paquet ».

## Environnement

Python 3.13 (image de base `python:3.13-slim-bookworm`, par empreinte, voir `Containerfile`). Le README donne les versions testées : numpy 2.5.3, scipy 1.18.1 ; `requirements.txt` ne les épingle pas (« numpy », « scipy »). L'image épingle ces deux versions exactes, celles du README, et relève les versions résolues (`pip freeze`). Construction avec réseau, exécution `--network none`, racine en lecture seule, copie du code montée en écriture ; image archivée sous `~/images/`, empreinte au rapport.

## Addendum du 2026-12-30 (avant la seconde exécution, critère inchangé)

La première exécution (`lance_run.sh`) a coupé `table1`, `table2` et `table3` à `timeout 7200` (code 124, `run_total.log`, exécuteur saturé) : `ev_rule_sim.py` n'écrit son JSON qu'à la fin (ligne 118) et la copie du code contenait les JSON livrés, de sorte que `compare.log` compare les fichiers livrés à eux-mêmes. Cette comparaison n'a aucune valeur et n'entre pas dans le verdict. Seconde exécution (`lance_run2.sh`) : mêmes trois commandes, JSON livrés supprimés de la copie avant le lancement (un JSON présent après coup a donc été écrit par la commande), plafond 36 h, une seule copie (`run3`), les trois tables côte à côte. Critère de *reproduit*, comparateur et tolérances : inchangés. Les scripts de `extra/` ne sont pas relancés (sorties déjà obtenues, couverture *exécution seule*).
