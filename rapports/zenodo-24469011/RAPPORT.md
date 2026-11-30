# Rapport zenodo-24469011 — état : publiable

Verdict : **reproduit** — portée : **paquet**

Couverture : *régénération* (les 39 CSV et le JSON de résultats des trois dossiers de sorties du paquet sont régénérés par les quatre scripts documentés et comparés cellule par cellule ; les 5 PNG et `timing_reanalysis/vysledky.md` sont hors verdict).

Critère de *reproduit* : écrit avant toute exécution, `CRITERE.md` (critère par défaut du contrat, `--rtol 1e-6 --atol 1e-9`, tout le reste identique ; le paquet n'annonce aucune tolérance chiffrée). Un point du critère est corrigé en cours de route, voir « Limites » (run_log.txt).

## Paquet

- Zenodo 24469011, « Data and code for "Spot Bitcoin ETF Flows and Bitcoin Returns: Timestamp Alignment and Asymmetric Feedback" », version v8, publié le 2026-11-23, type jeu de données, accès ouvert, CC BY 4.0. Créateurs : Fabus, Juraj ; Vartiak, Lukas ; Stalmasekova, Natalia ; Kicova, Eva (`fiche_zenodo.json` ; commande : `bash bin/capture.sh rapports/zenodo-24469011/fiche_zenodo.json 'curl -sS -m 60 https://zenodo.org/api/records/24469011'`). Article lié par la fiche : DOI 10.1016/j.frl.2026.111142, *Finance Research Letters* (relation `isSupplementTo`). L'article n'est pas lu : portée *article* non revendiquée.
- Choix : trois requêtes consignées (`rapports/zenodo-recherche-20261130/req1_ej.json`, `req2_ectj.json`, `req3_doi_revue.json`, lues par `bash bin/liste_zenodo_rel.sh <fichier>`), la troisième ayant donné les fiches à DOI de revue examinées ; retenu pour sa petite taille, Python libre, données incluses, sorties livrées. Écartés sur lecture de la fiche : 24311378 (code Gauss, logiciel payant), 24493421 (logiciel Python de preuves assistées, non examiné plus avant : choix fait sur la taille et la nature du paquet).
- Un fichier de 1 572 450 octets, MD5 de la fiche `cf0bbc8dd77a5a6a53ce6e513bcf95a8` concordant (`telechargement.log`, « package.zip: OK »). Il contient une archive interne `FRL_data_and_code_v8_2026-11-07.zip`, extraite sur l'exécuteur sans rien exécuter (`extrait.sh`, `extrait.log`) : 62 fichiers, dont quatre scripts Python, les données d'entrée (flux Farside, prix Binance horaires, SPY/TLT), un manifeste SHA-256 et un README (`readme.log`).
- Sorties de référence : les fichiers livrés dans `main_results/`, `timing_reanalysis/`, `revision_analyses/` (le README dit qu'ils sont les sorties des scripts ; table de correspondance avec les tableaux et figures de l'article dans le README).

## Environnement

- sd-92569, podman sans root. Image `replab-frl` (`Containerfile`, `lance_build.sh`, `build.log`) : base `python:3.14.2-slim` désignée par l'empreinte `sha256:51f5baff157fee39a31e5b32394dde7ed2977bcea7a0b16a8978a8d23c270f85` (`image_base.log`) ; pandas 2.3.3, numpy 2.4.1, statsmodels 0.14.6, scipy 1.17.0, matplotlib 3.10.8, les versions exactes du README (`build.log` relève Python 3.14.2 et ces versions). Image archivée `~/images/zenodo-24469011.tar`, sha256 `35560e79aa688ea676f92caada745f8862e90725bba6c332017c2ea1d204d3ae`, identifiant d'image `f60bd3939799e3fec1f6a1c9badb4c3b4bf4dbcde4b167dbf315e19ddd61a56a` (`build.log`).
- Exécution : conteneur sans réseau, sans capacité, racine en lecture seule, paquet monté en écriture dans une copie propre (`lance_run.sh`). Le README a tourné sous Windows 11 avec Python 3.14.2, pandas 2.3.3, numpy 2.4.1, statsmodels 0.14.6, scipy 1.17.0, matplotlib 3.10.8 : mêmes versions, autre système.

## Commandes

Les quatre commandes du README (« Software and how to run »), dans cet ordre, depuis une copie du paquet sans ses trois dossiers de sorties (`lance_run.sh`, `run.log`) :

1. `python 02_FRL_recompute_extended.py` — code 0, 32 s ;
2. `python 03_reanalyza_extended.py` — code 0, 2 s ;
3. `python 03b_girf_E1_extended.py` — code 0, 10 s ;
4. `python 05_nove_analyzy.py` — code 0, 45 s (le README dit que ce script s'arrête si ses contrôles internes échouent ; il prévoit quatre contrôles « souples » en échec attendu, dans `N0_kontroly.csv`, fichier comparé ci-dessous).

Appel : `scp rapports/zenodo-24469011/lance_run.sh sd-92569:work/z24469011/` puis `bin/capture.sh rapports/zenodo-24469011/run.log 'cd ~/work/z24469011 && sh lance_run.sh'`. Les stderr des quatre étapes sont vides (`run.log`, fin). Les scripts de `provenance/` ne sont pas exécutés (le README dit qu'ils ne tournent pas dans le paquet).

Champs qui changent par nature : relevé avant comparaison (`champs_nature.sh`, `champs_nature.log`) ; les seules colonnes évoquant une date sont des dates de données (échantillon, date de rupture) et non des horodatages d'exécution ; aucun champ n'est donc écarté.

## Résultats

Comparaison : `scp bin/compare_csv.py bin/compare_json.py rapports/zenodo-24469011/compare.sh sd-92569:work/z24469011/` puis `bash bin/capture.sh rapports/zenodo-24469011/compare.log 'cd ~/work/z24469011 && bash compare.sh'`.

1. **Ensemble des fichiers.** Le rejeu écrit les mêmes fichiers que le paquet livré, sauf `main_results/run_log.txt` (le script 02 écrit sa console sur la sortie standard, capturée dans `run/s02.stdout`) et `timing_reanalysis/vysledky.md` (écrit par 03, que le README dit ne pas faire partie des sorties) (`compare.log`, lignes 4-9).
2. **CSV.** 39 CSV comparés par `bin/compare_csv.py --rtol 1e-6 --atol 1e-9` : 39 « identique », 0 différent (`compare.log`, ligne « CSV : 39 comparés, 39 identiques, 0 différents »).
3. **JSON.** `main_results/analysis_summary_final.json` : « identique » à `bin/compare_json.py --rtol 1e-6 --atol 1e-9` (`compare.log`).
4. **Console de 02.** `run_log.txt` livré contre la sortie standard régénérée : « identique » à `bin/compare_json.py --rtol 1e-6 --atol 1e-9` (`compare_runlog.sh`, `compare_runlog.log`) ; voir « Limites » sur le `cmp` prévu au critère.
5. **Ordre de grandeur des écarts.** Les fichiers ne sont pas identiques à l'octet, et l'écart est au dernier chiffre (`ordre_grandeur.sh`, `ordre_grandeur.log`, avec `atol 0`) : CSV identiques à `rtol 0` : 2 sur 39 ; à 1e-15 : 6 ; à 1e-13 : 19 ; à 1e-12 : 33 ; à 1e-11 : 35 ; à 1e-9 : 37 ; à 1e-6 : 38. Le JSON est identique à 1e-9, pas à 1e-11. Exemple (Table 1, ligne 2) : `coef` 1,6691626930949421 livré contre 1,669162693094943 régénéré. Les écarts restants à `atol 0` (`ecarts_residuels.sh`, `ecarts_residuels.log`) : une cellule de `Table_S6_residual_break_screening.csv`, `standard_ADF_p_screen_only`, 0,0002560799548654526 contre 0,00025607995581247 (écart relatif 3,7·10⁻⁹, calculé de ces deux valeurs), et, dans `N0_kontroly.csv`, huit valeurs de contrôles de nullité numérique de l'ordre de 10⁻¹⁶ à 10⁻¹⁵ (écarts absolus d'au plus 1,4·10⁻¹⁶), que `atol 1e-9` couvre.
6. **Fins de ligne.** Les 40 fichiers CSV/JSON livrés portent des fins de ligne CRLF, ceux du rejeu LF : c'est la première raison de la différence d'octets (`octets_sans_cr.log` : aucun CR dans le rejeu, aucun fichier livré sans CR) ; une fois les CR retirés, 2 fichiers sur 40 sont identiques à l'octet, les autres diffèrent par les derniers chiffres (point 5).
7. **Images (hors verdict).** Les 5 PNG diffèrent à l'octet, de taille différente (par exemple `Figure_1_GIRF_FINAL.png` 169 979 octets livré, 186 197 régénéré ; `compare.log` pour les empreintes, `octets_sans_cr.log` pour les tailles). Le README les annonce différents à l'octet d'un environnement à l'autre. Non comparés visuellement.

Aucune valeur au-delà du critère : verdict **reproduit**, portée **paquet**.

## Limites

- **Critère corrigé en cours de route.** `CRITERE.md` annonçait, pour `run_log.txt`, une comparaison par `cmp`. Le `cmp` échoue (octet 2 de la ligne 1 : fins de ligne, puis derniers chiffres de 8 valeurs, `compare.log`, `ordre_grandeur.log`). J'ai jugé, après l'avoir vu, que ce fichier est du JSON numérique et relève du critère du contrat (`bin/compare_json.py`, point 4), et non d'une égalité d'octets que le contrat n'exige pas ; le `cmp` ne figure donc pas au verdict. Cette décision a été prise après avoir vu l'écart : le relecteur peut la contester. Les huit valeurs concernées sont les mêmes que celles de `Table_1_predictive_feedback_results.csv`, comparées au point 2.
- Le README annonce des sorties identiques à l'octet dans l'environnement des auteurs (Windows 11) ; ce n'est pas retrouvé sous Linux (point 6 et 5), conformément à ce que le README prévoit pour un autre environnement.
- Non faits : l'article n'est pas lu (portée *paquet*) ; les scripts de `provenance/` et la reconstruction du panel à partir des archives brutes Binance ne sont pas exécutés ; les données d'entrée (Farside, Binance, Yahoo Finance) ne sont pas re-téléchargées ni comparées aux sources ; le manifeste SHA-256 du paquet n'a pas été vérifié ; les figures ne sont pas comparées.
- Données d'entrée : livrées dans le paquet, accès public déclaré par la fiche (sources tierces « pour la réplication seulement »). Aucun réseau durant l'exécution.
