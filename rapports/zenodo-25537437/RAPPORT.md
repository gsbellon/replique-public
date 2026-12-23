# Rapport zenodo-25537437 — état : publiable

Verdict : **inexécutable** — portée : **paquet**
Couverture : *régénération*, sur la copie corrigée de la section « Hors paquet » seulement ; le paquet tel que livré n'a rien régénéré (échec avant tout calcul). *Inexécutable* est un fait sur le paquet, pas sur la science ; les nombres de l'article (soumis, non paru) ne sont ni lus ni comparés (portée *paquet*, art. 6 ter).

## Paquet

- Zenodo 25537437, « Replication package for "Value of Italy's Ramsar wetlands to 2100: estimate, decomposition and sensitivity" » (Giuffrida, Signorello ; Université de Catane ; la fiche dit : soumis à *Wetlands Ecology and Management*, non paru, aucun DOI de revue), publié le 2026-12-22, logiciel, accès ouvert, CC-BY-4.0, un fichier `Replication_package_WEM.zip` (2 027 896 octets, MD5 `6e447c6a6737a91452635a481523e72b`, vérifié contre la fiche : `telechargement.log`, `fiche_zenodo.json`). Fiche : `bin/capture.sh rapports/zenodo-25537437/fiche_zenodo.json 'curl -sS -m 30 https://zenodo.org/api/records/25537437'`.
- Choix du paquet : dépôt récent ; aucune fiche à DOI de revue sur quatre requêtes consignées dans `rapports/zenodo-recherche-20261222/` (la liste du zip : `liste_25537437.log`). Les données nécessaires sont incluses (`data/`) ; le paquet livre aussi le Stata (non exécuté : logiciel payant) et des scripts Python (non exécutés ici).
- README (`telechargement.log`) : « Rscript R/run_all.R » depuis la racine du paquet ; « Base R only; no external packages required » ; aucune version de R nommée ; `reference_outputs/` : « Re-running `run_all.R` from a clean directory should reproduce these files within numerical tolerance » (aucune tolérance chiffrée).

## Critère (écrit avant toute exécution : `CRITERE.md`, commit e4cd633 ; addendum 5c2a0c5, avant toute comparaison)

Défaut du 6 ter : CSV par `bin/compare_csv.py --rtol 1e-6 --atol 1e-9`, JSON par `bin/compare_json.py --rtol 1e-6 --atol 1e-9`, tout le reste identique. Hors verdict, nommés d'avance : figures (PNG, PDF) et les fichiers de `reference_outputs/` que le code ne régénère pas. L'addendum, écrit après l'échec de la première exécution, ne touche pas au critère : il nomme la correction de la section « Hors paquet ».

## Environnement

