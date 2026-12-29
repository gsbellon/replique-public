# Rapport zenodo-25197372 — état : publiable

Verdict : **reproduit** — portée : **paquet**

`sh run_all.sh`, tel que livré, exécuté dans un conteneur sans réseau (Python 3.13.18, NumPy 2.5.5, SciPy 1.18.1, Matplotlib 3.11.2), régénère 17 fichiers de `outputs/`. Les 15 `.txt` comparés par `bin/compare_txt.py` (`--rtol 1e-6 --atol 1e-9`, `recompare.log`) sont identiques au critère, à une exception près : les huit durées affichées de `lp_one_size.txt` (de 2 s à 102 s), grandeur qui change par nature, nommée hors verdict par `CRITERE.md`. La représentation `np.float64(…)` d'un même nombre (`oracle.txt`) et le signe d'un zéro (`two_segment.txt`) ne sont plus des écarts depuis la précision du 6 ter du 2026-12-24 ; le comparateur les dénombre (une ligne chacun). Figures hors verdict.

Couverture : *régénération* : les sorties livrées de `outputs/` sont toutes régénérées par l'exécution complète de `run_all.sh` (aucune étape écartée) et comparées.

## Critère (écrit avant toute exécution : `CRITERE.md`, commit 71bf57f)

Critère par défaut du 6 ter : chaque valeur numérique régénérée égale la valeur livrée à 1e-6 en valeur relative (1e-9 en valeur absolue près de zéro) ; tout le reste (texte, structure) identique. Le paquet n'annonce aucune tolérance pour la comparaison de ses sorties. Les sorties étant des `.txt`, la comparaison est `cmp` (octet par octet, 5 bis), commande dans `compare.sh`. Le critère n'a pas été modifié après l'exécution. Les durées affichées sont, selon `CRITERE.md`, nommées hors verdict ; les deux autres natures d'écart ci-dessous (représentation d'un nombre, signe d'un zéro) n'étaient pas nommées d'avance et comptaient dans le verdict *divergent* du 2026-12-14 ; sous la précision du 6 ter du 2026-12-24 (voir « Historique »), ce ne sont plus des écarts. PDF et PNG ne se comparent pas (6 ter) : hors verdict.

Une erreur de `CRITERE.md` est corrigée ici : il compte 14 fichiers `.txt` livrés ; il y en a 15 (`compare.log`, `ecarts.log` : 17 fichiers comparés avec le PDF et le PNG). Cela ne change ni la liste ni le critère.

## Paquet

