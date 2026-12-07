# Rapport zenodo-24337499 — état : publiable

Verdict : **divergent** — portée : **paquet**.

**Critère de « reproduit », posé avant la liste des écarts.** Il n'existe ni dans le paquet ni dans le projet de tolérance pour ces fichiers ; l'outillage commun (5 bis) compare à l'octet (`cmp`, `sha256sum`) ou, pour le JSON, à l'égalité exacte. Je retiens donc : *reproduit* = chaque fichier de résultats livré que les scripts exécutés régénèrent est retrouvé à l'octet. Un fichier qui diffère, quelle qu'en soit la raison (version de bibliothèque, horodatage), est un écart ; la raison, quand elle est connue, est dite dans le corps du texte et ne change pas le décompte. Je n'ai pas fixé de seuil après avoir vu les écarts.

**Décompte.** 30 fichiers livrés comparés par `cmp` (`compare.log`) : 23 identiques (19 `.tex`, 4 `OUTPUT_*.txt`) et 7 différents (`OUTPUT_D_REV_2026-11-18.txt`, `OUTPUT_E_REV_2026-11-18.txt`, `OUTPUT_B.txt`, `OUTPUT_D.txt`, `OUTPUT_E.txt` de `repeated_runs/`, `fig_convergence_b.png`, `fig_convergence_b.pdf`). Plus un JSON, `data/exp4_optimiser_comparison.json`, identique (égalité exacte). Sous le critère ci-dessus, 7 écarts sur 30 : *divergent*.

**Réserve de lecture.** Les 7 écarts sont de nature limitée : `p=nan` livré contre `p=1` régénéré sur deux lignes (quatre couples de versions essayés, aucun ne retrouve `nan`) ; les trois `OUTPUT_B/D/E.txt` ne diffèrent que par la valeur « Wilcoxon paired p » et sont retrouvés à l'octet avec scipy 1.15.2 et 1.16.2 (pas avec 1.14.1 ni 1.12.0) ; la figure PNG/PDF diffère sans cause établie (le README dit que le PDF porte un horodatage). Les tables `tab_d.tex` et `tab_e.tex` sont identiques. Je ne tire de ces écarts aucune conclusion sur les résultats de l'article, que je n'ai pas lu.

Couverture : *régénération*, limitée : seuls les scripts qui ne demandent pas CalculiX ont été exécutés (le paquet n'inclut pas CalculiX). Les enregistrements de campagnes (`*.jsonl`, `*.json`) sont ceux du paquet et ne sont pas régénérés ; les calculs éléments finis qui les ont produits n'ont pas été refaits.

## Paquet

- Zenodo 24337499, « composite-minply … », v1.2.0, publié le 2026-11-20, type logiciel, accès ouvert, MIT (code) ; un fichier `composite-minply-v1.2.0.zip`, 2 393 415 octets ; MD5 de la fiche `53f5e97b8fb63c7949aeb49ee5d2a7ac` concordant (`telechargement.log`, « pkg.zip: OK »). Fiche : `fiche_zenodo.json`. Script : `telecharge_extrait.sh`.
- Article lié : la fiche le nomme (« Stacking-sequence design of aero-engine laminates with guaranteed manufacturability », soumis à *Solids*, en révision) sans DOI ni fichier. Portée *article* impossible ; je n'ai pas lu d'article.
- `environment.yml` (`env.log`) demande `python=3.12`, `numpy`, `scipy`, `pandas`, `matplotlib`, sans versions, et avertit que le formatage des graduations de `fig:bench` dépend de la version de matplotlib. Le README (`readme.log`, note `[^png]`) dit que le PNG de la figure est stable à l'octet d'une exécution à l'autre et que le PDF porte un horodatage.

## Environnement

- sd-92569, podman sans root. Base `python:3.12-slim` désignée par l'empreinte `sha256:05a994d2344eb364cc186910f4fc8786a38215f39f00d0acc25bff33a08f4177` (`image_base.log`), `Containerfile`, `lance_build.sh`, `build.log` : Python 3.12.16, `numpy==2.1.1`, `scipy==1.14.1`, `matplotlib==3.9.2` (versions choisies par moi, le paquet ne les fixe pas). Image `replab-minply` archivée `~/images/zenodo-24337499.tar`, sha256 `0dc446f1b1a29473b0d1984d207572f0331b061d44679f51366a8f08904a2cb4`, identifiant d'image `ed283e164b89aeed0d74c36b2be3efa818303c3b32bc6bcd8f8b24a0cec2783d` (`build.log`). Pas de pandas dans l'image (aucun script exécuté n'en a eu besoin : codes de sortie 0).
- Les images de variantes (ci-dessous) ne sont pas archivées.
- Archive manipulée sur l'hôte par `curl`, `md5sum`, `python3 -I` (`zipfile`) seulement ; aucun code du paquet n'a tourné sur l'hôte.
- Exécution : `--network none --cap-drop all --security-opt no-new-privileges --read-only --tmpfs /tmp`, copie du paquet dans `run/`, original dans `pkg/`.

