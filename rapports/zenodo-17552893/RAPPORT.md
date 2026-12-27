# Rapport zenodo-17552893 — état : publiable

Verdict : **divergent** — portée : **paquet**

Les commandes du paquet (`empirical-application.py`, `figures6-7.py`), exécutées dans un conteneur sans réseau sur Python 3.10.6 avec les versions du README, régénèrent à l'octet près les quatre tables et le fichier de p-valeurs comparés (5 fichiers sur 5), mais aucune des 12 figures `.eps` régénérées n'est identique à la figure livrée en dehors de la ligne `%%CreationDate` : chacune diffère par 192 à 5 994 lignes de coordonnées, au-delà du critère écrit avant exécution (`CRITERE.md`).

Couverture : *régénération*, partielle : Tables 1, 2, 12, 13, p-valeurs de la section 5 et Figures 6 (a à f), 7, 8 à 12 sont régénérées et comparées ; les Tables 3 à 11 ne sont ni régénérées ni comparées (6 à 48 h sur 68 à 2 720 cœurs selon le README, décidé d'avance, `CRITERE.md`).

## Critère (écrit avant toute exécution : `CRITERE.md`, commit 3f108ab)

Le paquet n'annonce aucune tolérance. Sorties en texte et en EPS, donc comparaison octet par octet (`cmp`, `sha256sum`, revue n° 5) : `.txt` identique sans exception ; `.eps` identique sauf la ligne `%%CreationDate:` (date par nature, nommée, hors verdict) ; tout autre écart fait un *divergent*. Le README prévient que `np.argsort()` peut varier selon la plateforme : cela n'est pas une exception au critère.

## Paquet

- Zenodo 17552893, « Replication package for: "The Local Approach to Causal Inference under Network Interference" », publié le 2025-11-07, logiciel, accès ouvert, CC BY 4.0, communauté `es-replication-repository`, un fichier `Replication_Package.zip` (18 028 503 octets, MD5 `e197665239c5849b619a12c806462de5` : `telechargement.log`). Fiche : `fiche_zenodo.json`. La fiche cite l'article (*Quantitative Economics*, « forthcoming ») sans DOI : portée *paquet* seulement.
- Sorties livrées comparées : `Table1.txt`, `Table2.txt`, `Table12.txt`, `Table13.txt`, `p-values-empirical-applicaiton.txt`, `Figure8.eps` à `Figure12.eps` (dossier `Empirical-Application`), `Figure6-(a).eps` à `Figure6-(f).eps`, `Figure7.eps` (dossier `Figures6-7`).

## Environnement

- sd-92569, podman sans root. Image `replab-17552893` (`Containerfile`, `lance_build.sh`, `build.log`) : base `python:3.10.6-slim-bullseye` par l'empreinte `sha256:c8ef926b002a8371fff6b4f40142dcc6d6f7e217f7afce2c2d1ed2e6c28e2b7c` (`image_base.log`), versions de `requirements.txt` (celles du README, section 5), versions résolues relevées dans `build.log` (matplotlib 3.5.3, numpy 1.26.4, pandas 2.2.3, scipy 1.11.4, igraph 0.11.8). Image archivée `~/images/zenodo-17552893.tar`, sha256 `3db423c9654158c881e18d01bfd5a5ab3700ffbb62a4466632959649192bf2cf` (`build.log`).
- Exécution : `--network none --cap-drop all --security-opt no-new-privileges --read-only --tmpfs /tmp` (`lance_run.sh`), copies propres du paquet (`runEA`, `runF67`), `pkg/` intact ; lancement `bin/lance_detache.sh work/z17552893 lance_run.sh run_total.log`.

## Résultats

Exécutions (`run_total.log` sur l'exécuteur) : `F67` code 0, 2 488 s ; `EA` code 0, 14 114 s ; fin 2026-12-11T23:59:41Z.

Comparaison : `bin/capture.sh rapports/zenodo-17552893/compare.log 'cd ~/work/z17552893 && sh compare.sh'` (`compare.sh`, ligne d'appel en tête). Toutes les valeurs ci-dessous sont dans `compare.log`.

| Fichier | Résultat (`compare.log`) |
|---|---|
| `Table1.txt`, `Table2.txt`, `Table12.txt`, `Table13.txt` | identiques à l'octet (l. 4-7) |
| `p-values-empirical-applicaiton.txt` | identique à l'octet (l. 8) |
| `Figure8.eps` | **différent** : 2 516 lignes différentes dont 2 `CreationDate` (l. 9) |
| `Figure9.eps` | **différent** : 2 706 dont 2 (l. 22) |
| `Figure10.eps` | **différent** : 1 814 dont 2 (l. 35) |
| `Figure11.eps` | **différent** : 5 994 dont 2 (l. 48) |
| `Figure12.eps` | **différent** : 256 dont 2 (l. 61) |
| `Figure6-(a).eps` à `(f)` | **différents** : 194, 192, 196, 192, 194, 192 dont 2 chacun (l. 74-139) |
| `Figure7.eps` | **différent** : 374 dont 2 (l. 152) |

Ordre de grandeur des écarts (valeurs des douze premières lignes différentes imprimées par `compare.sh` pour chaque figure ; le fichier entier n'est pas détaillé) : ce sont des coordonnées PostScript (points). Figures 6 et 7 : la boîte du graphique passe de `50.231` à `51.536` (≈ 1,3 pt) et l'autre bord de `362.35675` à `363.1105` (≈ 0,75 pt) pour la Figure 6 (a), de `372.917625` à `374.02575` (≈ 1,1 pt) pour la Figure 7 (l. 74-164). Figure 12 : `50.231` → `51.536`, `369.397333` → `370.387333`, `315.84` → `315.12` (l. 61-73). Figures 8 à 11 : des points de tracé passent par exemple de `129.596548` à `131.726946` (≈ 2,1 pt), de `58.478169` à `63.212387` (≈ 4,7 pt), de `657.256905` à `654.648897` (≈ 2,6 pt) (l. 9-60). Aucune différence n'a été examinée au-delà de ces lignes imprimées.

Un seul écart au-delà du critère fait un *divergent* : il y en a douze fichiers sur douze pour les figures.

## Ce que ce rapport ne dit pas

- La cause des écarts n'est pas établie. Les tables, qui dépendent des mêmes calculs, sont identiques ; les différences portent sur des coordonnées de dessin. Une cause liée à la version de matplotlib, à ses polices ou à la plateforme est possible, **non testée** ici ; le README signale que `np.argsort()` peut varier selon la plateforme, sans lien établi avec ces écarts.
- Si les figures régénérées sont visuellement équivalentes aux figures livrées : non examiné (les EPS n'ont pas été rendus ni comparés en image).
- Tables 3 à 11 : non régénérées, donc ni confirmées ni infirmées.
- L'article n'est pas lu pour ses nombres ; son PDF n'a été lu que pour l'adresse de l'auteur correspondant (`article_pdf.log`).
- Une deuxième exécution, pour mesurer si deux exécutions identiques donnent des figures identiques entre elles, n'a pas été faite.

## Historique

Rapport créé le 2026-12-12 ; aucun verdict antérieur.