- Zenodo 25197372, « Replication package: Calibrating products of arbitrarily dependent p-values over data-selected subsets », v1.0.1, publié le 2026-12-14, logiciel, accès ouvert, licence MIT, un fichier `replication_package_v1.0.1.zip` (85 336 octets, MD5 `5221910ebd761f0820076db6995838f0` vérifié : `telechargement.log`). Fiche : `fiche_zenodo.json`.
- La fiche ne lie aucun article paru par un DOI de revue (elle cite deux travaux antérieurs, non l'article du paquet). Portée *paquet* seulement ; l'article n'est pas lu.
- Dépendances : le paquet ne donne que des bornes basses (`numpy>=2.0`, `scipy>=1.11`, `matplotlib>=3.7`) et dit « tested: Python 3.13 ». Versions exactes choisies : celles que résout `pip` sur Python 3.13 le 2026-12-14 (`resolve.log`), écrites dans `requirements.txt`.

## Environnement

- sd-92569, podman sans root. Image `replab-25197372` (`Containerfile`, `lance_build.sh`, `build.log`) : base `python:3.13-slim-bookworm` par l'empreinte `sha256:1284ed9f6807edb3fb05db99bce501971395b964ea445bc6d19d4eb5712ffeb6` (`image_base.log`) ; versions résolues : `build.log` (contourpy 1.4.0, cycler 0.12.1, fonttools 4.69.1, kiwisolver 1.5.1, matplotlib 3.11.2, numpy 2.5.5, packaging 26.4, pillow 13.0.0, pyparsing 3.3.3, python-dateutil 4.0.0, scipy 1.18.1, tzdata 2026.6). Image archivée `~/images/zenodo-25197372.tar`, sha256 `d0fd902840e095f05f892f18dcd105a2718389ef6e09f64532346d0f9a3f2a74`, identifiant d'image `8ee95c06e45fcbddee038d8b00159d701856f80e56430405799eb12f034fa703` (`build.log`).
- Exécution : `--network none --cap-drop all --security-opt no-new-privileges --read-only --tmpfs /tmp`, copie propre du paquet (`run/`), `pkg/` intact, 8 cœurs (`run_total.log` l. 2) ; lancement `bash bin/lance_detache.sh work/z25197372 lance_run.sh run_total.log` ; script exécuté dans le conteneur : `run_in.sh`, qui lance `run_all.sh` livré. `run_all.sh` : code 0, 1 329 s ; conteneur : code 0, 1 332 s (`run_total.log`). Des avertissements `RuntimeWarning: invalid value encountered in scalar multiply` de SciPy figurent dans `run_total.log` ; le paquet ne les mentionne pas.

## Résultats

Comparaison : `compare.sh` (lancé en fin de `lance_run.sh`) ; sortie : `compare.log`. Décomptes : `bin/capture.sh rapports/zenodo-25197372/ecarts.log 'cd ~/work/z25197372 && sh ecarts.sh'` → 17 fichiers comparés, 12 identiques (`cmp`), 5 différents. Les 15 fichiers `outputs/*.txt` livrés ont tous un homologue régénéré ; aucun fichier livré n'est resté non écrit.

- **Identiques à l'octet (12)** : `calibrate_power.txt`, `check_m3.txt`, `costly_breakdown.txt`, `fail_probe.txt`, `lower_bound.txt`, `one_size_check.txt`, `sharp.txt`, `single_ramp.txt`, `two_level.txt`, `twoslope_check.txt`, `vww_analytic.txt`, `vww_check.txt`.
- **Différents (3 `.txt`)** :
  1. `outputs/lp_one_size.txt` : huit lignes diffèrent (lignes 1 à 6, 8 et 9 : `diff` dans `compare.log`) ; la seule différence est la durée finale de chaque ligne (« 17 s » livré, « 30 s » régénéré, etc.). Après retrait de cette durée (`sed 's/ [0-9][0-9]* s$//'`), `cmp` : identique (`ecarts.log`). Une durée change par nature : nommée, hors verdict (`CRITERE.md`).
  2. `outputs/oracle.txt` : trois lignes (`m=9…`, `m=9…`, `m=10…`) ; toutes les valeurs numériques sont `1.0` des deux côtés, mais quelles entrées du dictionnaire s'impriment `np.float64(1.0)` plutôt que `1.0` n'est pas la même : p. ex. livré `3: np.float64(1.0)`, régénéré `3: 1.0` (l. 1). Après remplacement de `np.float64(x)` par `x`, `cmp` : identique (`ecarts.log`). Écart numérique : nul. Écart de texte : oui, sur six entrées des trois lignes (comptées sur la sortie de `diff`, `compare.log`).
  3. `outputs/two_segment.txt`, ligne 12 : `eqres [0. 0.]` livré, `eqres [-0.  0.]` régénéré : un zéro de signe négatif (même valeur numérique, 0), et un espace de plus de mise en forme. Écart numérique : nul. Écart de texte : oui.
- **Hors verdict, nommés** : `outputs/fig_profile.pdf` et `outputs/fig_profile.png` diffèrent à l'octet (`cmp`, sha256 dans `ecarts.log` : PNG livré `81b1ec3a…`, régénéré `1d6a9e17…`) ; les images ne se comparent pas (6 ter). Les durées du point 1 ci-dessus.

Reprise du 2026-12-24 (contrat v2.9, 6 ter : « un même nombre écrit autrement n'est pas un écart ») : `scp bin/compare_txt.py rapports/zenodo-25197372/recompare.sh sd-92569:work/z25197372/` puis `bash bin/capture.sh rapports/zenodo-25197372/recompare.log 'cd ~/work/z25197372 && sh recompare.sh'` : 14 des 15 `.txt` identiques au critère (code 0), dont `oracle.txt` (une ligne en représentation différente) et `two_segment.txt` (une ligne) ; `lp_one_size.txt` : code 1, huit différences, toutes des durées (`ligne 1: 17 -> 30` … `ligne 9: 2 -> 4`), les seules du fichier ; elles sortent comme différences et sont nommées ici, hors verdict, comme `CRITERE.md` le prévoyait avant exécution. Aucune valeur numérique ne dépasse le critère. Le critère n'est pas modifié ; c'est le contrat qui a été précisé.

## Ce que ce rapport ne dit pas

- La cause des écarts de représentation n'est pas établie : le fait que l'impression `np.float64(…)` ou `…` varie d'une entrée à l'autre suggère que le type (flottant Python ou NumPy) de certaines valeurs dépend de l'ordre ou de la version des bibliothèques ; **non testé** (aucune autre version de NumPy/SciPy, ni seconde exécution pour mesurer la variation d'une exécution à l'autre).
- Les versions de NumPy, SciPy et Matplotlib sont celles que résout `pip` en décembre 2026 ; le paquet ne dit pas celles de ses exécutions (« NumPy 2.x, SciPy 1.1x »). Les valeurs numériques s'y retrouvent à l'octet.
- Le contenu mathématique de l'article (preuves, théorèmes) n'est pas examiné : le rapport ne dit rien de leur exactitude.
- `extras/exact_below_gamma.py` (hors `run_all.sh`, « not used in the paper ») n'est pas exécuté.

## Historique

Rapport créé le 2026-12-14 avec le verdict *divergent*/paquet, notifié à l'auteur correspondant (`ENVOI.md`). Ce verdict reposait sur deux écarts de forme : `np.float64(1.0)` contre `1.0` (`oracle.txt`) et `-0.` contre `0.` (`two_segment.txt`), les durées étant hors verdict. Le 2026-12-24, le contrat (v2.9, 6 ter) a précisé qu'un même nombre écrit autrement n'est pas un écart ; le rapport est repris sous cette précision (critère du contrat précisé le 2026-12-24, non un choix fait après coup par l'auteur du rapport) : *reproduit*. Les nombres et les logs d'exécution sont inchangés ; s'ajoutent `recompare.sh` et `recompare.log`. Un rectificatif à l'auteur notifié est à la charge du propriétaire.
