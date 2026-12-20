# Critère de *reproduit* — zenodo-25260437 (écrit le 2026-12-19, avant toute exécution du paquet)

Portée visée : **paquet** (article 6 ter). La fiche Zenodo (collection `es-replication-repository`) nomme l'article (*Quantitative Economics*, « forthcoming ») sans DOI de revue ni DOI d'article ; l'article n'est pas lu : aucune prétention de portée *article*.

Commande documentée (README.md, « Instructions to Replicators ») : depuis le dossier de plus haut niveau du paquet, `julia main.jl` (trois programmes Julia en séquence : `section 2 calculations.jl`, `section 4 calculations.jl`, `mkp.jl`). Aucune modification du code. Environnement : image `julia:1.12.6` par empreinte (Julia 1.12.6, version du README et du `Manifest.toml`), dépendances du `Manifest.toml` livré (versions exactes), exécution sans réseau, une copie propre du paquet monté en écriture (`pkg/` reste intact : c'est le livré). Les étapes Stata (`get_McKenzie_Puerto_Data.do`) et R (`mkp.R`) du README servent à reconstruire des fichiers de données déjà livrés : hors périmètre (Stata sous licence) et non exécutées ; `mkp.csv` livré est l'entrée de `mkp.jl`.

Sorties de référence livrées dans `output/` : `section_2_results.txt`, `mkp_results.txt`, `toy_example_welfare_1.csv`, `toy_example_welfare_2.csv`, `toy_example_varying_c.csv`, `mkp_positive_welfare.csv`, `mkp_negative_welfare.csv` ; `run_times.txt` et huit PDF.

Comparaison (comparateur commun, 5 bis) : chaque CSV régénéré contre le CSV livré de même nom par `python3 -I bin/compare_csv.py --rtol 1e-6 --atol 1e-9`. Les deux `.txt` de résultats se comparent d'abord octet par octet (`cmp`) puis par `diff` ; toute ligne qui diffère sort comme différence, et ce sont les nombres de ces lignes qui sont jugés au critère numérique.

Tolérance annoncée par le paquet : aucune (README : « The Julia programs do not use random numbers »). Le critère du contrat s'applique sans exception.

Hors verdict, nommés : les PDF (comparés à titre d'information par `sha256sum`) ; `run_times.txt` (durées). Rien d'autre n'est écarté. Un seul écart au-delà du critère fait un *divergent*.

Couverture attendue : *régénération* (les CSV et `.txt` livrés sont régénérés et comparés). Si un programme dépasse son délai ou échoue, les fichiers correspondants sont non régénérés : le rapport le dit.
