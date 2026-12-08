"""Correction minimale « Hors paquet » : retire de la cellule 0 de code.ipynb les deux lignes qui importent gurobipy
(`import gurobipy as gp`, `from gurobipy import GRB`). Aucune autre cellule n'utilise `gp.` ni `GRB` (voir source_nb.log).
Appel : python3 -I corrige.py <code.ipynb livré> <code.corr.ipynb à écrire>"""
import json
import sys

nb = json.load(open(sys.argv[1]))
src = nb["cells"][0]["source"]
retire = [l for l in src if "gurobipy" in l]
nb["cells"][0]["source"] = [l for l in src if "gurobipy" not in l]
print("lignes retirées :", [l.rstrip() for l in retire])
json.dump(nb, open(sys.argv[2], "w"), indent=1)
