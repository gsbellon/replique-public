# Critère de comparaison — zenodo-25197372 (écrit le 2026-12-14 avant toute exécution)

Paquet : « Replication package: Calibrating products of arbitrarily dependent p-values over data-selected subsets » (Zenodo 25197372, v1.0.1, MIT), Python. La fiche ne lie aucun article paru par un DOI de revue (deux références citées, Biometrika et Annals of Statistics, sont des travaux antérieurs, non l'article du paquet) : portée visée *paquet*. Aucun DOI de revue sur les requêtes du 2026-12-14 (communautés restud, es, ectj ; recherche Python/Julia/R) : dépôt récent.

**Sorties de référence livrées** : les fichiers `outputs/*.txt` (14), `outputs/fig_profile.pdf` et `outputs/fig_profile.png`. Le README les donne comme ce que `sh run_all.sh` régénère. Le paquet n'annonce aucune tolérance (il donne des tolérances de certificat internes aux scripts, non pour la comparaison des sorties).

**Exécution** : `sh run_all.sh` tel que livré (README : « about 15–45 min »), sur une copie propre du dossier du paquet, dans le conteneur verrouillé, sans réseau. `check_m3.py` y est inclus (30 min d'après le README) ; aucune étape n'est écartée.

**Comparaison.** Tout fichier écrit par l'exécution (`find -newer` un repère posé avant) est comparé à son homologue livré. Les `.txt` ne sont ni CSV ni JSON : octet par octet (`cmp`, 5 bis) ; en cas de différence, `diff` est donné au rapport, et chaque nombre qui diffère est comparé à `rtol 1e-6, atol 1e-9` pour dire l'ordre de grandeur, le verdict suivant `cmp` et le critère ci-dessous. Le PDF et le PNG de la figure ne se comparent pas (6 ter) : listés, `cmp`, hors verdict. Les durées ou chemins affichés dans un `.txt`, s'il y en a, sortent comme différences et sont nommés au rapport.

**Critère de *reproduit*** (6 ter, valeurs par défaut) : chaque valeur numérique régénérée égale la valeur livrée à 1e-6 en valeur relative (1e-9 en valeur absolue près de zéro) ; tout le reste (texte, structure) identique. Un seul écart au-delà fait un *divergent* ; l'ordre de grandeur de chaque écart est donné au rapport.

**Couverture visée** : *régénération* (sorties livrées régénérées et comparées).

**Environnement** : image de base `python:3.13-slim-bookworm` par l'empreinte `sha256:1284ed9f6807edb3fb05db99bce501971395b964ea445bc6d19d4eb5712ffeb6` (`image_base.log`), Python 3.13.18, NumPy 2.5.5, SciPy 1.18.1, Matplotlib 3.11.2 (résolution des bornes du README, `resolve.log`, écrite en versions exactes dans `requirements.txt`).
