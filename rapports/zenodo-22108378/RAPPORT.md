# Rapport zenodo-22108378 — état : publiable

Verdict : **reproduit** — portée : **paquet**

`Rscript code_final/00_main.R`, tel que livré, exécuté dans un conteneur sans réseau (R 4.3.2, paquets du `renv.lock` livré), se termine par le code 0 (deux fois) et régénère les 13 CSV de `output_final/` et les 10 CSV de `data_simulated/` : les 23 sont identiques aux fichiers livrés aux tolérances du critère (`--rtol 1e-6 --atol 1e-9`). Les 8 fichiers `.tex` régénérés diffèrent à l'octet des fichiers livrés, les huit à l'octet 14 de la ligne 1 ; la cause constatée est une seule : les fichiers livrés terminent leurs lignes par CR LF, les fichiers régénérés par LF seul (`caracterise_tex.log`). Depuis la précision du 6 ter du 2026-12-24, la fin de ligne n'est pas un écart : comparés par `bin/compare_txt.py` (`recompare.log`), les huit `.tex` sont identiques au critère, pour run1 et run2. Aucune valeur ne diffère.

Couverture : *régénération* : les tableaux et jeux de données livrés sont régénérés par la commande documentée et comparés ; les figures (images) ne sont pas comparées.

## Critère (écrit avant toute exécution : `CRITERE.md`, commit 34449c9)

Défaut du 6 ter pour les CSV : `bin/compare_csv.py --rtol 1e-6 --atol 1e-9`, un appel par fichier ; `.tex` : `cmp` (octet par octet) ; figures et `session_info.txt`, `run_log.txt` hors verdict, nommés. Le paquet n'annonce pas de tolérance chiffrée pour ses exhibits (le README parle de reproduction « à pleine précision rapportée » et d'écarts de l'ordre de 1e-14 sur les jeux simulés) : le défaut s'applique. Le critère n'a pas été modifié après l'exécution. Les fins de ligne n'étaient pas nommées d'avance parmi ce qui change par nature ; sous ce texte elles comptaient dans le verdict *divergent* du 2026-12-21. Le contrat (v2.9, 6 ter, 2026-12-24) dit désormais qu'un même nombre écrit autrement, fin de ligne comprise, n'est pas un écart : les `.tex` se comparent par `bin/compare_txt.py` (voir « Historique »). Le critère de `CRITERE.md` n'est pas modifié ; c'est le contrat qui a été précisé.

## Paquet

