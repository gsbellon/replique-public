# Rapport zenodo-25846776 — état : publiable

Verdict : **reproduit** — portée : **paquet**

Couverture : *régénération* limitée — trois CSV sur les neuf que le mode `validation` compare sont réellement réécrits par des scripts du paquet (`conditional.csv`, `enumerated.csv`, `stress.csv`) et sont identiques à l'octet aux fichiers livrés ; les six autres (`*36.csv`) sont recopiés depuis `reference/` par `reproduce.py` avant les scripts et ne comptent pas comme régénérés ; les modes `extension` et `full` (données UCI à fournir séparément) ne sont pas exécutés, donc les tables S6 issues de ces données ne sont pas régénérées. Les contrôles internes du paquet (`check`, `verify.py`, `compare36.py`) passent.

Critère de *reproduit* : `CRITERE.md`, commité avant toute exécution (commit b216ea6) ; il nomme d'avance les trois commandes, l'exclusion des modes à données externes et la règle de ne compter comme régénéré que ce qu'un script réécrit. Tolérance du contrat (`--rtol 1e-6 --atol 1e-9`). Le paquet annonce la sienne dans `code/compare36.py` : comparaison exacte (`check_exact=True`), hors colonnes de temps ; plus stricte que le contrat. Le verdict repose sur le critère du contrat, sans rien écarter (aucune colonne de temps n'a eu à l'être : les trois fichiers régénérés n'en ont pas).

## Paquet

- Zenodo 25846776, « Replication package for Exact algorithms and robust record partitioning for capped sequential allocation under order uncertainty », version 3.6, publié le 2026-12-31, logiciel, accès ouvert, trois créateurs (`FICHE.md`, `fiche_zenodo.json`). Aucun article lié dans la fiche : portée *article* non revendiquée.
- Choix : dépôt récent, recherche consignée dans `rapports/zenodo-recherche-20270101/` (deux requêtes en 429, une exploitable), aucun DOI de revue trouvé. Le choix ne regarde pas les noms.
- Archive : `CAOR_V36_Checked_Zenodo.zip`, MD5 `6d81dd96a26383cfd8ed363bbe172e94` (`fiche_zenodo.json`, `telechargement.log`). Langage : Python, bibliothèque scientifique épinglée (`code/requirements.txt`).

## Environnement

- sd-92569, podman sans root, `--network none`, sans capacité, racine en lecture seule, copie du paquet montée en écriture (`lance_tout.sh`). Image de base `python:3.12.16-slim-bookworm@sha256:139b4d7d7a59d354cc889099e972f4b3e1652b71ee03209024e74c76660d8ac7` (`Containerfile`, `image_base.log`) ; paquets en versions exactes, relevés dans `run_total.log` : numpy 2.3.5, pandas 2.2.3, scipy 1.17.0, matplotlib 3.10.8, Python 3.12.16.
- Image construite `b181409f6a9e…`, archivée `~/images/zenodo-25846776.tar`, sha256 `2b955b3f89b7474bbcb5999f25ffd7c9174b502862a76f02a7a618c01bd5c30d` (`run_total.log`).

## Commandes

- Téléchargement et lecture du README : `telecharge_extrait.sh`, `telechargement.log`, `readme.log`.
- Construction et exécutions, détachées : `lance_tout.sh` (appel dans son en-tête) ; dans l'ordre `python reproduce.py check`, `python reproduce.py validation --output independent`, `python reproduce.py render --output figures`, chacune une fois, assertions actives. Codes 0, 0, 0 ; durées 2 s, 97 s, 24 s (`run_total.log`, journaux `logs/1_check.log`, `logs/2_validation.log`, `logs/3_render.log`).
- Comparaison : `scp bin/compare_csv.py rapports/zenodo-25846776/compare.sh sd-92569:work/z25846776/` puis `bin/capture.sh rapports/zenodo-25846776/compare.log 'cd ~/work/z25846776 && sh compare.sh'`. Le code de sortie final de `compare.log` est 1 : il vient du dernier `grep -vc` du script, qui compte zéro ligne non « OK » (le code de `grep` vaut 1 quand il n'y a aucune ligne) ; chaque comparaison a un code 0 (`compare.log`, lignes 4 à 30).

## Résultats

1. **Intégrité** : `sha256sum -c SHA256SUMS` avant (`logs/0_sha256_avant.log`) et après (`logs/4_sha256_apres.log`), code 0, aucune ligne non « OK » (`compare.log`, lignes 38 à 40 ; `run_total.log`). Aucun fichier livré n'est modifié.
2. **`check`** : « Package integrity OK », `verify.py` « OK: data shapes, units, cut-count advantages, monthly aggregation and rounding limits. » (`logs/1_check.log`, lignes 1 à 3), puis les sorties de `witness36` et `summary36`, code 0.
3. **`validation`** : code 0, « Completed validation in /work/independent » ; les contrôles de `verify.py` et des scripts affichent « OK » ; `compare36.py` annonce « rows agree » pour les neuf fichiers (`checks36` 1 320 lignes, `end36` 300, `gaps36` 1 540, `large36` 720, `rolling36` 6 912, `sweep36` 3 500, `stress` 72, `conditional` 1 540, `enumerated` 204 ; `logs/2_validation.log`, fin).
4. **Comparaison par le comparateur commun** (`bin/compare_csv.py --rtol 1e-6 --atol 1e-9`, `reference/` contre `independent/`) : `RESULTAT: identique` pour les neuf fichiers, dont les trois régénérés (`compare.log`, lignes 4 à 12) ; les six copiés sont comparés pour mémoire (lignes 13 à 30). Écart maximal : aucun. `sha256sum` : `conditional.csv`, `enumerated.csv`, `stress.csv` identiques à l'octet à ceux du paquet (`compare.log`, lignes 32 à 37).
5. **`render`** : code 0, « Completed render in /work/figures » (`logs/3_render.log`). Il recopie les CSV de `reference/` puis produit figures PDF et PNG et fragments `.tex` : les PDF et PNG ne se comparent pas (hors verdict) ; le paquet ne livre aucun `.tex` ni PDF à comparer (`find pkg -name '*.tex' -o -name '*.pdf'` sur l'exécuteur : vide, utilisateur `replab`). Ces sorties ne sont pas comptées dans la couverture.

Aucun écart au-delà du critère sur ce qui a été régénéré : verdict proposé **reproduit**, portée **paquet**.

## Limites

- Portée *paquet* : les nombres de l'article ne sont pas lus ni comparés.
- La régénération ne porte que sur `conditional.csv`, `enumerated.csv`, `stress.csv` ; le reste de l'étude (tables issues des archives UCI `bike.zip` et `seoul.zip`, modes `extension` et `full`) n'est pas refait : ces archives ne sont pas dans le paquet et la sortie réseau d'un paquet inconnu est limitée aux dépôts nommés. Ce rapport ne dit rien de ces sorties.
- Les six fichiers `*36.csv` comparés « identique » sont les copies du paquet lui-même : leur identité ne prouve rien de plus.
- Une exécution de chaque commande, un seul environnement ; les durées (2, 97, 24 s) ne sont pas un résultat.
