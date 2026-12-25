#!/usr/bin/env python3
"""Ligne d'appel (sur sd-92569, dans ~/work/z18589897) :
    python3 -I fabrique_sous_ensemble.py pkg/simulations_manytoone.R run/simulations_sous_ensemble.R

Écrit la copie du script livré dont seules les modifications nommées ci-dessous diffèrent. Chaque remplacement est
exigé avec son nombre exact d'occurrences ; sinon le script s'arrête. Rien d'autre n'est modifié.
  1. setwd("path") -> setwd("/work")                    (le README demande d'éditer le chemin)
  2. makeCluster(24) -> makeCluster(8)                  (l'exécuteur a 8 cœurs ; les graines sont par réplication)
  3. tailles du Tableau 1 : 20..1000 au lieu de 20..5000 ; étiquettes assorties
  4. tailles des Tableaux 2A et 2B : 100, 200, 500 au lieu de 100..5000 ; étiquettes et indices assortis
"""
import sys

REMPLACEMENTS = [
    ('setwd("path")', 'setwd("/work")', 1),
    ('makeCluster(24)', 'makeCluster(8)', 3),
    ('sapply(c(20,50,100,200,500,1000,2000,5000),function(x)', 'sapply(c(20,50,100,200,500,1000),function(x)', 1),
    ('data_result<-data.table(n=c("20","50","100","200","500","1000","2000","5000","Limit"),',
     'data_result<-data.table(n=c("20","50","100","200","500","1000","Limit"),', 1),
    ('lapply(c(100,200,500,1000,2000,5000),', 'lapply(c(100,200,500),', 6),
    ('n=c("100","200","500","1000","2000","5000"),t(sapply(1:6,', 'n=c("100","200","500"),t(sapply(1:3,', 6),
]

src = open(sys.argv[1], encoding="utf-8").read()
for ancien, nouveau, n in REMPLACEMENTS:
    c = src.count(ancien)
    if c != n:
        sys.exit(f"ECHEC : {ancien!r} trouvé {c} fois, attendu {n}")
    src = src.replace(ancien, nouveau)
    print(f"ok : {c} x {ancien!r}")
open(sys.argv[2], "w", encoding="utf-8").write(src)