- Zenodo 22108378, « Testable Implications of Parametric Assumptions in Ordered Random Utility Models », publié le 2026-08-26, logiciel, accès ouvert, CC-BY-4.0, un fichier `Replication package.zip` (3 773 093 octets, MD5 `afa29a29ce4f6eea1ccfe7999f512d9c` vérifié : `telechargement.log`). Fiche : `fiche_zenodo.json` (champ `journal` : *Econometrica* ; aucun DOI d'article ni identifiant lié). Portée *paquet* seulement ; l'article n'est pas lu.
- Le README (`readme.log`) dit que le code simule toutes les données (aucune donnée externe), produit tous les exhibits de l'annexe D, et dure 5 à 10 minutes ; que les sorties livrées sont celles de l'exécution des auteurs (R 4.3.2, Windows 11).

## Environnement

- sd-92569, podman sans root. Image `replab-22108378` (`Containerfile`, `lance_build.sh`, `build.log`) : base `rocker/r-ver:4.3.2` par l'empreinte `sha256:8b25859fbf21a7075bbc2285ebfe06bb8a14dd83e4576df11ff46f14a8620636` (`image_base.log`), Ubuntu 22.04, R 4.3.2 ; paquets R restaurés par `renv::restore` depuis le `renv.lock` livré (100 paquets), puis vérifiés un à un contre le lockfile à la construction (aucun écart ; `build.log`, code de sortie du build 0) ; versions résolues relevées dans `build.log`. Image archivée `~/images/zenodo-22108378.tar`, sha256 `536dfcdc0204c55f2f56a79cfc9b2436dd13269680bbc36cd298b3af3bfd0065`, identifiant d'image `395b11a8a534a847c9bcd0f62f097447b3d95d61d9c1f208ab36200e603f83d7`.
- Exécution : `--network none --cap-drop all --security-opt no-new-privileges --read-only --tmpfs /tmp`, copies propres du paquet (`run1/`, `run2/`), `pkg/` intact ; lancement `bash bin/lance_detache.sh work/z22108378 lance_run.sh run_total.log`. run1 : code 0, 358 s ; run2 : code 0, 348 s (`run_total.log`) ; dernière ligne du journal de run1 : « Run completed. Total elapsed: 5.9 minutes » (`run1_log.log`).

## Résultats

Comparaison : `bin/capture.sh rapports/zenodo-22108378/compare.log 'cd ~/work/z22108378 && sh compare.sh'` (`compare.sh`).

- **CSV (23)** : `compare_csv.py` : « RESULTAT: identique » pour les 23 fichiers contre le livré, pour run1 et pour run2 (46 comparaisons) ; run1 contre run2 avec `--rtol 0 --atol 0` : identiques (23). Soit 69 lignes « identique » dans `compare.log`, aucune « differe ».
- **`.tex` (8)** : `table10_altruism_largest_v`, `table1a_risk_menus`, `table1b_altruism_menus`, `table6_altruism_ad_test`, `table6_risk_ad_test`, `table7_risk_mass_at0`, `table8_risk_largest_r`, `table9_altruism_mass_at0` : `cmp` livré/régénéré (`compare.log`) : code 1 pour chacun (« differ: byte 14, line 1 ») pour run1 et pour run2 ; run1 contre run2 : `cmp` code 0 pour les huit. Reprise sous le 6 ter du 2026-12-24 : `scp bin/compare_txt.py rapports/zenodo-22108378/recompare.sh sd-92569:work/z22108378/` puis `bash bin/capture.sh rapports/zenodo-22108378/recompare.log 'cd ~/work/z22108378 && sh recompare.sh'` : `bin/compare_txt.py --rtol 1e-6 --atol 1e-9`, « RESULTAT: identique », code 0, pour les huit fichiers, run1 et run2 (16 comparaisons).
- **Nature de l'écart** (`caracterise_tex.sh`, `caracterise_tex.log`) : livré : 48, 50, 50, 16, 16, 48, 48, 48 retours chariot (un par ligne) ; régénéré : 0. Octets : p. ex. `table6_risk_ad_test.tex` 336 livré, 320 régénéré, soit une différence d'un octet par ligne. `cmp` après suppression des CR : code 0 pour les huit. Ordre de grandeur de l'écart d'octets : 8 fichiers sur 8, un octet (CR) par ligne ; aucune différence de valeur ou de texte hors fin de ligne, que le contrat ne compte pas comme écart.
- **Hors verdict, nommés** : figures (6 PNG, 4 PDF) : `sha256sum` livré et régénéré tous différents (`compare.log`, section 3) ; les images ne se comparent pas (6 ter). `session_info.txt` : plateforme (Windows 11 / Ubuntu 22.04, locale, fuseau, BLAS), les douze paquets attachés ont les mêmes versions de part et d'autre ; la liste des espaces de noms chargés diffère par deux entrées, `ragg` 1.2.5 et `textshaping` 0.3.6, présentes dans la liste livrée et absentes de la liste régénérée (la liste régénérée a 44 entrées contre 46 ; cause non établie ; `compare.log`, section 4). `run_log.txt` : horodatages et durée (5,9 minutes contre 8,3 livrées).
- **Fichier en plus** : `Rplots.pdf`, écrit à la racine de la copie par l'exécution (périphérique graphique par défaut de R), absent du paquet livré ; aucun fichier livré n'est resté non régénéré (`compare.log`, section 5 : seule différence de liste, ce fichier).

## Ce que ce rapport ne dit pas

- Que les fins de ligne livrées viennent du système d'exploitation des auteurs (Windows, CR LF) est une explication probable ; **non testée** (aucune exécution sous Windows, aucune autre version de `kableExtra`). Le README dit que l'exécution des auteurs a eu lieu sous Windows 11 et que le code a été vérifié sous Ubuntu 24.04 ; il ne dit pas que les `.tex` y étaient identiques à l'octet.
- Les figures ne sont pas comparées, ni leur contenu.
- Le contenu mathématique de l'article n'est pas examiné. Le rapport ne dit rien des résultats de l'article lui-même.
## Historique

Rapport créé le 2026-12-21 avec le verdict *divergent*/paquet : le critère écrit avant exécution demandait l'identité à l'octet des `.tex`, et les fins de ligne (CR LF livrés, LF régénérés) étaient le seul écart ; le relecteur avait retenu ce critère tel qu'écrit. Ce verdict n'a jamais été notifié (aucun `ENVOI.md`) ni publié. Le 2026-12-24, le contrat (v2.9, 6 ter) a précisé qu'un même nombre écrit autrement, fin de ligne comprise, n'est pas un écart ; le rapport est repris sous cette précision (critère du contrat précisé le 2026-12-24, non un choix fait après coup par l'auteur du rapport) : *reproduit*. Les nombres et les journaux d'exécution sont inchangés ; s'ajoutent `recompare.sh` et `recompare.log`. La `NOTIFICATION.md` non envoyée est retirée du dossier (retrait au registre, entrée 3208) : elle ne s'écrit que pour un *divergent*.
