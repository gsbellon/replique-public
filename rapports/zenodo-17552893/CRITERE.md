# Critère de *reproduit* — écrit avant toute exécution (article 6 ter)

Paquet : Zenodo 17552893, « Replication package for: The Local Approach to Causal Inference under Network Interference » (Auerbach, Guo, Tabord-Meehan ; *Quantitative Economics*, à paraître selon la fiche). Date d'écriture : 2026-12-11, avant le premier lancement.

## Ce qui est régénéré

Dans le conteneur `replab-17552893` (Python 3.10.6, versions du README section 5 pour `my-virtenv-py310`, `build.log`), sans réseau, sur une copie du paquet :

1. `Empirical-Application/empirical-application.py` (commande du paquet `empirical-application.sh`, sans l'activation conda, remplacée par l'image) : Tables 1, 2, 12, 13 (`Table1.txt`, `Table2.txt`, `Table12.txt`, `Table13.txt`), p-valeurs de la section 5 (`p-values-empirical-applicaiton.txt`), Figures 8 à 12 (`Figure8.eps` … `Figure12.eps`).
2. `Figures6-7/figures6-7.py` (`figures6-7.sh`) : Figures 6 (a à f) et 7 (`Figure6-(a).eps` … `Figure7.eps`).

## Ce qui n'est pas régénéré (décidé d'avance, dit au rapport)

Tables 3 à 10 (6 à 48 h sur 68 à 2720 cœurs selon le README, ou 12 à 20 h pour les extraits « partiels ») et Table 11 (40 h) : leurs fichiers livrés ne sont ni régénérés ni comparés. La couverture est donc *régénération partielle*. Figures 1 à 5 et Tables 14 à 16 ne sont pas produites par le code du paquet (README, introduction).

## Critère

Le paquet n'annonce aucune tolérance. Ses sorties sont du texte (tables LaTeX arrondies, p-valeurs arrondies) et des figures EPS : aucun CSV ni JSON, donc comparaison **octet par octet** (`cmp`, `sha256sum`), comme tranché à la revue n° 5.

- `.txt` : identique à l'octet, sans exception.
- `.eps` : identique à l'octet, sauf la ligne `%%CreationDate:` (date par nature, nommée au rapport, hors verdict). Le contrôle est `diff` : toute autre ligne différente est un écart.
- Tout écart au-delà fait un *divergent* ; le rapport donne chaque écart et son ordre de grandeur (pour les tables : différence entre valeurs lues).
- Le README prévient que `np.argsort()` peut varier selon la plateforme : cela n'est pas une exception au critère.
- Une exécution qui échoue (code non nul, fichier non produit) laisse le fichier correspondant non comparé, dit au rapport ; pas de correction de code avant d'avoir consigné l'échec tel quel.

## Portée

*paquet* : les fichiers livrés sont régénérés par le code. Aucune lecture de l'article pour ses nombres.
