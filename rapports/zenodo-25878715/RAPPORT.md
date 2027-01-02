# Rapport zenodo-25878715 — état : publiable

Verdict : **reproduit** — portée : **paquet**

Couverture : *contrôles internes* pour l'essentiel (le paquet vérifie ses propres valeurs attendues, et les valeurs que son README annonce sont retrouvées dans les sorties), *régénération* pour un seul fichier, `astra/results.json` (régénéré et comparé au livré). Le paquet ne livre aucun autre fichier de résultats homologue des sorties (`results/`, `figures/` sont créés par l'exécution). Les volumes PDF, sous licence tierce et absents du paquet, ne sont pas exécutés : les régénérations de `data/*.csv` qui en dépendent ne sont pas couvertes, et ce rapport ne dit rien d'elles.

Critère de *reproduit* : `CRITERE.md`, commité avant toute exécution (commit eaf1487), addendum commité avant la seconde exécution (ff57bab) sans changement du critère. Tolérance du contrat (`--rtol 1e-6 --atol 1e-9`) ; le paquet n'annonce de tolérance que pour `coherence_refit.py`, non exécuté. Hors verdict, nommé d'avance : les figures (aucune livrée).

## Paquet

- Zenodo 25878715, « Topic discovery and historical counts in the Eyüp court registers — replication code and derived data », version 19.0.0, licence cc-by-4.0, deux créateurs (`FICHE.md`). Aucun DOI d'article dans la fiche : portée *article* non revendiquée, l'article n'est pas lu. Dépôt récent (manuscrit non paru) : le choix est celui de la règle « dépôt récent » (recherches : `rapports/zenodo-recherche-20270101c/`, dossier de recherche) ; il ne regarde pas les noms.
- Archive `2027-01-02-eyup-replication-v19.zip`, MD5 `1e56cc243e37fc21adebd9dfad1afd46` conforme à la fiche (`telechargement.log`). Langage : Python.

## Environnement

- sd-92569, podman sans root, `--network none`, `--cap-drop all`, `no-new-privileges`, racine en lecture seule, copie du paquet montée en écriture (`lance_tout.sh`).
- Image de base `docker.io/library/python:3.12.16-slim-bookworm@sha256:139b4d7d7a59d354cc889099e972f4b3e1652b71ee03209024e74c76660d8ac7` ; dépendances aux versions exactes de `refit_requirements.txt` du paquet (`requirements.txt`) : numpy 2.3.5, scipy 1.16.3, scikit-learn 1.7.2, pandas 2.3.3, matplotlib 3.10.6, openpyxl 3.1.5, threadpoolctl 3.5.0, gensim 4.4.0, PyMuPDF (versions résolues complètes : `run2_total.log`). Python 3.12.16 dans l'image, alors que les auteurs annoncent avoir testé sous 3.13.9 (README : « 3.10 or newer ») : écart d'environnement nommé, sans effet constaté sur le critère.
- Image `fcb4213298c60e2375ea54b7231fa43080f7d9d2692ccd1305177b7753103854`, archivée `~/images/zenodo-25878715.tar`, sha256 `d9ddc20c646a373cfcdeb4194d353cfa01e82cc41b4b1890ba7c3de4fbed533e` (`run2_total.log`).

## Première exécution (mon erreur d'environnement)

Première exécution (`run1_total.log`, `run1_logs/`) : huit commandes sur neuf sortent avec le code 0 ; `python linebreak_check.py` sort avec le code 1, `ModuleNotFoundError: No module named 'fitz'` (`run1_logs/7.log`). J'avais omis PyMuPDF et gensim de l'image, à tort : le README (ligne 64) documente l'installation de `refit_requirements.txt` en entier. L'échec vient de mon environnement, non du paquet. Addendum au critère commité avant toute nouvelle exécution ; image reconstruite ; rien de run1 ne sert au verdict.

## Commandes

- Exécution détachée : `bash bin/lance_detache.sh work/z25878715 lance_tout.sh run_total.log` (début 2027-01-02T00:00:50Z, fin 00:01:36Z). Neuf commandes documentées du README, chacune sortie avec le code 0 : `python check.py --output results` ; `python astra/rescore.py` ; `python astra/rescore.py --intervals --out results/astra.json` ; `python register_intervals.py` ; `python partition_scores.py` ; `python blind_scores.py` ; `python linebreak_check.py` ; `python topic_quality.py` ; `python plot_figures.py --output figures` (durées de 0 à 3 s ; `run2_total.log`, `run2_logs/`).
- Comparaison : `scp bin/compare_json.py rapports/zenodo-25878715/compare.sh sd-92569:work/z25878715/` puis `bin/capture.sh rapports/zenodo-25878715/compare.log 'cd ~/work/z25878715 && sh compare.sh'`.

## Résultats (points du critère)

1. Codes de sortie et somme de contrôle : neuf commandes code 0 ; `sha256sum -c checksums.sha256` code 0 avant et après, tous les fichiers « OK » (`compare.log`, lignes 5 à 97).
2. `results/astra.json` régénéré contre `astra/results.json` livré : `bin/compare_json.py --rtol 1e-6 --atol 1e-9` : `RESULTAT: identique`, code 0 (`compare.log`, lignes 98 à 100). Écart maximal : aucun.
3. Valeurs annoncées par le README, chacune retrouvée par `grep -F -c` (compte 1 ; `compare.log`, lignes 101 à 138) : intervalles `[-6.7, 10.6]`, `[0.0, 20.6]`, `[-1.0, 16.8]`, `[-6.9, 2.7]` (`4.log`) ; `0.8319`, `742`, `0.440`, `0.301`, `0.487`, `0.389` (`7.log`) ; `188/200`, `0.940`, `113/140`, `0.807` (`8.log`) ; `154/201`, `104/201` (`6.log`) ; différence 5,3097… et intervalle 1,0204…–10,4167… de `rescore.py --intervals`, arrondis 5,3, 1,0, 10,4 (`3.log`). Aucune valeur absente ou différente. (Ces recherches établissent la présence des chaînes dans les journaux, non que chaque chaîne s'y trouve à l'endroit du nombre annoncé.)
4. Fichiers livrés non modifiés : `diff -rq pkg run` ne liste que `Only in run: figures` et `Only in run: results` (créés par l'exécution ; `compare.log`, lignes 139 à 142 ; code 1 de `diff` attendu). Les figures ne se comparent pas (aucune livrée), hors verdict.

Aucun écart au-delà du critère : verdict **reproduit**, portée **paquet**.

## Limites

- Portée *paquet* : les nombres d'un article ne sont pas lus. Le paquet n'est relié à aucun article paru dans la fiche.
- Pour l'essentiel, ce sont des contrôles internes : le paquet vérifie ses propres résultats conservés ; seul `astra/results.json` est régénéré et comparé à un fichier livré. Les volumes PDF sont hors paquet ; `extended_checks.py`, `coherence_refit.py`, la seconde commande de `topic_quality.py` et `--volumes` ne sont pas exécutés.
- Une exécution valide, un seul environnement (Python 3.12.16, non 3.13.9).
