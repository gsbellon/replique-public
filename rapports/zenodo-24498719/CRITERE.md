# Critère de *reproduit* — zenodo-24498719 (écrit le 2026-11-25, avant toute exécution du paquet)

Portée visée : **paquet** (article 6 ter). La fiche lie l'article par un DOI de revue (10.1080/24748668.2026.2769735, *International Journal of Performance Analysis in Sport*) ; l'article n'est pas lu pour ses nombres : aucune prétention de portée *article*.

Commandes documentées (README.md, « Reproducing the results », variante (b) « Every estimate from the derived data », sur les données dérivées livrées) :
`python3 -m analysis.momentum.run_ijpas_r2 all` ; `... run_ijpas_r2 clipgrid indpooled` ; `... r2_crosscheck` ; `... r1_passes analyse` ; `... r1_heldout analyse` ; `... run_tracka_tables`. Les copies de fichiers préalables du README sont faites telles quelles. Le contrôle `pytest tests` est lancé en plus (contrôle interne).

Non exécuté, dit au rapport : la variante (c) (télécharge les événements bruts StatsBomb ; le conteneur n'a pas de réseau), donc `ijpas_r1_goals.json`, `ijpas_r2_timecourse.json`, `ijpas_r2_kickoff.json` ne sont pas régénérés ; la variante (a) (figures, images).

Sorties livrées comparées (référence = fichier du paquet dans `results/`) :
- `docs/ijpas_r2.json` ↔ `results/R2/ijpas_r2.json` (final, avec les parties du second examen) ;
- `docs/ijpas_r2_crosscheck.json` ↔ `results/R1/ijpas_r2_crosscheck.json` ;
- `docs/ijpas_r2_passes.json` ↔ `results/R1/ijpas_r2_passes.json` ;
- `docs/ijpas_r2_heldout.json` ↔ `results/R1/ijpas_r2_heldout.json` ;
- `docs/tracka_tables.json` ↔ `results/R2/tracka_tables.json`.

Tolérance annoncée par le paquet : aucune (le README dit « 0 disagreements » pour le contrôle croisé et « pixel-identical » pour les figures, sans tolérance numérique chiffrée). Critère appliqué : celui du contrat (6 ter) : `bin/compare_json.py --rtol 1e-6 --atol 1e-9`, tout le reste (chaînes, structure, clés, longueurs, valeurs manquantes) identique.

Hors verdict, nommé avant comparaison : les champs qui changent par nature, relevés dans les fichiers livrés par `champs_nature.log` (recherche des clés contenant time, elapsed, sec, date, path, host, version, stamp, dur, runtime) : la clé `date` (une occurrence) et les deux clés `versions` (versions de bibliothèques de l'environnement). Les quatre clés `time_trend` sont des résultats, pas des durées : elles comptent. Rien d'autre n'est écarté. Un seul écart au-delà du critère, hors ces trois clés, fait un *divergent*.
