# Rapport zenodo-25501463 — état : publiable

Verdict : **reproduit** — portée : **paquet**

Couverture : *contrôles internes* — le paquet ne livre aucun fichier de résultats ; il vérifie ses propres résultats recalculés contre 37 valeurs imprimées dans son manuscrit (dernière cellule du notebook). Aucun fichier livré n'est régénéré puis comparé : le rapport ne prétend pas à la couverture *régénération*.

Critère de *reproduit* : `CRITERE.md`, commité avant toute exécution (commit 872c9e7). Tolérance : celle du paquet, citée dans le critère (un résultat passe s'il, arrondi au nombre de décimales imprimées au manuscrit, égale la valeur imprimée ; source : dernière cellule de `notebooks/sma_oefa_replication.ipynb`, `np.isclose(round(c, k), p)`, texte reproduit dans `inspecte_nb.log`). Le défaut du contrat (1e-6) ne s'applique pas faute de valeur livrée à pleine précision. Hors verdict, nommés avant l'exécution : les figures PNG, `make_report.py` et `reporte_resultados.html`, `data_construction/`. Rien d'autre n'est écarté.

## Paquet

- Zenodo 25501463, « Replication package for: Many small fines or few large ones? Two Latin American enforcement agencies in the mining and energy transition », version 1.7.1, publié le 2026-12-21, type logiciel, accès ouvert, CC BY 4.0, créateurs « Authors withheld for peer review », aucun article ni identifiant lié (`fiche_zenodo.json`, `fiche_25501463.json` du dossier de recherche). Portée *article* non revendiquée : aucun article paru n'est lié ; le manuscrit n'est pas lu.
- Choix : quatre requêtes consignées (`rapports/zenodo-recherche-20261221/` : collections `ej-replication-repository` page 3 et `ectj-replication-repository` page 2, recherche Zenodo avec relation `isSupplementTo` — zéro résultat —, recherche « replication package python journal ») ; aucun paquet lié à un article paru par un DOI de revue et exécutable sans Matlab/Stata n'en est sorti (les paquets EJ/ECTJ lus étaient Matlab ou Stata, ou sans sortie à comparer : `liste_*.log`). Dépôt récent, donc. Aucune lecture des noms d'auteurs dans ce choix.
- Langage : Python 3.13 (notebook Jupyter), données incluses (CSV, GeoJSON), exécution sans accès réseau.

## Environnement

- sd-92569, podman sans root, `--network none`, sans capacité, racine en lecture seule, copie du paquet montée en écriture. Image `docker.io/library/python@sha256:1284ed9f6807edb3fb05db99bce501971395b964ea445bc6d19d4eb5712ffeb6` (Python 3.13.18), dépendances de `requirements.txt` du paquet en versions exactes (relevées par `pip freeze` : `build.log`) ; image construite archivée, `~/images/zenodo-25501463.tar`, sha256 `88dc1dcb721eaff6bebfa84f94f6223d0117663a3b8535dbafba4e22db712374`, identifiant d'image `7849a81bf269…` (`build.log`).
- Archive téléchargée du paquet : sha256 `76b7c1d527664db1e7d1daa7a45373daa4ca6e5e37b87f29f2729e3aa499e004` (`liste_25501463.log`, ligne 4) ; MD5 `f147ea4b5a49ca5d09448931bfedb8ce`, identique à celui de la fiche Zenodo (`md5_pkg.log`, `fiche_zenodo.json`).

## Commandes

- Construction : `lance_build.sh` (appel dans son en-tête), code 0, 57 s (`build.log`).
- Exécution : `lance_run.sh` (appel dans son en-tête), détachée le 2026-12-21 à 20:04:21Z, finie à 20:09:47Z : `jupyter nbconvert --to notebook --execute --inplace notebooks/sma_oefa_replication.ipynb` sur deux copies du paquet : `run1` code 0 en 163 s, `run2` code 0 en 163 s (`suivi3.log`, `run1_log.log`). `run1` est l'exécution du verdict.
- Extraction du contrôle final (lecture du JSON du notebook exécuté, sans l'exécuter) : `scp rapports/zenodo-25501463/extrait_final.py sd-92569:work/z25501463/` puis `bin/capture.sh rapports/zenodo-25501463/final_run1.log 'cd ~/work/z25501463 && python3 -I extrait_final.py run1/notebooks/sma_oefa_replication.ipynb'` (idem `run2` → `final_run2.log`).
- Variation d'une exécution à l'autre : `scp bin/compare_json.py bin/compare_csv.py rapports/zenodo-25501463/compare.sh sd-92569:work/z25501463/` puis `bin/capture.sh rapports/zenodo-25501463/compare.log 'cd ~/work/z25501463 && sh compare.sh'` (code 0).

## Résultats

1. **Exécution** : 47 cellules de code, 47 exécutées, 0 sortie d'erreur (`final_run1.log`, ligne 4).
2. **Contrôle final du paquet** : la dernière cellule affiche « All main results match the manuscript. » (`final_run1.log`, ligne 44) ; ses 37 lignes sont à `ok = True` (`final_run1.log`, lignes 7 à 43 ; décompte : `grep -c 'True$' rapports/zenodo-25501463/final_run1.log`, 37, établi par le moteur de recherche de la session sur le même motif). Même résultat pour `run2` (`final_run2.log`, 37).
3. **Ordre de grandeur des écarts au manuscrit** (valeur calculée contre valeur imprimée, tous dans l'arrondi de la décimale imprimée) : les plus grands écarts relatifs sont `Table A8: gap, Chile only minor charges (%)` : 16,29 calculé contre 16 imprimé (1,8 % relatif, 0,29 point) et `Table 3: poverty +1 SD (%)` : 26,55 contre 27 (1,7 %) ; viennent ensuite `Table 3: no. of infractions, +10% (%)` : 10,87 contre 11 (1,2 %) et `Table 5: gap in electricity (pp)` : 42,61 contre 43 (0,9 %) ; `Table 6: Chilean procedures in a programme (%)` : 44,68 contre 45 (0,7 %) ; les comptes (64 ; 2 930 ; 94 ; 2 067) sont exacts. Ces écarts sont ceux de l'arrondi du manuscrit à son nombre de décimales ; ils sont dans la tolérance du paquet, non dans celle du défaut du contrat, qui ne s'applique pas ici (voir le critère). Valeurs complètes : `final_run1.log`.
4. **Variation d'une exécution à l'autre** (hors verdict) : `run1` contre `run2` : 2 JSON et 14 CSV « identique » sous `--rtol 1e-6 --atol 1e-9`, 4 `.tex` et `paper_tables.md` identiques à `cmp`, 4 PNG de même sha256 (`compare.log`). Aucun fichier d'un seul côté.
5. **Hors verdict** : les figures PNG ne sont comparées à aucune figure livrée (aucune n'est livrée) ; `reporte_resultados.html` non produit ; `data_construction/` non exécuté (le README dit qu'il ne s'exécute pas tel que livré).

Les 37 contrôles du paquet passent : verdict **reproduit**, portée **paquet**, couverture **contrôles internes**.

## Limites

- Le paquet est publié le jour même de l'exécution (2026-12-21) et ne livre aucune sortie de référence : le verdict dit que les résultats recalculés correspondent à ce que le manuscrit imprime, au nombre de décimales imprimé, selon la tolérance du paquet ; il ne dit rien de la précision au-delà.
- Le manuscrit n'est pas lu ; la correspondance entre ses valeurs et les 37 constantes codées dans la dernière cellule n'est pas vérifiée par ce rapport. Le notebook et les données sont ceux du paquet, non modifiés.
- Deux exécutions dans le même environnement : la stabilité entre machines ou entre versions de bibliothèques n'est pas mesurée.
- Les créateurs sont masqués pour relecture par les pairs : aucune adresse d'auteur n'est établie ; sans objet pour un verdict non *divergent*.
