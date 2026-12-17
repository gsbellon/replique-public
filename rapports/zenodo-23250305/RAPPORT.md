# Rapport zenodo-23250305 — état : publiable

Verdict : **reproduit** — portée : **paquet**

Couverture : *régénération* — les sorties de `pipeline/salidas/` (quarante-six CSV et deux JSON, dont `panel_mensual.csv`, `t01`…`t36`) et `manuscrito/verificacion_afirmaciones_R1.json`, produits par `python run_all.py`, sont régénérées depuis les données brutes livrées et comparées aux fichiers livrés ; les cinq PNG sont hors verdict ; six journaux livrés (`_run1.txt`, `_run2.txt`, `log_02.txt`, `log_04b.txt`, `log_04b_999.txt`, `log_04c.txt`) ne sont pas réécrits par `run_all.py` et ne sont pas comparés.

Critère de *reproduit* : `CRITERE.md`, commité avant toute exécution (commit 30a4ef9). Critère par défaut du contrat (6 ter) : `--rtol 1e-6 --atol 1e-9` ; le paquet n'annonce aucune tolérance (README et `pipeline/README.md` relus). Hors verdict, nommés avant la comparaison : les PNG. Rien d'autre n'est écarté ; les CSV du paquet portent six décimales et aucune exception n'est faite pour l'arrondi.

## Paquet

- Zenodo 23250305, version 2.0.0 (« revision »), « Replication package for: Fiscal transmission to asset prices in the United States: evidence from deficit shocks, 2002-2024 », publié le 2026-10-09, type logiciel, accès ouvert, CC BY 4.0, un créateur (`fiche_zenodo.json`). La fiche le relie par `isSupplementTo` à l'article DOI 10.3390/jrfm19100835 (*Journal of Risk and Financial Management*) et dit que le texte est « under revision » à cette revue. L'article n'est pas lu : portée *article* non revendiquée.
- Choix : paquet lié par la fiche à un article de revue par un DOI de revue ; trouvé par la recherche Zenodo `(python OR Rscript OR julia) AND "replication package" AND "journal"`, type logiciel (`rapports/zenodo-recherche-20261217/req_py_pkg.json`), après les collections `ectj-replication-repository` et `ej-replication-repository` (même dossier et `rapports/zenodo-recherche-20261216/req7_ectj_1217.json`), dont les paquets lus étaient sous Stata, Matlab, Ox ou Gauss, ou sans sortie livrée. Aucune lecture des noms d'auteurs dans ce choix.
- Archive téléchargée : `Art96_replication_package_v2.zip`, sha256 `5322aea4d2a63fb537ececc6faac4b304d50dbd2cb7f198e17bc64d03968c2ff` (`telecharge.log`).
- Sorties de référence livrées : `pipeline/salidas/` et `manuscrito/verificacion_afirmaciones_R1.json` (`telecharge.log`).

## Environnement

- sd-92569, podman sans root, `--network none`, sans capacité, racine en lecture seule, seule la copie du paquet montée en écriture. Image de base `docker.io/library/python@sha256:1284ed9f6807edb3fb05db99bce501971395b964ea445bc6d19d4eb5712ffeb6` (Python 3.13.18 ; `image_base.log`, `build.log`).
- Le README donne des séries de versions (pandas 2.3, numpy 2.3, statsmodels 0.14.5, scipy 1.16, ruptures 1.1, matplotlib 3.10, Python 3.13) et aucun fichier de dépendances. Versions exactes retenues (`requirements.txt`, résolues dans `build.log`) : numpy 2.3.5, pandas 2.3.3, scipy 1.16.3, statsmodels 0.14.5, ruptures 1.1.10, matplotlib 3.10.8, arch 8.0.0.
- `arch` est importé par `pipeline/04a_estacionariedad_persistencia.py` (`from arch.unitroot import PhillipsPerron`, `imports.log`) et ne figure pas dans la liste du README : je l'ai ajouté. Je n'ai pas exécuté le paquet sans `arch` ; je ne dis donc pas qu'il échoue sans lui, seulement que la liste du README ne le mentionne pas.
- Image archivée : `~/images/zenodo-23250305.tar` sha256 `e50323cc7e451e4aa3a00c04f3cad73d168c148028d31afd875b019f3082e1bf`, identifiant d'image `58d9f13cd11d992ad17a13e5f6e3aeb8e414677e80fd3ed27b80f296e48f032f` (`build.log`).

## Commandes

- Construction : `scp rapports/zenodo-23250305/lance_build.sh rapports/zenodo-23250305/Containerfile rapports/zenodo-23250305/requirements.txt sd-92569:work/z23250305/` puis `bin/capture.sh rapports/zenodo-23250305/build.log 'cd ~/work/z23250305 && sh lance_build.sh'`.
- Exécution : `scp rapports/zenodo-23250305/lance_run.sh rapports/zenodo-23250305/run_in.sh rapports/zenodo-23250305/compare.sh bin/compare_csv.py bin/compare_json.py sd-92569:work/z23250305/` puis `bash bin/lance_detache.sh work/z23250305 lance_run.sh run_total.log`. `lance_run.sh` copie le paquet, lance dans le conteneur `python run_all.py` (la commande du README, « Reproduce »), puis `compare.sh`. Lancée le 2026-12-17 à 20:03:36Z, finie à 20:13:56Z : « run_all.py code 0 durée 620 s » (`run_total.log`). Les douze scripts de `pipeline/` et `verificar_afirmaciones_R1.py` sont passés (code 0).
- Comparaison : `compare.sh` (appelé par `lance_run.sh`), copiée par `scp sd-92569:work/z23250305/compare.log rapports/zenodo-23250305/compare.log`.

## Résultats

1. **Quarante-neuf fichiers CSV et JSON écrits par l'exécution, comparés à leur homologue livré** : `bin/compare_csv.py --rtol 1e-6 --atol 1e-9` (quarante-six CSV) et `bin/compare_json.py --rtol 1e-6 --atol 1e-9` (trois JSON : `resultados.json`, `verificacion_metodo.json`, `manuscrito/verificacion_afirmaciones_R1.json`) : « RESULTAT: identique (atol=1e-09, rtol=1e-06) » pour chacun (`grep -c "RESULTAT: identique (atol" compare.log` : 49). Aucun écart au-delà du critère ; aucun fichier écrit sans homologue livré (`compare.log`).
2. **Contrôles internes du paquet** : `04f_verificar_afirmaciones_metodo.py` : « RESULTADO: todo PASS » (`run_total.log`, ligne 394) ; `verificar_afirmaciones_R1.py` : « RESULTADO: 84 pruebas, todas PASS » (`run_total.log`, ligne 541). Ce sont des contrôles du paquet ; le verdict repose sur le point 1, non sur eux.
3. **Cinq PNG** (`fig01_series.png` … `fig05_distribucion_ajustado_observado.png`) : `cmp` : différents (par exemple `fig01_series.png`, octet 137 ; `compare.log`). Hors verdict (les images ne se comparent pas, 6 ter) ; non regardés.

Aucune valeur au-delà du critère : verdict **reproduit**, portée **paquet**.

## Limites

- Les PNG ne sont pas comparés. Les six journaux livrés listés plus haut ne sont pas réécrits par `run_all.py` : non comparés.
- Les versions exactes ne sont pas celles de l'auteur (le README ne donne que des séries) ; les résultats sont néanmoins identiques sous le critère dans cet environnement. Une seule exécution : la stabilité d'une exécution à l'autre n'est pas mesurée.
- La portée est *paquet* : le rapport ne dit rien des nombres de l'article, que je n'ai pas lus.
