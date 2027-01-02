# Rapport zenodo-25888159 — état : publiable

Verdict : **reproduit** — portée : **paquet**

Couverture : *contrôles internes*. Le paquet vérifie les empreintes et dimensions de ses 34 tables livrées et recompte 30 valeurs annoncées ; les tables ne sont pas régénérées à partir de données brutes (le paquet dit que la reconstruction depuis les sources n'est pas démontrée, et ses scripts historiques exigent des données tierces absentes). Les six figures sont régénérées mais le paquet ne livre aucune image de référence : elles ne se comparent à rien, exécution seule, hors verdict.

Critère de *reproduit* : `CRITERE.md`, commité avant toute exécution (commit 05def98), non modifié. Tolérance propre du paquet, citée : `np.allclose(a, b, rtol=0, atol=1e-10, equal_nan=True)` (`code/verify_results.py`, ligne 20) ; empreintes SHA-256 et dimensions égales exactement. Hors verdict, nommé d'avance : durées, chemins, octets des PNG et SVG.

## Paquet

- Zenodo 25888159, « Reproducibility materials for protein-interaction network analysis of rare-variant evidence in autism spectrum disorder », version 1.0, licences par composant (`FICHE.md`, `fiche_zenodo.json`). Aucun DOI d'article dans la fiche : portée *article* non revendiquée, le manuscrit n'est pas lu. Dépôt récent : règle « dépôt récent » après recherches consignées (`rapports/zenodo-recherche-20270102/`, dossier de recherche) ; le choix ne regarde pas les noms.
- Archive `ASD_reproducibility_v1.0.zip`, MD5 `a57599764c49cd39cd567b215a1cfe22` conforme à la fiche (`telechargement.log`). Langage : Python.

## Environnement

- sd-92569, podman sans root, `--network none`, `--cap-drop all`, `no-new-privileges`, racine en lecture seule, copie du paquet montée en lecture seule, sorties dans un dossier séparé (`lance_tout.sh`).
- Image de base `docker.io/library/python:3.12.16-slim-bookworm@sha256:139b4d7d7a59d354cc889099e972f4b3e1652b71ee03209024e74c76660d8ac7` ; dépendances aux versions exactes de `requirements-results.txt` (`requirements.txt`) : numpy 2.3.5, pandas 2.2.3, matplotlib 3.10.8 ; Python 3.12.16 (`run_total.log`, lignes 66 à 75).
- Image `ea34c7fc0e37d482f6f289476878c9c945ef3d0436ea0d3aca5cce04e79178b6`, archivée `~/images/zenodo-25888159.tar`, sha256 `bc09825502d8a1eedb0bccfefb1df5f8eee1df4d9ee959ca12c476e91fa36120` (`run_total.log`, lignes 84-85).

## Commandes

- Exécution détachée : `bash bin/lance_detache.sh work/z25888159 lance_tout.sh run_total.log` (début 2027-01-02T04:02:46Z, fin 04:03:12Z). Trois commandes du README, chacune code 0 : `python -B code/verify_package.py` ; `python -B code/verify_results.py --json /out/verify_results.json` ; `python -B code/regenerate_figures.py --out /out/figures` (durées 0, 1 et 3 s ; `run_total.log`, `logs/`).
- Comparaison : `scp rapports/zenodo-25888159/compare.sh sd-92569:work/z25888159/` puis `bin/capture.sh rapports/zenodo-25888159/compare.log 'cd ~/work/z25888159 && sh compare.sh'` (code 0).

## Résultats (points du critère)

1. `verify_package.py` : code 0, `PASS: 92 packaged files verified (excluding root manifest only).` (`compare.log`, ligne 8).
2. `verify_results.py` : code 0, `"passed": 30, "total": 30`, les 30 contrôles `true` (`compare.log`, lignes 10 à 47) ; recompte indépendant par `grep -o ': true' out/verify_results.json | wc -l` : 30 vrais, 0 faux (`compare.log`, lignes 50-51).
3. `regenerate_figures.py` : code 0 ; six PNG et six SVG écrits (`compare.log`, lignes 53 à 66). Existence seulement.
4. Empreintes recalculées par `sha256sum` des 34 tables `results/` contre `table_index.csv` : 34 identiques, 0 différente (`compare.log`, ligne 5). Écart : aucun.
5. Paquet livré non modifié : `diff -rq pkg run` sans sortie, « pkg et run identiques » (`compare.log`, ligne 68).

Aucun écart au-delà du critère : verdict **reproduit**, portée **paquet**.

## Limites

- Portée *paquet* : les nombres du manuscrit ne sont pas lus ; aucun article paru n'est lié dans la fiche.
- Contrôles internes seulement : les tables livrées sont vérifiées par leurs propres empreintes (que le paquet livre lui-même, le recalcul par `sha256sum` n'y ajoute pas d'indépendance sur le contenu) et 30 recomptes ; aucune table n'est regénérée depuis des données brutes. Les 40 scripts de `code/historical/` et `code/verify_local_inputs.py` ne sont pas exécutés (données tierces absentes). Ce rapport ne dit rien de la reconstruction source-vers-résultats.
- Une exécution, un seul environnement (Python 3.12.16).
