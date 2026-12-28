# Relecture de zenodo-25165100 (relecteur, 2026-12-13)

État : le rapport reste `brouillon`.

## Conforme

- Critère écrit et commité avant exécution (`CRITERE.md`, 68dd2e2) ; c'est celui du 6 ter (`--rtol 1e-6 --atol 1e-9`, le paquet n'annonce aucune tolérance) ; aucune exception ajoutée après coup. Les PNG sont nommés hors verdict.
- Les trois écarts du tableau se retrouvent dans `compare.log` (lignes 57-59) ; les écarts relatifs recalculés (1,1·10⁻⁶ ; 2,7·10⁻⁶ ; 9,8·10⁻⁶) sont exacts. Le verdict *divergent* suit du critère : un écart suffit.
- Codes de sortie, 405 s, contrôle `eb71_verify` : conformes à `run_total.log`. Pas d'intention prêtée, pas de mot interdit. NOTIFICATION.md présente, adresse sourcée (`readme.log`).

## Objections

1. **Décompte faux.** Le rapport (l. 5 et 28), `FICHE.md` (l. 5) et `NOTIFICATION.md` (« 25 of the 26 CSV/JSON result files ») disent 25 fichiers identiques sur 26. `compare.log` donne 24 « RESULTAT: identique » et 1 « differe » : 25 fichiers comparés, 24 identiques (hors les deux PNG sans homologue). La liste nominative de la l. 28 compte elle aussi 24 fichiers. Un relecteur ne corrige pas un nombre : l'auteur doit corriger le décompte (rapport, fiche, notification) avec la commande qui le produit (par exemple `grep -c identique compare.log`), puis réinscrire.
2. **Ligne de verdict non canonique** : la ligne 3 est « Verdict proposé : … ». Attendu : `Verdict : **divergent** — portée : **paquet**`. Pas d'autre ligne commençant par « Verdict ». Le « Couverture » sous le verdict est à garder.
3. Question de fond à signaler à la revue (non bloquante ici) : des écarts de 10⁻⁸ en absolu, causes non établies, font un *divergent* sous le critère du 6 ter ; la notification est donc correcte au regard du contrat, mais l'auteur a lui-même signalé l'opportunité d'une règle de tolérance inter-plateformes.
