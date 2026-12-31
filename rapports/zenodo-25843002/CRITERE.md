# Critère de verdict — écrit avant toute exécution (article 6 ter)

Paquet : Zenodo 25843002 (`Myerson_Completion_Replication_v2.0.0_PUBLIC.zip`, MD5 `ad82a7cc…`, voir `telechargement.log`).
Portée : paquet. Couverture visée : régénération (journaux de référence et fichiers livrés régénérés et comparés).

Commande documentée (README.md, « Running the checks ») : `bash verify_quick.sh`, puis `bash reproduce_all.sh`, depuis la racine du paquet extrait.
Exécution : image verrouillée (voir `Containerfile`), sans réseau, sans capacité, racine en lecture seule, copie du paquet montée en écriture ; deux exécutions (run1 sert au verdict, run2 confirme).

Critère de *reproduit* :

1. `verify_quick.sh` et `reproduce_all.sh` sortent avec le code 0. Les scripts du paquet contiennent leurs propres `diff`, `cmp` et `grep` contre les fichiers livrés (valeurs attendues inscrites dans ses propres contrôles) ; l'échec de l'un d'eux est un écart.
2. La sortie standard de `reproduce_all.sh`, comparée au journal livré `full_verification_31Dec2026.log`, et celle de `verify_quick.sh`, comparée à `quick_verification_31Dec2026.log`, par `bin/compare_txt.py --rtol 1e-6 --atol 1e-9`, ne diffèrent par aucune valeur ni ligne, hors ce qui change par nature : durées (« seconds »), noms de dossiers temporaires aléatoires (`reproduced-xxxx`), et l'ordre des lignes de progression si des fils OpenMP les écrivent. Ces différences sont nommées au rapport, hors du verdict ; rien d'autre n'est écarté.
3. Aucun fichier livré du paquet n'est modifié par l'exécution (`diff -rq` entre la copie propre et run1, listé au rapport) ; les fichiers créés (`build/`, `tmp/`) sont énumérés.

Un seul écart hors de ces exceptions fait un *divergent* ; un échec de compilation ou d'exécution du paquet tel que livré fait un *inexécutable*, avec correction minimale nommée en « Hors paquet » si elle existe.
Tolérance : celle du contrat (`--rtol 1e-6 --atol 1e-9`) ; le paquet n'annonce pas de tolérance numérique, ses comparaisons sont exactes (octet par octet).
