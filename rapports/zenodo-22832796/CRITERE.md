# Critère de *reproduit* — zenodo-22832796 (écrit le 2026-12-25, avant toute exécution du paquet)

Portée visée : **paquet** (article 6 ter). Le README annonce l'article *Job Levels and Wages* (*Review of Economic Studies*, « accepted manuscript » ; la fiche ne donne pas de DOI de revue, voir `fiche_zenodo.json`) : l'article n'est pas lu, aucune prétention de portée *article*.

Ce qui est visé : la partie du paquet que le README déclare reproductible sans donnée restreinte et sans logiciel payant, soit la piste E (modèle Julia). Les pistes A, B, C, D sont en Stata (et MATLAB pour l'ingestion de C) : **hors périmètre** (article 1), non exécutées, nommées au rapport ; le rapport ne dit rien de leurs sorties. Le paquet annonce lui-même que 11 sorties sur 58 sont reproductibles sans donnée restreinte ; le rapport ne prétend qu'à la piste E.

Commande documentée (README, « Instructions to replicators », étapes 3 et 4, telle que `run_all.do` la lance pour la piste E) : `julia --project=code/model -e "using Pkg; Pkg.instantiate()"`, puis `julia --project=code/model code/model/StaticModelGraphs.jl`, `.../StaticModelOutputByM.jl`, `.../CareerDynamicsModel.jl` (environ 36 min au README). Aucune modification du code. Environnement : image `julia:1.12.6` désignée par empreinte (version du README), `Project.toml` et `Manifest.toml` livrés (254 paquets figés), instanciés à la construction ; exécution sans réseau. Plateforme : Linux x86-64 au lieu de Windows 11 (README : « not re-tested » ailleurs que sous Windows) ; **cela n'est pas une tolérance** : le critère du contrat s'applique sans exception.

Sorties de référence livrées (`output/figures/model/` du paquet) : `summary_stats.txt` (texte, contient les colonnes « Model » de la Table 7), `output_by_M_exportdata.csv` (CSV), et les figures PDF. Le dossier `output/figures/model/` est retiré de la copie d'exécution avant l'exécution : aucune valeur livrée n'est relue par le code.

Comparaison (comparateurs communs, 5 bis) : `output_by_M_exportdata.csv` par `bin/compare_csv.py --rtol 1e-6 --atol 1e-9` ; `summary_stats.txt` par `bin/compare_txt.py --rtol 1e-6 --atol 1e-9`. Figures PDF : `sha256sum` à titre d'information (le README annonce des PDF identiques octet à octet), hors verdict (ne se comparent pas, article 6 ter). Un fichier livré absent de la sortie régénérée, ou l'inverse, est dit au rapport.

Tolérance annoncée par le paquet : aucune numérique (le README annonce « byte-identical » pour les PDF et `summary_stats.txt` identique entre deux exécutions).

Hors verdict, nommés d'avance : les PDF (figures) ; les journaux `logs/` ; la variante `promotion_steps = 2` (note de bas de page de la calibration : le README demande de modifier le code, ce qui n'est pas la commande documentée ; non exécutée sauf mention au rapport comme variante). Rien d'autre n'est écarté. Un seul écart au-delà du critère fait un *divergent*.

Couverture attendue : *régénération* pour la piste E (les sorties livrées de la piste E sont régénérées et comparées) ; les autres pistes ne sont pas couvertes.
