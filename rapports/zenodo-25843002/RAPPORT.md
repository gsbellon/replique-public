# Rapport zenodo-25843002 — état : publiable

Verdict : **reproduit** — portée : **paquet**

Couverture : *régénération* — les deux commandes documentées du README (`verify_quick.sh`, `reproduce_all.sh`) sont exécutées ; leurs sorties sont comparées aux deux journaux de référence livrés, et les contrôles internes du paquet (`diff`, `cmp`, `grep`, sommes de contrôle, « All regenerated catalogs and certificates match the release bytes ») passent.

Critère de *reproduit* : `CRITERE.md`, commité avant toute exécution (commit ff59102). Le paquet n'annonce aucune tolérance numérique (comparaisons exactes) : défaut du contrat, `bin/compare_txt.py --rtol 1e-6 --atol 1e-9`, tout le reste identique. Hors verdict, nommé avant l'exécution : durées (« seconds »), noms de dossiers temporaires aléatoires (`reproduced-xxxx`), ordre des lignes de progression.

**Point tranché par le relecteur (2026-12-31).** Les chemins relèvent de ce qui change par nature (6 ter) ; le comparateur ne dénombre aucune représentation différente d'un nombre, et les 18 lignes concernées sont toutes des préfixes de chemin, vérifiées une à une dans `compare.log`. Verdict maintenu. Le critère écrit d'avance ne nommait pas le préfixe de chemin des commandes : les journaux livrés ont été produits avec des chemins relatifs (`./original/...`), l'exécution a appelé les scripts par un chemin absolu dans le conteneur (`/work/original/...`, `/usr/local/bin/python3`), d'où 18 lignes de `reproduce_all.sh` et 4 de `verify_quick.sh` qui diffèrent par ce seul préfixe. Les chemins sont, selon l'article 6 ter du contrat, ce qui change par nature ; le rapport les nomme donc hors verdict, mais signale qu'ils ne figuraient pas dans la liste du critère. Aucun nombre n'est concerné : voir plus bas.

## Paquet

- Zenodo 25843002, « Replication materials for The Limits of Myerson Completion: Exact Shapley–Shubik Power Representation Beyond Weighted Voting », version 2.0.0, publié le 2026-12-31, type logiciel, accès ouvert, MIT, un créateur (`FICHE.md`), aucun article ni identifiant lié dans la fiche (`fiche_zenodo.json`). Le README dit accompagner un article révisé, non lu : portée *article* non revendiquée.
- Choix : dépôt récent, une seule requête consignée (`rapports/zenodo-recherche-20261231b/req1.json`), aucun lien de revue vu. Aucune lecture des noms d'auteurs dans ce choix.
- Langages : C++17 (OpenMP) et Python 3 (bibliothèque standard), données incluses, aucun accès réseau à l'exécution. Le README prévient : « Running time depends on the computer. »

## Environnement

- sd-92569, podman sans root, `--network none`, sans capacité, racine en lecture seule, copie du paquet montée en écriture (`lance_tout.sh`). Image de base `docker.io/library/python@sha256:f0fa218d5b06f9b9235024fa061cde2cb141f726de52134471053d2d9b5324a3` (Python 3.13.18) plus g++ 4:12.2.0-3, gcc 4:12.2.0-3, make 4.3-4.1, libgomp1 12.2.0-14+deb12u1 de Debian bookworm, par apt (versions relevées : `run_total.log`, sortie de `dpkg -l`). Image construite : identifiant `aea27cd6a10f…`, archivée `~/images/zenodo-25843002.tar`, sha256 `c9c2e3140018e7c296c10d6460dae42e029619ad9eb099ba1dd0295670f5b196` (`run_total.log`).
- Archive : `Myerson_Completion_Replication_v2.0.0_PUBLIC.zip`, MD5 `ad82a7cc4637ca0761e8a1bb19cee862` (`fiche_zenodo.json`, `telechargement.log`).

## Commandes

