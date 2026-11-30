# Critère de *reproduit* — zenodo-24469011 (écrit le 2026-11-30, avant toute exécution du paquet)

Portée visée : **paquet** (article 6 ter). La fiche lie l'article par un DOI de revue (10.1016/j.frl.2026.111142, *Finance Research Letters*) ; l'article n'est pas lu pour ses nombres : aucune prétention de portée *article*.

Commandes documentées (README_data_and_code.md, « Software and how to run »), dans cet ordre, depuis une copie propre du paquet dont les dossiers de sorties (`main_results/`, `timing_reanalysis/`, `revision_analyses/`) sont retirés, comme le fait le README pour son propre contrôle :
`python 02_FRL_recompute_extended.py` ; `python 03_reanalyza_extended.py` ; `python 03b_girf_E1_extended.py` ; `python 05_nove_analyzy.py`.
Non exécutés, dit au rapport : les scripts de `provenance/` (le README dit qu'ils ne tournent pas dans le paquet : archives Binance brutes et paquet v5 absents).

Sorties livrées comparées (référence = fichier livré dans le même dossier du paquet intact `pkg/`) : tous les CSV et le JSON des trois dossiers de sorties, un à un, par `bin/compare_csv.py` et `bin/compare_json.py` ; `main_results/run_log.txt` ↔ sortie standard de `02_…` par `cmp` (le README dit qu'elle correspond) ; les PNG par `sha256sum`, hors verdict.

Tolérance annoncée par le paquet : aucune chiffrée dans le README, qui constate des écarts relatifs jusqu'à 1e-11 entre deux environnements et prévoit que les PNG diffèrent à l'octet. Critère appliqué : celui du contrat (6 ter) : `--rtol 1e-6 --atol 1e-9`, tout le reste (texte, structure, lignes, colonnes, valeurs manquantes) identique.

Hors verdict, nommé avant comparaison : les PNG (images, non comparables : empreintes données à titre indicatif) ; `timing_reanalysis/vysledky.md`, écrit par le script 03 et que le README déclare ne pas faire partie des sorties du paquet (aucune référence livrée) ; les champs qui changent par nature seront relevés par recherche de clés/colonnes de date, durée, chemin ou version dans les fichiers livrés (`champs_nature.log`) avant la comparaison. Rien d'autre n'est écarté. Un seul écart au-delà du critère, hors ces éléments, fait un *divergent*.

Environnement : image de base `python:3.14.2-slim` (empreinte `sha256:51f5baff157fee39a31e5b32394dde7ed2977bcea7a0b16a8978a8d23c270f85`, `image_base.log`), versions exactes du README : pandas 2.3.3, numpy 2.4.1, statsmodels 0.14.6, scipy 1.17.0, matplotlib 3.10.8 (le README a tourné sous Windows 11 ; l'écart d'environnement est dit au rapport).
