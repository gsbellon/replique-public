# Critère de verdict — zenodo-25537437 (écrit le 2026-12-23, avant toute exécution du paquet)

Portée visée : **paquet** (la fiche et le README disent que l'article est soumis, non paru ; aucun DOI de revue ; l'article n'est pas lu).

Commande documentée (README, « How to reproduce / R ») : `Rscript R/run_all.R` depuis la racine du paquet. « Base R only ; no external packages required. » Les sorties de référence livrées sont celles de `reference_outputs/` (README de ce dossier : « Re-running run_all.R from a clean directory should reproduce these files within numerical tolerance » — aucune tolérance chiffrée).

Critère : le défaut du contrat (6 ter), le paquet n'annonçant aucune tolérance chiffrée.

- Chaque CSV régénéré dans `outputs/` qui a un homologue dans `reference_outputs/` : `bin/compare_csv.py --rtol 1e-6 --atol 1e-9`.
- `outputs/numbers_for_paper.json` contre `reference_outputs/numbers_for_paper.json` : `bin/compare_json.py --rtol 1e-6 --atol 1e-9`.
- `outputs/mc_draws.csv` contre `reference_outputs/mc_draws.csv` : même comparateur, même tolérance (le README du dossier dit que c'est un sous-échantillon aléatoire de 20 000 tirages de graine fixe ; il est comparé tel quel).
- Tout le reste (texte, structure, valeurs manquantes) identique. Un seul écart au-delà fait un *divergent*.
- Hors verdict, nommés : les figures (PNG, PDF) ; les fichiers de `reference_outputs/` que `run_all.R` ne régénère pas (listés au rapport, par différence de listes) ; les durées affichées dans les logs.
- Couverture attendue : *régénération*.
- Les scripts Python (`verify.py`, `reproduce_S19_S25.py`) et le Stata (non exécutable ici : logiciel payant) ne font pas partie du verdict ; les scripts Python peuvent être lancés et leur sortie citée à titre d'information, sans entrer dans le critère.
- Addendum (2026-12-23, après la première exécution, avant toute comparaison) : la commande documentée échoue (`tests/test_coerenza.R` absent du paquet, `run_total.log`, `absence_tests.log`) ; le verdict sur le paquet tel que livré est *inexécutable*. Pour la section « Hors paquet », la correction nommée est `test_coerenza_stub.R` (copié en `tests/test_coerenza.R`, seize fonctions de test sans effet) ; la comparaison des sorties de la copie corrigée suit le critère ci-dessus, inchangé, et son résultat ne change pas le verdict.
- Environnement : `rocker/r-ver` par empreinte (R 4.3.2, déjà archivée pour zenodo-22108378) ; le paquet ne nomme pas de version de R. Aucun paquet R supplémentaire n'est installé.