## Résultats

Exécution (`lance_run.sh`, `run.log`, code 0 de chaque script) : `cf_analysis.py`, `b_analysis.py`, `make_tab_hb4.py`, `make_tab_lp.py`, `make_tab_thick.py`, `make_tab_lp_sm.py`, `make_tab_mesh.py`, `fe_analysis.py`, `c_analysis.py`, `revision_tables.py`, `make_tab_delamination_mesh.py`, `make_tab_feasibility.py`, `make_fig_convergence.py`, `fig_dfa.py`, `revision_analysis.py B|D|E`, `revision_checks.py B|D|E`, `exp4_optimiser_comparison.py --restat`. `make_fig_convergence.py` émet un `RuntimeWarning` numpy (`run.log`) ; il imprime « canary: final medians = table medians for 48 curves ». Les `revision_checks.py` impriment `960/960`, `480/480`, `480/480` exécutions, `discordant 0` (`run.log`).

Comparaison (`compare.sh`, `bin/compare_json.py`, `compare.log`, code 0) :

1. **Identiques à l'octet (`cmp`)** : `tab_cf`, `tab_b_S4`, `tab_b_S8`, `tab_b_m2`, `tab_hb4`, `tab_lp`, `tab_thick`, `tab_lp_cf`, `tab_lp_full`, `tab_lp_lpv`, `tab_mesh_delivered`, `tab_mesh_thick`, `tab_fe`, `tab_c`, `tab_d`, `tab_e`, `tab_delamination_mesh`, `tab_feasibility_b`, `fig_dfa.tex` (19 fichiers `.tex`) et `OUTPUT_CF_2026-09-28.txt`, `OUTPUT_B_2026-10-01.txt`, `OUTPUT_FE_2026-09-28.txt`, `OUTPUT_C_2026-10-01.txt` (4 fichiers texte). Les sha256 des 18 `tab_*.tex` livrés et régénérés coïncident deux à deux (`compare.log`, section « sha256 »).
2. `data/exp4_optimiser_comparison.json` : `bin/compare_json.py` exact, « identique (atol=0.0, rtol=0.0) », `cmp` identique.
3. **Différents** :
   - `OUTPUT_D_REV_2026-11-18.txt` (2 lignes) et `OUTPUT_E_REV_2026-11-18.txt` (1 ligne) : livré `M2' p=nan`, régénéré `M2' p=1` ; les autres champs de ces lignes (`M4 p`, médianes, rapports de temps) sont identiques (`compare.log`, « diff complet des deux OUTPUT_*_REV »). Le `p2` vient de `d_analysis.py` ligne 63, un test de Mann-Whitney bilatéral (`grep -n 'p2\b' d_analysis.py`, lu seulement). Les tables `tab_d.tex` et `tab_e.tex` sont identiques.
   - `revision_2026-11/repeated_runs/OUTPUT_B.txt`, `_D.txt`, `_E.txt` : seule diffère la valeur « Wilcoxon paired p » de 19 lignes au total (B : 13 lignes ; D : 1 ; E : 5, comptées à la main dans `compare.log`, section « diff complet de revision_analysis.py » ; ex. livré `4.30e-05`, régénéré `9.54e-07`) ; médianes, p asymptotiques, p exacts, Holm et delta de Cliff sont identiques.
   - `fig_convergence_b.png` : tailles 289 512 (livré) et 287 936 octets (régénéré), 286 681 octets différents (`cmp -l | wc -l`) ; `fig_convergence_b.pdf` différent (le README dit que le PDF porte un horodatage). Je n'ai pas regardé les images.
