#!/usr/bin/env python3
"""xlsx_vers_csv.py <classeur.xlsx> <dossier_vide> : écrit chaque feuille en CSV, NN_<nom>.csv, valeurs sans arrondi.

Ligne d'appel : voir compare.sh (exécuté dans l'image replab-24586480, qui porte openpyxl 3.1.5).
Lecture seule du classeur (data_only : valeurs enregistrées) ; chaque cellule est écrite par repr() pour un flottant,
str() sinon ; cellule vide = champ vide. Aucune feuille n'est omise ; l'ordre des feuilles est celui du classeur.
"""
import csv
import datetime
import re
import sys

import openpyxl

src, dst = sys.argv[1], sys.argv[2]
wb = openpyxl.load_workbook(src, read_only=True, data_only=True)
for i, ws in enumerate(wb.worksheets):
    nom = re.sub(r"[^A-Za-z0-9_.-]", "_", ws.title)
    with open(f"{dst}/{i:02d}_{nom}.csv", "w", newline="", encoding="utf-8") as f:
        w = csv.writer(f)
        n = 0
        for row in ws.iter_rows(values_only=True):
            out = []
            for v in row:
                if v is None:
                    out.append("")
                elif isinstance(v, float):
                    out.append(repr(v))
                elif isinstance(v, (datetime.datetime, datetime.date)):
                    out.append(v.isoformat())
                else:
                    out.append(str(v))
            w.writerow(out)
            n += 1
    print(f"{i:02d} {ws.title!r} : {n} lignes")
