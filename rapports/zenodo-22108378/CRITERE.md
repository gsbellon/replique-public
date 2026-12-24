# Critère de *reproduit* — zenodo-22108378 (écrit le 2026-12-21, avant toute exécution du paquet)

Portée visée : **paquet** (article 6 ter). La fiche Zenodo donne le nom de la revue (*Econometrica*, champ `journal`) mais aucun DOI d'article ni identifiant lié ; aucune prétention de portée *article*. Le README dit que tous les exhibits calculés de l'article sont à l'annexe D et sont produits par le paquet ; ils ne sont pas lus ici dans l'article.

Commande documentée (README.md du paquet, « Instructions to Replicators », option ligne de commande) : `Rscript code_final/00_main.R`, depuis la racine du paquet décompressé (`Replication package/`). Aucune modification du code ni des données. Environnement : R 4.3.2, paquets aux versions du `renv.lock` livré (option documentée « Exact version pinning », `renv::restore(lockfile = "renv.lock")`), restaurés à la construction de l'image.

Sorties de référence : le dossier `output_final/` livré (tableaux CSV et `.tex`, figures PNG/PDF, `run_log.txt`, `session_info.txt`) et les jeux simulés livrés de `data_simulated/` (que la commande régénère et écrase). Couverture visée : **régénération** (6 ter) — chaque fichier livré régénéré par la commande est comparé à sa copie livrée, conservée intacte dans `pkg/`.

Tolérance annoncée par le paquet : le README dit que les exhibits sont reproduits « à pleine précision rapportée » et que les jeux simulés peuvent différer d'un système à l'autre « de l'ordre de 1e-14 en valeur absolue », sans effet sur les exhibits. Cette phrase n'est pas une tolérance chiffrée applicable aux exhibits ; le **défaut du contrat** s'applique donc : `bin/compare_csv.py --rtol 1e-6 --atol 1e-9` pour chaque CSV (tableaux et jeux simulés), l'écart de 1e-14 annoncé par le README tombe dans ce critère.

Comparaisons :
- CSV (tous ceux de `output_final/` et de `data_simulated/`) : `bin/compare_csv.py --rtol 1e-6 --atol 1e-9`, un appel par fichier.
- `.tex` (tableaux 1, 6, 7, 8, 9, 10) : octet par octet (`cmp`), puis `diff` pour dire où ; aucun comparateur propre au dossier. Tout octet différent est un écart, que le rapport décrit.
- Figures PNG et PDF : images, non comparées par le verdict ; leur `sha256sum` est relevé à titre d'information seulement et le rapport le dit.

Hors verdict, nommés : `output_final/run_log.txt` (horodatages et durée, par nature) et `output_final/session_info.txt` (plateforme, système, fuseau, versions : relevés et montrés à côté de ceux du paquet, non jugés) ; les figures (images). Rien d'autre n'est écarté.

Verdict, fixé avant l'exécution :
- **reproduit** : la commande se termine par le code 0, chaque fichier CSV régénéré est identique à sa copie livrée aux tolérances ci-dessus, chaque `.tex` régénéré est identique à l'octet, et aucun fichier livré (hors liste « hors verdict ») n'est absent après l'exécution.
- **divergent** : la commande s'exécute mais au moins un CSV dépasse la tolérance, ou un `.tex` diffère d'un octet, ou un fichier livré n'est pas régénéré ; le rapport donne pour chaque fichier le nombre et l'ordre de grandeur des écarts.
- **inexécutable** : la commande documentée échoue ; erreur telle que le journal la donne ; une correction minimale et nommée éventuelle va en section « Hors paquet ».

Si les paquets installés par `renv::restore` ne peuvent pas être construits tels quels dans l'image, c'est un constat sur l'environnement, dit au rapport avec l'erreur, et l'on se rabat sur l'option par défaut du README (versions courantes de CRAN installées par `00_main.R`) seulement en le disant ; le verdict porte alors sur cet environnement, nommé.

Une seconde exécution (run2) dans les mêmes conditions mesure la variation d'exécution à exécution ; la première est celle du verdict.