4. `diff -rq pkg run` : hors les fichiers ci-dessus, seuls ajouts `run/solids/fig_dfa_standalone.tex` et `run/solids/revision_runs` (écrits par les scripts) ; rien d'autre n'a changé.

Variantes de versions (`lance_variantes.sh`, `lance_variante3.sh`, `variantes.log`, `variante3.log`, `diff_rev_v1152.log`) : mêmes base et Python, couples (numpy, scipy) (1.26.4, 1.12.0), (2.2.6, 1.15.2), (2.3.3, 1.16.2) ; seuls `revision_tables.py` et `revision_analysis.py B|D|E` sont relancés.

| (numpy, scipy) | `OUTPUT_B/D/E.txt` | `OUTPUT_D/E_REV` | `tab_d`, `tab_e` |
|---|---|---|---|
| (2.1.1, 1.14.1) premier passage | différents (Wilcoxon p) | différents (`nan`/`1`) | identiques |
| (1.26.4, 1.12.0) | différents (Wilcoxon p, et `UserWarning` scipy écrit dans la sortie) | différents (`nan`/`1`) | identiques |
| (2.2.6, 1.15.2) | identiques | différents (`nan`/`1`) | identiques |
| (2.3.3, 1.16.2) | identiques | différents (`nan`/`1`) | identiques |

Je n'en tire que ceci : les trois `OUTPUT_*.txt` de `revision_analysis.py` sont retrouvés à l'octet avec scipy ≥ 1.15.2 parmi les versions essayées ; la ligne `p=nan` n'est retrouvée avec aucune des quatre versions essayées. La version de scipy qui a écrit les fichiers livrés n'est pas établie par cette exécution. La figure n'a pas été relancée dans les variantes : l'écart de PNG reste inexpliqué.

## Limites

- Portée paquet : rien ne dit que les nombres de l'article en révision sont retrouvés ; je ne l'ai pas lu.
- Non exécuté : tout ce qui demande CalculiX (`run_revision.py`, `revision_sensitivity.py`, `c_analysis.py --screen`, `fe/`), la table C++ (`solids/lamtable/`, compilateur absent de l'image), pandas, les figures hors `make_fig_convergence.py` et `fig_dfa.py`. Rien n'est dit de ces points ni de la validité des enregistrements de campagnes ou de la physique.
- Une exécution de chaque commande ; versions numpy/scipy/matplotlib choisies par moi ; pas de seconde plate-forme.
- `NOTIFICATION.md` rédigée (verdict *divergent*) ; adresse établie par le README, section « Contact » (`grep -n -i -B2 -A2 'langiu@cnr.it' readme.log`).

## Commandes

Appels exacts en tête de chaque script, depuis la racine du dépôt : `telecharge_extrait.sh` → `telechargement.log` ; lectures : `readme.log`, `env.log`, `usage.log`, `imports.log`, `fiche_zenodo.json`, `image_base.log` ; `lance_build.sh` + `Containerfile` → `build.log` ; `lance_run.sh` → `run.log` ; `compare.sh` + `bin/compare_json.py` → `compare.log` ; `lance_variantes.sh` + `Containerfile.variante` → `variantes.log`, `diff_rev_v1152.log` ; `lance_variante3.sh` → `variante3.log`.
