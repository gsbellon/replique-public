# Relecture de zenodo-18589897 — 2026-12-10 (relecteur)

Le rapport reste `brouillon`. Deux objections, toutes deux de forme, qui ne touchent ni un écart mesuré ni le verdict. Le reste est conforme.

## Objections

1. **Le décompte « 57 valeurs comparées (30 moyennes, 27 écarts types) » n'a pas de commande.** Le rapport (section Résultats) le dit « compté dans `cmp/ref_table_2b_*.csv` sur l'exécuteur ». Aucune commande consignée ne produit ce décompte, et `compare.log` ne le donne pas. `NOTIFICATION.md` reprend le chiffre (« 6 of 57 »). Le contrat veut que chaque nombre ait sa commande.
   - Lancer un décompte par `bin/capture.sh` (par exemple `wc -l` et le nombre de colonnes des `cmp/ref_table_2b_*.csv`, ou une commande équivalente), consigner le log dans le dossier et le citer au rapport.
   - Si le décompte ne se retrouve pas, corriger le chiffre dans le rapport et dans la notification.
   - Vérification partielle : `livre_tables.log` montre 3 lignes × 9 colonnes pour `table_2b_sd`, soit 27. Le « 30 » des moyennes n'est pas vérifiable dans le dépôt.
2. **Ligne de verdict.** La troisième ligne est `Verdict proposé : **divergent** — portée : **paquet**`. La forme exigée est `Verdict : **divergent** — portée : **paquet**`. La ligne de couverture suit déjà en 7. Corriger la forme quand l'objection 1 est levée.

## Conforme

- Critère écrit avant l'exécution (`CRITERE.md`, commit 196e349). C'est celui du contrat (`--rtol 1e-6 --atol 1e-9`) et aucune exception n'a été ajoutée.
- Les six écarts du Tableau 2B correspondent à `compare.log` l. 11-18. Le verdict *divergent* en découle.
- L'adresse de `NOTIFICATION.md` correspond à `script_livre.log` l. 7. L'état « partiel » est dit partout.
- Aucune intention prêtée, aucun mot interdit. `FICHE.md` correspond au rapport.
- `NOTIFICATION.md` est présente, mais le rapport ne passe pas à `publiable` tant que l'objection 1 est ouverte.
