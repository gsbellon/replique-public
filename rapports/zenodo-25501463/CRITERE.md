# Critère de *reproduit* — zenodo-25501463 (écrit le 2026-12-21, avant toute exécution du paquet)

Portée visée : **paquet** (article 6 ter). La fiche Zenodo ne lie aucun article (créateurs « Authors withheld for peer review », aucun identifiant lié) ; aucune prétention de portée *article*.

Commande documentée (README.md du paquet, section « How to run it on your computer », dernière commande) : `jupyter nbconvert --to notebook --execute --inplace notebooks/sma_oefa_replication.ipynb`, depuis la racine du paquet décompressé, avec les versions de `requirements.txt` (Python 3.13). Aucune modification du code ni des données.

Sorties de référence : le paquet ne livre aucun fichier de résultats (`outputs/` « created when you run the notebook » ; les 47 cellules de code du notebook livré n'ont aucune sortie enregistrée : `inspecte_nb.log`). Il livre des valeurs attendues inscrites dans ses propres contrôles : la dernière cellule du notebook compare 37 résultats (décompte : `grep -c '^    "[^"]*": (' rapports/zenodo-25501463/inspecte_nb.log`) recalculés aux valeurs imprimées dans le manuscrit (tableau `paper`, avec le nombre de décimales imprimées) et s'arrête sur une erreur si l'un d'eux diffère. Couverture visée : **contrôles internes** (6 ter) — aucun fichier livré n'est régénéré puis comparé.

Tolérance annoncée par le paquet : un résultat passe s'il, une fois arrondi au nombre de décimales imprimées au manuscrit, égale la valeur imprimée (`np.isclose(round(calculé, k), imprimé)`, dernière cellule ; README : « all estimates, tables and numbers are identical » dans un environnement neuf aux versions épinglées). C'est la tolérance du paquet, elle s'applique et est citée telle quelle ; le défaut du contrat (1e-6 relatif) ne s'applique pas, puisqu'il n'existe aucune valeur livrée à pleine précision à lui comparer.

Verdict, fixé avant l'exécution :
- **reproduit** : la commande documentée se termine par le code 0, aucune cellule n'échoue, et la dernière cellule affiche « All main results match the manuscript. » (les 37 lignes de son tableau à `ok = True`).
- **divergent** : la commande s'exécute jusqu'au bout mais le contrôle final du paquet échoue (au moins une ligne `ok = False`) ; le rapport donne pour chaque ligne en échec la valeur imprimée, la valeur calculée et l'écart (absolu et relatif). Un seul écart suffit.
- **inexécutable** : la commande documentée échoue avant d'atteindre la dernière cellule, avec l'erreur telle que le journal la donne ; une correction minimale et nommée éventuelle va en section « Hors paquet ».

Environnement : image `python:3.13-slim-bookworm` par empreinte (celle de zenodo-23372917), dépendances épinglées de `requirements.txt` du paquet, versions résolues relevées (`pip freeze`), image archivée sur l'exécuteur ; construction avec réseau, exécution sans réseau (`--network none`), racine en lecture seule, sur une copie du paquet (`pkg/` reste intact).

Hors verdict, nommés : les figures PNG (images ; le README dit qu'elles peuvent différer de quelques pixels) ; `outputs/reporte_resultados.html` et `make_report.py` (non documentés comme commande de vérification ; non exécutés) ; les fichiers de `data_construction/` (le README dit qu'ils ne s'exécutent pas tels que livrés, données brutes non redistribuées : non exécutés, nommés). Les données du paquet sont figées ; la remarque du README sur la relecture ultérieure de SNIFA ne concerne pas cette exécution (aucun accès réseau).

Si le même notebook, relancé une seconde fois dans les mêmes conditions, donne des nombres différents d'une exécution à l'autre, c'est rapporté comme tel.
