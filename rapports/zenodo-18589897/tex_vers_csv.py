#!/usr/bin/env python3
"""Convertisseur de format, pas un comparateur : table xtable (.tex) -> CSV (une ligne par ligne de données).
    python3 -I tex_vers_csv.py FICHIER.tex LIGNES > sortie.csv
LIGNES : numéros de lignes de données (à partir de 1), ex. « 1-6,9 » ou « 1-3 ». Sont ignorées les lignes de
commentaire « % » (dont l'horodatage xtable, qui change par nature), \\hline, \\begin, \\end. Les cellules sont
recopiées telles quelles (blancs de bord retirés). Une première ligne d'en-tête synthétique c1,c2,... est ajoutée."""
import sys

def plage(s):
    out = []
    for p in s.split(","):
        a, _, b = p.partition("-")
        out += list(range(int(a), int(b or a) + 1))
    return out

donnees = []
for l in open(sys.argv[1], encoding="utf-8").read().splitlines():
    t = l.strip()
    if not t or t.startswith("%") or t.startswith("\\hline") or t.startswith("\\begin") or t.startswith("\\end"):
        continue
    donnees.append([c.strip() for c in t.rstrip().removesuffix("\\\\").split("&")])
choix = [donnees[i - 1] for i in plage(sys.argv[2])]
print(",".join(f"c{j + 1}" for j in range(len(choix[0]))))
for r in choix:
    print(",".join(r))
