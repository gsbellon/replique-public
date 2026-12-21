#!/usr/bin/env python3
"""Lit le notebook livré (JSON, sans l'exécuter) : nombre de cellules, cellules avec sorties enregistrées, dernière cellule.
Appel (sur sd-92569) : python3 -I inspecte_nb.py <notebook.ipynb>"""
import json, sys
nb = json.load(open(sys.argv[1], encoding="utf-8"))
cells = nb["cells"]
code = [c for c in cells if c["cell_type"] == "code"]
avec = [c for c in code if c.get("outputs")]
print("cellules :", len(cells), "| code :", len(code), "| code avec sorties enregistrées :", len(avec))
print("kernel :", nb.get("metadata", {}).get("kernelspec"))
print("--- dernière cellule de code ---")
print("".join(code[-1]["source"]))
print("--- sections (cellules markdown commençant par #) ---")
for c in cells:
    if c["cell_type"] == "markdown":
        s = "".join(c["source"]).splitlines()
        if s and s[0].startswith("#"):
            print(s[0][:100])