- Téléchargement et lecture du README : `telecharge_extrait.sh` (appel en en-tête), `telechargement.log`, `readme.log`.
- Construction et exécutions : `lance_tout.sh` (appel dans son en-tête), détaché ; deux exécutions (`run1`, verdict ; `run2`, confirmation), chacune : `sha256sum -c SHA256SUMS`, `bash verify_quick.sh`, `bash reproduce_all.sh`. Codes : tous 0 (`run_total.log`, `compare.log` lignes 77 à 85). Durées : 451 s et 461 s par exécution (`run_total.log`).
- Comparaison : `scp bin/compare_txt.py rapports/zenodo-25843002/compare.sh sd-92569:work/z25843002/` puis `bin/capture.sh rapports/zenodo-25843002/compare.log 'cd ~/work/z25843002 && sh compare.sh'` (code 0).

## Résultats

1. **Contrôles internes du paquet** : `sha256sum -c SHA256SUMS` code 0 (aucune ligne non « OK » : `compare.log` ligne 88) ; `verify_quick.sh` code 0 ; `reproduce_all.sh` code 0, dans `run1` et `run2` (`compare.log`, lignes 78 à 85). La sortie de `reproduce_all.sh` conclut « Full exhaustive reproduction: PASS » et « All regenerated catalogs and certificates match the release bytes » (`logs/run1.2_full.log`, lignes 85 à 88, relues sur l'exécuteur).
2. **`reproduce_all.sh` contre `full_verification_31Dec2026.log`** (`compare_txt.py`) : 19 lignes diffèrent dans `run1` (`compare.log`, lignes 5 à 25), 19 dans `run2` (lignes 41 à 61). Aucune ne porte sur une valeur numérique au sens du critère : 18 lignes diffèrent par le préfixe de chemin de la commande (`./original/` contre `/work/original/`, `python3` contre `/usr/local/bin/python3`), dont 11 aussi par le nom du dossier temporaire aléatoire (`reproduced-m7nk6hbj` contre `reproduced-3axc3yf1` en `run1`, `reproduced-jiw4xs1j` en `run2`) ; une ligne par la durée : « PASS (19.1 seconds) » livré contre « PASS (33.1 seconds) » (`run1`) et « (33.3 seconds) » (`run2`), hors verdict. Le comparateur compte « représentations différentes d'un même nombre : 0 ». Toute autre ligne du journal livré, décomptes compris, est identique : elle ne figure pas dans la liste des différences.
3. **`verify_quick.sh` contre `quick_verification_31Dec2026.log`** : 4 lignes diffèrent dans chaque exécution, toutes par le préfixe de chemin de la commande (`compare.log`, lignes 28 à 31 et 64 à 67) ; rien d'autre.
4. **Fichiers** : `diff -rq` entre le paquet livré et chaque copie exécutée : seuls ajoutés `original/build`, `original/code/__pycache__`, `simple5_6/tmp` (`compare.log`, lignes 36 à 38 et 72 à 74). Aucun fichier livré n'est modifié.
5. **Variation d'une exécution à l'autre** : les listes de différences de `run1` et `run2` ont les mêmes 19 lignes, aux noms de dossier temporaire et à la durée près (`compare.log`, lignes 5 à 25 et 41 à 61).

Aucun écart au-delà du critère sur une valeur : verdict proposé **reproduit**, portée **paquet**, couverture **régénération**.

## Limites

- Portée *paquet* : les nombres de l'article révisé ne sont pas lus ni comparés.
- La comparaison des catalogues et certificats régénérés aux octets livrés est faite par les scripts du paquet (« match the release bytes »), non par un comparateur du projet : `compare_txt.py` ne porte que sur les journaux. Cette partie relève des *contrôles internes*.
- Deux exécutions dans le même environnement ; la stabilité entre machines n'est pas mesurée. Les programmes de recherche exhaustive ne sont pas refaits indépendamment : le README note que les deux programmes ont été écrits dans la même enquête assistée par IA.
- La durée n'est pas un résultat : 33 s ici contre 19,1 s dans le journal livré, avec une machine chargée (charge 16 sur 8 cœurs).
