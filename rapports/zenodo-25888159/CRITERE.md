# Critère de *reproduit* — zenodo-25888159 (écrit avant toute exécution)

Paquet : Zenodo 25888159, « Reproducibility materials for protein-interaction network analysis of rare-variant evidence in autism spectrum disorder » (`ASD_reproducibility_v1.0.zip`, MD5 conforme à la fiche : `telechargement.log`). Python 3.12, `requirements-results.txt` (numpy 2.3.5, pandas 2.2.3, matplotlib 3.10.8).

## Périmètre exécuté
La route « résultats seuls » du README, seule exécutable : `python -B code/verify_package.py`, `python -B code/verify_results.py --json <sortie>`, `python -B code/regenerate_figures.py --out <dossier>`. Les 40 scripts de `code/historical/` ne sont pas exécutés : le paquet dit lui-même (README, `docs/REPRODUCIBILITY_SCOPE.md`) qu'ils exigent des données tierces non incluses, ne tournent pas tels que livrés et que la reconstruction complète depuis les sources n'est pas démontrée. `code/verify_local_inputs.py` n'est pas exécuté : sans entrées tierces, il n'a rien à comparer.

## Sortie de référence et couverture visée
*Contrôles internes* : les 34 tables `results/S01…S34` livrées sont la référence ; le paquet en vérifie les empreintes et dimensions (`table_index.csv`, `manifest.csv`) et en recompte 30 valeurs annoncées (`verify_results.py`). Aucune de ces tables n'est régénérée à partir de données brutes. Les figures sont régénérées mais le paquet ne livre aucune image de référence (aucun PNG ni SVG dans l'archive) : elles ne se comparent à rien ; leur génération est une exécution seule, hors verdict.

## Critère
Le paquet annonce sa propre tolérance : `verify_results.py` compare avec `np.allclose(a, b, rtol=0, atol=1e-10, equal_nan=True)` (ligne 20). C'est elle qui s'applique aux valeurs numériques recomptées, citée ainsi ; les empreintes SHA-256 et les dimensions s'égalent exactement. *Reproduit* si et seulement si : (1) `verify_package.py` sort avec le code 0 et affiche `PASS` ; (2) `verify_results.py` sort avec le code 0 et ses 30 contrôles sont tous vrais ; (3) `regenerate_figures.py` sort avec le code 0 et écrit six figures en PNG et en SVG (existence seulement). En plus, le rapport recompte indépendamment, par `sha256sum`, les empreintes des 34 tables contre `table_index.csv`. Un seul contrôle faux, un code non nul ou une empreinte différente fait un *divergent* ; un échec avant tout contrôle (dépendance, import) fait un *inexécutable*.

Portée : **paquet**. Le rapport ne dit rien de la science de l'article, qui n'est pas lié par un DOI dans la fiche.

## Ce qui change par nature, hors verdict
Durées, chemins d'exécution, horodatages éventuels ; octets des PNG et SVG (rendu dépendant des bibliothèques), non comparés faute de référence.

## Environnement
Image de base désignée par empreinte, dépendances en versions exactes du paquet, versions résolues relevées, image archivée sur l'exécuteur. Exécution sans réseau, racine en lecture seule, copie du paquet seule montée en écriture.
