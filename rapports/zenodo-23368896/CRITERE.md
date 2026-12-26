# Critère de *reproduit* — zenodo-23368896 (écrit le 2026-12-26, avant toute exécution du paquet)

Portée visée : **paquet** (article 6 ter). La fiche Zenodo ne porte pas de DOI d'article de revue (à vérifier à la rédaction de la fiche) ; aucune prétention de portée *article*.

Commandes documentées (README.md du paquet, « Reproducing »), exécutées telles quelles :
1. depuis `_dados-partilhados/scripts/` : `python3 descarregar_xlsx.py`, `python3 construir_base.py`, `python3 verificar_manifesto.py` (« must report 16 equal, 0 missing, 0 changed ») ;
2. depuis `artigo-02/scripts/` : `exclusividade24.py` d'abord, puis, dans l'ordre du tableau du README, `refinamentos.py`, `primeiro_contrato_do_par.py`, `registo_do_fecho.py`, `margem_intensiva.py`, `limite_desconto_nao_obtido.py`, `robustez_selecao.py`, `estabilidade_no_tempo.py`, `cobertura_e_subalinea.py`, `prova_da_propria_entidade.py`, `prova_intra_entidade.py`, `migracao_por_subalinea.py`, `numeros_descritivos.py`, `precos_por_subalinea.py`.
Aucune modification du code ni des données. Le paquet annonce que chaque script écrit un fichier identique à l'octet à son homologue de `artigo-02/saidas-esperadas/` ; il n'annonce aucune tolérance numérique.

Données : publiques en accès direct (Portail Base, `dados.gov.pt`), non incluses dans le paquet. L'étape de téléchargement (seule à ouvrir le réseau, vers `dados.gov.pt` et les adresses de ressources que son API renvoie) tourne en conteneur, sans secret, avec pour seul dossier monté en écriture celui des données ; le script a été lu avant exécution (`prepare.log` : seul `descarregar_xlsx.py` emploie le réseau). Toutes les autres étapes : `--network none`.

Sorties de référence (`artigo-02/saidas-esperadas/*.json`, seize fichiers), régénérées par les scripts ci-dessus : quatorze (tous sauf `comparacao_europeia.json` et `robustez_logit_probit.json`). Comparées par `bin/compare_json.py --rtol 1e-6 --atol 1e-9` et par `cmp`/`sha256sum` (octet par octet, rapporté en plus).
Hors vérification, annoncé avant l'exécution : `comparacao_europeia.json` — le README dit lui-même que son entrée (3,7 Go, extrait TED) n'est ni livrée ni téléchargeable par le paquet ; `robustez_logit_probit.json` — script R (`fixest`, `arrow`) ; l'environnement R n'est pas construit (choix du mainteneur). Couverture visée : **régénération** (partielle : quatorze fichiers sur seize, dit au rapport).

Critère (aucune tolérance annoncée par le paquet : défaut du contrat) : `--rtol 1e-6 --atol 1e-9` ; texte, structure, valeurs manquantes identiques.

Verdict, fixé avant l'exécution :
- **reproduit** : les trois étapes de données se terminent par le code 0 ; `verificar_manifesto.py` confirme les quinze fichiers `.xlsx` du manifeste (identité des données d'entrée) ; les quatorze sorties sont identiques sous le critère.
- **divergent** : les entrées sont celles du manifeste (quinze `.xlsx` identiques) et au moins une valeur, clé, ligne ou texte de l'une des quatorze sorties diffère au-delà du critère ; ordre de grandeur de chaque écart au rapport.
- **inexécutable** : une commande documentée échoue avant d'avoir écrit ses sorties (erreur donnée telle que le journal la donne ; une correction minimale et nommée éventuelle va en section « Hors paquet ») ; **ou** les données figées ne sont plus obtenables par la commande documentée, c'est-à-dire qu'au moins un des quinze `.xlsx` téléchargés diffère du manifeste (le paquet dit lui-même que, dans ce cas, « les résultats publiés deviennent non reproductibles à partir de ces fichiers »). Dans ce second cas, les sorties que l'exécution produit sur les données téléchargées sont tout de même comparées et rapportées, comme observation hors verdict : elles ne qualifient pas les résultats du paquet, qui portent sur d'autres données.

Le fichier `dados/painel_completo.parquet` figure au manifeste : son empreinte est rapportée, mais elle n'entre pas dans le verdict (elle dépend des versions de pandas et de pyarrow, qui ne sont pas fixées par le paquet) ; la ligne correspondante de `verificar_manifesto.py` est rapportée telle quelle, et si seule cette ligne diffère, `verificar_manifesto.py` sort en code 1 sans que ce code décide du verdict.

Changent par nature, nommés au rapport, hors du verdict seulement s'ils sont de cette sorte : dates et durées écrites dans les JSON ou les journaux, chemins ; rien d'autre n'est écarté d'avance.

Environnement : image `python:3.13-slim-bookworm` par empreinte (`Containerfile`), dépendances en versions exactes choisies par le mainteneur (le README demande « Python 3.9 ou plus, pandas 2.2 ou plus, numpy, pyarrow, openpyxl » sans les fixer) ; versions résolues relevées (`pip freeze`, `build.log`), image archivée sur l'exécuteur (`~/images/zenodo-23368896.tar`). Une exécution (run1) pour le verdict.
