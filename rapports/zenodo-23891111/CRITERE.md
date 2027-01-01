# Critère de *reproduit* — zenodo-23891111 (écrit le 2026-12-31, avant toute exécution du paquet)

Portée visée : **paquet** (article 6 ter). La fiche Zenodo (collection `restud-replication`) ne donne pas de DOI d'article ; l'article n'est pas lu : aucune prétention de portée *article*.

Périmètre exécuté. Le README (« Instructions for the Replicator ») donne trois exécutions : `run_steady_state.jl`, `run_monetary_policy.jl`, `run_identification.jl`. Seule la deuxième est tentée : `julia --project=. run_monetary_policy.jl` (« All monetary-policy results », 14 h annoncées, six exercices, scope `main`), qui ne demande ni Stata ni Compustat. `run_steady_state.jl` exige un vecteur de marges (`markup_data`) construit par Stata à partir de Compustat/WRDS (README : « not distributed ») : hors périmètre (article 1). `run_identification.jl` (2 000 tirages de Sobol, « an estimated 30 days when run sequentially ») dépasse toute exécution raisonnable : non exécuté. Le rapport dit que ces deux parties ne sont pas régénérées.

Commande documentée, sans modification du code. Environnement : image `julia:1.12.2` par empreinte (Julia 1.12.2, version du README et du `Manifest.toml` livré), dépendances du `monetary_policy/Manifest.toml` livré (versions exactes), exécution sans réseau, une copie propre du paquet (`zip/` reste intact : c'est le livré), les fichiers de `output/monetary_policy/` supprimés de la copie avant l'exécution pour que rien de livré ne puisse être pris pour du régénéré.

Sorties de référence livrées : `output/monetary_policy/Table_8_Monetary_Nonneutrality.tex`, `Table_9_Monetary_Nonneutrality_Calvo.tex`, `IRF_Model1A_factor3_T40_2026.png` (EXHIBIT_MAP.csv : Tables 8 et 9, Figure 4).

Comparaison : chaque `.tex` régénéré contre le livré de même nom par `python3 -I bin/compare_txt.py --rtol 1e-6 --atol 1e-9` (comparateur commun, 5 bis), après `cmp`. Le PNG se compare par `cmp` et `sha256sum`, à titre d'information : une image ne se compare pas (6 ter), elle est nommée hors verdict.

Tolérance annoncée par le paquet : aucune. Le critère du contrat s'applique sans exception. Les nombres des `.tex` sont arrondis à l'affichage : un écart d'arrondi d'un chiffre au-delà du critère reste un écart.

Hors verdict, nommés : le PNG, les durées imprimées dans `mp.out`. Rien d'autre n'est écarté. Un seul écart au-delà du critère fait un *divergent*.

Couverture attendue : *régénération* partielle (Tables 8–9 ; Tables 1–7, A1–A5, Figures 1–3, A1–A4 et les deux CSV de prose non régénérés). Si l'exécution dépasse son délai ou échoue, les fichiers correspondants sont non régénérés et le rapport le dit.
