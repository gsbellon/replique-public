# Rapport zenodo-23891111 — état : publiable

Verdict : **reproduit** — portée : **paquet**

Couverture : *régénération* partielle — les deux tables `.tex` que `run_monetary_policy.jl` écrit (Tables 8 et 9 d'après `EXHIBIT_MAP.csv`) sont régénérées et identiques à l'octet aux fichiers livrés ; le PNG (Figure 4) est aussi identique à l'octet, nommé hors verdict. Les deux autres parties du paquet (`run_steady_state.jl`, `run_identification.jl`) ne sont pas exécutées : Tables 1–7, A1–A5, Figures 1–3, A1–A4 et les deux CSV de prose ne sont pas régénérés, et ce rapport ne dit rien d'eux.

Critère de *reproduit* : `CRITERE.md`, commité avant toute exécution (commit a910078). Tolérance du contrat (`--rtol 1e-6 --atol 1e-9`) ; le paquet n'annonce aucune tolérance. Hors verdict, nommés d'avance : le PNG, les durées de `mp.out`. Rien d'autre n'est écarté.

## Paquet

- Zenodo 23891111, « Replication package for: Reviving Micro Real Rigidities: The Importance of Demand Shocks », collection `restud-replication`, licence cc-by-4.0, quatre créateurs (`FICHE.md`). Aucun DOI d'article dans la fiche lue : portée *article* non revendiquée, l'article n'est pas lu.
- Archive : `Replication_Package.zip`, MD5 `760edbe8ef97f9ae83cf1951f19cfebb`, vérifié (`telechargement.log`, « Replication_Package.zip: OK »). Langage : Julia.
- Choix : collection de revue `restud-replication`, recherche consignée dans `rapports/zenodo-recherche-20261231/` ; le choix ne regarde pas les noms.

## Environnement

- sd-92569, podman sans root, `--network none`, `--cap-drop all`, `no-new-privileges`, copie propre de `All/` montée en écriture, `zip/` intact (`lance_run.sh`). Les fichiers de `output/monetary_policy/` sont supprimés de la copie avant l'exécution.
- Image de base `docker.io/library/julia@sha256:2439560d508d999ab9359984994c41347831a0b3c5857d960ef4670348b0d5e2` (Julia 1.12.2 ; `Containerfile`, `image_base.log`) ; dépendances aux versions exactes du `Manifest.toml` livré (`versions.log`, relevé par `Pkg.status(mode=PKGMODE_MANIFEST)`).
- Image construite `975e417056461651eeadea37f24e70aaf7d0d58b632f36a9a330ad0eb6e3a4be`, archivée `~/images/zenodo-23891111.tar`, sha256 `e6c4e4f327699deba17da449dd8d937654cb88e36e92a488b900da7020bae3cc` (fin de `build_total.log` sur l'exécuteur, `lance_build.sh`).

## Commandes

- Exécution détachée : `bash bin/lance_detache.sh work/z23891111 lance_run.sh run_total.log` (`lance_run.sh`) ; commande documentée du README, sans modification : `julia --project=. run_monetary_policy.jl` (`SKIP_INSTANTIATE=1`, variable prévue par le script du paquet). Code 0, durée 115 362 s (32 h) ; début 2026-12-31T06:00:13Z, fin 2027-01-01T14:03:00Z (`run_total.log`). Sortie : `mp.out` (six exercices terminés, « Monetary-policy replication completed in 115359.1 seconds »).
- Comparaison : `scp bin/compare_txt.py rapports/zenodo-23891111/compare.sh sd-92569:work/z23891111/` puis `bin/capture.sh rapports/zenodo-23891111/compare.log 'cd ~/work/z23891111 && sh compare.sh'`.

## Résultats

1. **Table_8_Monetary_Nonneutrality.tex** : `cmp` code 0 (identique à l'octet) ; `compare_txt.py --rtol 1e-6 --atol 1e-9` : `RESULTAT: identique` (`compare.log`, lignes 8 à 12).
2. **Table_9_Monetary_Nonneutrality_Calvo.tex** : de même, `cmp` code 0, `RESULTAT: identique` (`compare.log`, lignes 13 à 17).
3. **IRF_Model1A_factor3_T40_2026.png** (hors verdict) : sha256 identique des deux côtés, `d9de2dbc…0448`, `cmp` code 0 (`compare.log`, lignes 18 à 21).
4. Écart maximal sur ce qui a été régénéré : aucun.

Aucun écart au-delà du critère : verdict **reproduit**, portée **paquet**.

## Limites

- Portée *paquet* : les nombres de l'article ne sont pas lus ni comparés.
- Seule la partie « monetary policy » est régénérée (deux tables). `run_steady_state.jl` exige une série de marges construite par Stata à partir de données Compustat/WRDS non distribuées (README) : hors périmètre (article 1). `run_identification.jl` est annoncé à environ 30 jours en séquentiel : non exécuté.
- Une seule exécution, un seul environnement ; la graine est fixée par le paquet (`seed = 1234`, `guides.log`), donc l'identité à l'octet n'est pas une mesure de sensibilité. Les durées ne sont pas un résultat.
- Les versions du Manifest sont celles du paquet ; le rapport ne dit rien d'autres versions ni d'autres plateformes.