- sd-92569, podman sans root. Image `docker.io/rocker/r-ver@sha256:8b25859fbf21a7075bbc2285ebfe06bb8a14dd83e4576df11ff46f14a8620636` (R 4.3.2, sans paquet ajouté ; la bibliothèque ne contient que les paquets de base et recommandés de R, plus `docopt` et `littler` de l'image : `run_total.log`, lignes 6-13). Archive `~/images/zenodo-25537437.tar`, sha256 `ddb4e12a34c02ce9246509a7cee78e56e15fe6ab64c6ddc69fc6d830c8eead59`, identifiant d'image `f0b4e058dcfa5edab70ec64d2e0372e32eb8e5f37c490db5f3270f37639a2e7d` (`run_total.log`).
- Exécution : `bin/capture.sh rapports/zenodo-25537437/run_total.log 'cd ~/work/z25537437 && sh lance_run.sh'` (`lance_run.sh`) : `--network none --cap-drop all --security-opt no-new-privileges --read-only --tmpfs /tmp`, copie propre du paquet montée en écriture, `pkg/` intact.
- Le code n'a pas d'appel réseau : `grep_reseau_ecritures.log` (aucune occurrence de `download`, `url(`, `system(`, `install.packages`).

## Paquet tel que livré : *inexécutable*

`Rscript R/run_all.R` s'arrête dans `R/03_run.R`, deux fois (code 1, `run_total.log`, lignes 24-53) :

```
Error in file(filename, "r", encoding = encoding) : cannot open the connection
In addition: Warning message: cannot open file 'tests/test_coerenza.R': No such file or directory
Execution halted
```

`R/03_run.R:8` et `R/04_uncertainty.R:9` font `source("tests/test_coerenza.R")` ; ce fichier n'existe pas dans le zip livré : le répertoire `tests/` est absent de la liste du zip (`liste_25537437.log`) et `find pkg -iname "*coer*"` ne trouve rien (`absence_tests.log`). Aucun CSV n'est régénéré. Les seize fonctions `test_*` que `R/03_run.R` appelle (`appels_tests.log`) sont définies dans ce fichier absent.

## Hors paquet

Correction nommée et minimale : un `tests/test_coerenza.R` de remplacement, `test_coerenza_stub.R` (versionné ici), qui définit les seize fonctions `test_*` appelées par `R/03_run.R` comme des fonctions qui ne font rien. **Cette correction ne vérifie rien** : les seize tests d'acceptation du paquet ne sont pas exécutés (leur code est absent), et le message « TUTTI I SEDICI TEST SUPERATI » que le paquet affiche ensuite (`run_corrige.log`) est alors sans objet. Le calcul des résultats (`R/02_engine.R`, `R/03_run.R`, `R/04_uncertainty.R`) n'est pas modifié.

Exécution : `bin/capture.sh rapports/zenodo-25537437/run_corrige.log 'cd ~/work/z25537437 && sh lance_run_corrige.sh'` (`lance_run_corrige.sh`, mêmes options) : deux copies (`corr1`, `corr2`), `Rscript R/run_all.R`, code 0 les deux fois (18 s et 16 s). `06_maps.R` affiche « pacchetto 'maps' assente: mappe saltate » et se termine sans erreur (le paquet prévoit ce cas ; les cartes ne sont pas produites, hors verdict).

Comparaison : `bin/capture.sh rapports/zenodo-25537437/compare.log 'cd ~/work/z25537437 && sh compare.sh'` (`compare.sh`, sortie complète dans `compare.log`) :

- **CSV comparés (26, corr1 et corr2 identiques entre eux à tolérance nulle)** : 23 sont identiques à `reference_outputs/` au critère (dont `mc_draws.csv` et `T14_monte_carlo.csv`, avec la graine fixe du paquet).
- **3 CSV diffèrent, 4 cellules chacun, toutes dans la colonne `name`** : `T1_siti_completa.csv`, `T5_leave_one_out.csv`, `T24_per_mappe_GIS.csv` — le nom de quatre sites (« Foce dell'Isonzo – Isola della Cona », « Palude del Brusà - Le Vallette », « Stagno di Corru S'Ittiri, … Marceddì », « Stagno di Cábras ») : le fichier livré porte des octets que le comparateur lit comme non-UTF-8 (`<96>`, `<e0>`, `<ec>`, `<e1>`), le fichier régénéré est en UTF-8 (`compare.log` ; `encodage.log` : fichier régénéré `charset=utf-8`, `data/sites_master.csv` livré `charset=utf-8`). Écart de codage de quatre libellés, aucun écart numérique. Cause non établie (non testée : aucune autre locale ni plateforme).
- **`numbers_for_paper.json`** : `compare_json.py` : « differe (5) », les cinq différences sont des clés présentes dans le fichier régénéré et absentes du livré (`mc_n_draws`, `mc_mediana_costante`, `mc_p5_costante`, `mc_p95_costante`, `tornado_piu_influente`) ; toutes les clés communes sont identiques au critère.
- **Non régénérés par `run_all.R`** (hors verdict) : `claims_crosswalk_all_documents.csv`, `manuscript_claims_crosswalk.csv`, `reruns_scenarios.csv`, `README.md` de `reference_outputs/` (`compare.log`, section « non régénérés »). Figures : non comparées (le journal `compare.log` en donne les sha256, sans lecture).
- Aucun fichier du paquet n'est modifié par l'exécution hors `outputs/`, `figures/` et `tests/` (`compare.log`, dernière section).

Sous le critère du 6 ter appliqué à cette copie corrigée, elle ne serait donc pas *reproduit* (3 fichiers, 4 cellules de texte, et 5 clés en plus) ; le verdict de ce rapport porte néanmoins sur le paquet tel que livré : *inexécutable*.

## Ce que ce rapport ne dit pas

- Il ne dit rien de la qualité scientifique de l'étude ni de l'effet des écarts sur l'article ; l'article n'est pas lu.
- Il ne dit pas que les seize tests d'acceptation du paquet passeraient : ils n'ont pas pu être lus ni exécutés.
- Le Stata (`stata/`) et les scripts Python (`python/`) ne sont pas exécutés.
- La cause de l'absence de `tests/` (omission au dépôt, fichier non copié) n'est pas établie.

## Historique

Rapport créé le 2026-12-23 ; aucun verdict antérieur.
