# Critère de *reproduit* — zenodo-18589897 (écrit le 2026-12-09, avant toute exécution et toute comparaison)

Paquet : « An Empirical Framework for Many-to-One Matching Markets » (Quantitative Economics), un script R
`simulations_manytoone.R`, cinq tables `.tex` livrées (Tableau 1, 2A moyennes et écarts types, 2B moyennes et écarts types).

**Critère.** Celui du contrat (article 6 ter) : chaque valeur numérique régénérée égale la valeur livrée à un millionième près
en valeur relative (`--rtol 1e-6`), un milliardième en valeur absolue près de zéro (`--atol 1e-9`) ; tout le reste (structure,
nombre de lignes et de colonnes, texte) est identique. Le paquet n'annonce aucune tolérance propre (README lu : aucune).
Comparateur : `bin/compare_csv.py --rtol 1e-6 --atol 1e-9`, après conversion de format des `.tex` en CSV par
`tex_vers_csv.py` (conversion seule, qui ne juge rien).

**Ce qui change par nature, hors verdict.** La seconde ligne de commentaire de chaque `.tex` (horodatage xtable « % Fri Jan 16 … »)
et la ligne « % latex table generated in R … by xtable … » : elles ne sont pas comparées (le convertisseur ignore les lignes `%`).
Les durées imprimées par `proc.time()`. Rien d'autre n'est écarté.

**Exécution partielle, décidée d'avance.** Le README annonce 3 à 14 jours sur 24 cœurs ; l'exécuteur a 8 cœurs : l'exécution complète
n'est pas faisable. Le code livré est exécuté sans autre modification que celles de `fabrique_sous_ensemble.py` (chemin, 8 cœurs au lieu de 24,
et tailles d'échantillon réduites : Tableau 1 n = 20 à 1000 au lieu de 20 à 5000 ; Tableaux 2A et 2B n = 100, 200, 500 au lieu de 100 à 5000).
Les réplications (200 pour le Tableau 1, 100 pour 2A, 50 pour 2B) et leurs graines (`set.seed(x)`, x = numéro de réplication) sont celles du paquet.
Sont donc comparées : Tableau 1 lignes n = 20, 50, 100, 200, 500, 1000 et « Limit » ; Tableaux 2A et 2B lignes n = 100, 200, 500.
Les lignes n = 2000 et 5000 (Tableau 1 et Tableaux 2) ne sont pas régénérées : le rapport le dit, sans prétendre à elles.
Un seul écart au-delà du critère sur les lignes comparées fait un *divergent*.
