# Rapport zenodo-25260437 — état : publiable

Verdict : **reproduit** — portée : **paquet**

Couverture : *régénération* — les cinq CSV de `output/` (`toy_example_welfare_1`, `toy_example_welfare_2`, `toy_example_varying_c`, `mkp_positive_welfare`, `mkp_negative_welfare`) et les deux `.txt` de résultats (`section_2_results.txt`, `mkp_results.txt`) sont régénérés par `julia main.jl` et comparés aux fichiers livrés. Les neuf PDF et `run_times.txt` sont hors verdict.

Critère de *reproduit* : `CRITERE.md`, commité avant toute exécution (commit df57ed8). Critère par défaut du contrat (6 ter) : `--rtol 1e-6 --atol 1e-9` pour les CSV, `cmp` puis `diff` pour les `.txt` ; le paquet n'annonce aucune tolérance (README : « The Julia programs do not use random numbers »). Hors verdict, nommés avant la comparaison : les PDF, `run_times.txt` (durées). Rien d'autre n'est écarté.

## Paquet

- Zenodo 25260437, « Replication package for: "Externally Valid Policy Choice" », publié le 2026-12-16, type logiciel, accès ouvert, CC BY 4.0, collection `es-replication-repository`, deux créateurs (`fiche_zenodo.json`). La fiche cite l'article (*Quantitative Economics*, « forthcoming ») sans DOI de revue : l'article n'est pas lu, portée *article* non revendiquée.
- Choix : trois requêtes consignées (`rapports/zenodo-recherche-20261219/`) sans fiche liée à un article par un DOI de revue ; dépôt récent, donc. Aucune lecture des noms d'auteurs dans ce choix.
- Étapes Stata (`get_McKenzie_Puerto_Data.do`) et R (`mkp.R`) du README non exécutées : elles reconstruisent des données déjà livrées (`mkp.csv` est l'entrée de `mkp.jl`).

## Environnement

- sd-92569, podman sans root, sans réseau, sans capacité, racine en lecture seule. Image `docker.io/library/julia:1.12.6`, empreinte `sha256:b11ce0cc9e3f7e341947116aa7d4e813e7014a93b5883164bd727a11d1e3add9` (`image_base.log`), dépendances du `Manifest.toml` livré ; image construite archivée : `~/images/zenodo-25260437.tar`, sha256 `640acabbd7182c1d4ced6a4f716e270b3be6e8c466d63e10fd0e6d2d576f8405` (`build.log`).

## Commandes

- Exécution : `lance_run.sh` (appel dans l'en-tête), lancée détachée le 2026-12-19 à 20:09:06Z, finie à 21:19:31Z, `julia main.jl` code 0 en 4 224 s (`suivi*.log`, sortie du journal `run_total.log` relevée sur l'exécuteur).
- Comparaison : `scp bin/compare_csv.py rapports/zenodo-25260437/compare.sh sd-92569:work/z25260437/` puis `bin/capture.sh rapports/zenodo-25260437/compare.log 'cd ~/work/z25260437 && sh compare.sh'` (code 0).

## Résultats

1. **Cinq CSV** : `bin/compare_csv.py --rtol 1e-6 --atol 1e-9` : « RESULTAT: identique » pour chacun (`compare.log`, section 1). Aucun écart au-delà du critère.
2. **`section_2_results.txt` et `mkp_results.txt`** : `cmp` code 0 et `diff` code 0 : identiques à l'octet (`compare.log`, section 2).
3. **Hors verdict, `run_times.txt`** : livré 0,2 / 9,8 / 20,7 minutes, régénéré 0,1 / 22,5 / 47,8 minutes pour les trois programmes (`compare.log`, section 3) ; durées, différentes par nature.
4. **Hors verdict, PDF** : les neuf PDF ont la même taille que les livrés mais des sha256 différents (`compare.log`, sections 4 et 5) ; non comparés visuellement.

Aucune valeur au-delà du critère : verdict **reproduit**, portée **paquet**.

## Limites

- Les PDF ne sont pas comparés. Les étapes Stata et R du README ne sont pas rejouées.
- Une seule exécution complète : la stabilité d'une exécution à l'autre n'est pas mesurée.
- La portée est celle du paquet : les nombres de l'article ne sont pas lus.
