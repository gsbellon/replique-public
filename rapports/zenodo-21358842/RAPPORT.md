# Rapport zenodo-21358842 — état : publiable

Verdict : **inexécutable** — portée : **paquet**
Couverture : *régénération*, sur la copie corrigée de la section « Hors paquet » seulement ; le paquet tel que livré n'a rien régénéré (échec à la première cellule). *Inexécutable* est un fait sur le paquet, pas sur la science ; les nombres de l'article ne sont pas lus ni comparés (portée *paquet*, art. 6 ter).

## Paquet

- Zenodo 21358842, « Replication package for: "Bias-Variance Games" » (Feng, Gradwohl, Hartline, Johnsen, Nekipelov ; fiche : « Conditionally accepted, *Quantitative Economics* », sans DOI de revue), un fichier `Replication package.zip` (5,6 Mo), données incluses (vins rouge et blanc) ; la base California housing est téléchargée à l'exécution par scikit-learn (fiche : `bin/capture.sh rapports/zenodo-21358842/fiche_zenodo.json "curl -s -m 30 'https://zenodo.org/api/records/21358842'"`, `fiche_zenodo.json`). Choix du paquet : dépôt récent, aucune fiche à DOI de revue sur trois requêtes (`rapports/zenodo-recherche-20261207/`).
- Dépendances livrées (`requirements.txt`, `requirements_readme.log`) : `jupyter==1.0.0`, `numpy==1.21.0`, `scipy==1.7.0`, `pandas==1.3.0`, `matplotlib==3.4.0`, `seaborn==0.11.0`, `scikit-learn==1.0.0`. Le README dit « Python 3.10 (code was last run with Python 3.10) », temps total 7 à 12 h, et la procédure : installer `requirements.txt`, ouvrir `code.ipynb`, « Run all cells in sequence (Cell > Run All) » (`requirements_readme.log`, lignes 11-39).
- **Commande documentée** exécutée de bout en bout par `jupyter nbconvert --to notebook --execute` (délai de cellule illimité), répertoire courant = celui du paquet.

## Critère (écrit avant toute exécution : `CRITERE.md`, commit 1c94860 ; addendum 123c2f1, avant toute comparaison)

Critère du contrat (6 ter) : `bin/compare_csv.py --rtol 1e-6 --atol 1e-9`, tout le reste identique ; aucune tolérance annoncée par le paquet. Référence : les flux `stdout` enregistrés dans `code.ipynb` livré (le seul résultat numérique livré). Hors verdict, nommés d'avance : figures (PNG), flux `stderr`, `text/plain` de `display_data`, `fig6.pkl` et `fig7.pkl`.

## Environnement

