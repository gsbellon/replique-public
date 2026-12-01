# Critère de *reproduit* — zenodo-24076071 (écrit le 2026-11-29, avant toute exécution du paquet)

Portée visée : **paquet** (article 6 ter). La fiche Zenodo ne donne aucun DOI de revue (« forthcoming, The Econometrics Journal ») : l'article n'est pas lu pour ses nombres, aucune prétention de portée *article*.

Commande documentée (README.tex, « Instructions to Replicators », étape 4) : `python run_parallel.py --workers 8`, dans Python 3.12 et les versions exactes de `requirements.txt`. Durée annoncée : 13 h 42 min (portable M4, 8 fils), 20 h 38 min (Linux 8 vCPU).

Sorties livrées comparées (référence = fichier du paquet, `paper/figures/tables/`, « snapshot of the 32 files that run_all.py writes to output/ ») :
- `output/tables/table1_simulations.tex` ↔ `paper/figures/tables/table1_simulations.tex` ;
- `output/tables/table2_forecasts.tex` ↔ `paper/figures/tables/table2_forecasts.tex`.

Tolérance annoncée par le paquet (README.tex, « Memory, Runtime, Storage Requirements ») : sur trois plates-formes, les estimations MARST concordent « à 10⁻⁶ » et « the generated .tex tables are byte-identical ». Les fichiers résultats intermédiaires (CSV de simulation, pickles) ne sont pas livrés : seuls les deux tableaux le sont. Critère appliqué : les deux fichiers `.tex` sont identiques à l'octet (`cmp`), puisque ce sont des fragments de texte aux chiffres arrondis, que `bin/compare_csv.py` et `bin/compare_json.py` ne lisent pas, et que le paquet annonce lui-même l'identité à l'octet. Si les fichiers diffèrent, chaque cellule qui diffère est listée avec son ordre de grandeur ; un seul écart fait un *divergent*.

Hors verdict, nommé avant comparaison : les 30 figures `.eps` (images : leur empreinte `sha256sum` est relevée à titre indicatif, un EPS de matplotlib contient une date de création) et les journaux `output/logs/` (durées). Rien d'autre n'est écarté.

Si la commande documentée échoue ou n'aboutit pas dans la durée bornée (cinq jours, `timeout`), le verdict est *inexécutable*.