- sd-92569, podman sans root. Image de base `docker.io/library/python:3.9-slim`, empreinte `sha256:dad5b29e3506c35e0fd222736f4d4ef25d21b219acdd73f7bb41d59996ca8e0d` (`digest.log`) ; dépendances de `requirements.txt` aux versions exactes ; dépendances transitives résolues listées dans `build.log` (jupyter 1.0.0 en tire de non épinglées, p. ex. `matplotlib-inline` 0.2.2). Image `localhost/replab-biasvar`, archivée `~/images/zenodo-21358842.tar`, sha256 `084d509b76e17e38e690249fd47e842086235eda70a3843393c4de5c2ef746da` (`build.log`). Image corrigée `localhost/replab-biasvar-corr`, `~/images/zenodo-21358842-corr.tar`, sha256 `76ef8e766725c168168b4379bc9a6015fe5f2dd551bb0fec29b315d3b0e66af8` (`build_corr.log`).
- Conteneur : `--network none --cap-drop all --security-opt no-new-privileges --read-only --tmpfs /tmp` (`lance_runB.sh`). Seule donnée externe : California housing, préchargée dans une étape séparée par le code de scikit-learn seul (`prefetch.sh`, `prefetch.log` : forme (20640, 8) ; l'appel final `sha256sum` de ce script a échoué sur un motif de fichier, sans effet sur le préchargement), puis montée en lecture seule.
- Écart d'environnement avec l'origine : Python 3.9 en conteneur Linux ; le notebook livré a été exécuté sur macOS (noyau 3.9.6 d'après ses métadonnées) ; le README annonce 3.10.

## Résultats

- **A. Paquet tel que livré** (`lance_runA.sh`, `runA.log`) : code de sortie **1** en 5 s. La cellule 0 (`import gurobipy as gp`, `from gurobipy import GRB`) échoue : `ModuleNotFoundError: No module named 'gurobipy'`. `gurobipy` ne figure ni dans `requirements.txt` ni dans les passages du README relevés (`requirements_readme.log` : `grep -i gurobi` sur le texte du README ne donne aucune ligne). Aucune autre cellule n'emploie `gp.` ni `GRB` (`source_nb.log`).
- **Seconde défaillance, mesurée sur copie** (`runB0.log`) : une fois la cellule 0 amputée de ces deux lignes, `import matplotlib.pyplot` échoue : `AttributeError: module 'matplotlib' has no attribute '__version_info__'`. Cause : `matplotlib-inline` (dépendance non épinglée de `jupyter==1.0.0`) est résolue en 0.2.2, qui suppose matplotlib ≥ 3.5, alors que `requirements.txt` épingle matplotlib 3.4.0.

## Hors paquet

Deux corrections minimales, sur une copie ; le verdict reste celui du paquet tel que livré.
1. Retirer de la cellule 0 les deux lignes `import gurobipy as gp` et `from gurobipy import GRB` : `python3 -I corrige.py "pkg/Replication package/code.ipynb" runB/code.corr.ipynb` (`corrige.py`, appelé par `lance_runB.sh`).
2. Installer `matplotlib-inline==0.1.6` après `requirements.txt` (`Containerfile.corr`, `build_corr.log`).

Ce que cela produit (`lance_runB.sh`, détaché sur sd-92569 ; `run_B_total.log` relevé par `ssh sd-92569 'cat ~/work/z21358842/run_B_total.log'`) : exécution complète, **code 0, 34 084 s (9 h 28)**, dans la fourchette annoncée de 7 à 12 h ; 19 figures PNG écrites (`compare.log`, sha256 en annexe du log), `fig6.pkl`, `fig7.pkl`.

Comparaison au critère (`compare.sh`, lignes d'appel dans son en-tête ; extraction par `extrait_sorties.py` : 243 lignes de jetons livrées, 243 régénérées ; `compare.log`) : `bin/compare_csv.py --rtol 1e-6 --atol 1e-9` donne **13 différences**, toutes lues :
- **1 différence de texte** (ligne 199, cellule 19) : la sortie livrée dit « Figure 8 (overlaid) saved to figure8_overlaid.png! », la régénérée « Figure 8 saved to figure8_overlaid.png! ». Le code de la cellule 19 livré n'imprime que « Figure 8 saved… » (`cellules_19_20.log`) : la sortie enregistrée dans le notebook vient d'une version antérieure du code, le paquet est incohérent avec lui-même sur ce libellé. Aucun nombre n'est touché.
- **12 différences de la colonne « sortie »** (lignes 232-243 : cellules 20, 21, 22, de l'indice 1 à l'indice 0). Cause : dans le notebook livré, ces cellules ont d'abord une sortie `stderr` (`IntegrationWarning` de `scipy.integrate.quad`, `cellules_19_20.log`) qui décale l'indice du flux `stdout` ; la régénération n'a pas émis ce flux. Les `stderr` étaient hors verdict, mais cette conséquence sur l'indice n'était pas nommée d'avance : elle est comptée ici comme des différences. Lecture complémentaire, hors verdict, indiquée après coup : en retirant la colonne « sortie » (`sans_sortie.sh`, `sans_sortie.log`), il ne reste que la différence de texte (1 différence), donc **toutes les valeurs numériques des 243 jetons égalent les valeurs livrées dans le critère** ; le plus grand écart relatif, sur la cellule 20, est de l'ordre de 1e-8 (−9,503421948 livré contre −9,503421832 régénéré).

Si l'on appliquait le critère à la copie corrigée comme à un paquet, le verdict de cette copie serait *divergent* (13 écarts au sens strict, dont un de texte) ; ce n'est pas le verdict du rapport, qui porte sur le paquet livré.

## Hors verdict

Figures : 19 PNG régénérés (sha256 dans `compare.log`), non comparés aux images du notebook livré ; flux `stderr` ; `fig6.pkl`, `fig7.pkl` (aucune version livrée).

## Limites

- Le verdict porte sur le paquet tel que livré : la commande documentée échoue à la première cellule. L'exécution corrigée ne change pas ce verdict.
- Les sorties livrées comparées sont les seules du paquet (flux `stdout` du notebook) ; les tableaux et figures de l'article n'ont pas été lus ni comparés.
- Python 3.9 sur Linux, non 3.10 comme le README ; non testé avec 3.10.
- La cause de la sortie à « (overlaid) » est une inférence du code et de la sortie livrée, non établie par une commande sur l'historique du paquet.
