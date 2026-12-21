#!/usr/bin/env python3
"""Lit un notebook exécuté (JSON, sans l'exécuter) : nombre de cellules de code, de cellules avec sortie d'erreur,
sorties de la dernière cellule de code (texte brut).
Appel (sur sd-92569) : python3 -I extrait_final.py <notebook exécuté.ipynb>"""
import json, sys
nb = json.load(open(sys.argv[1], encoding="utf-8"))
code = [c for c in nb["cells"] if c["cell_type"] == "code"]
erreurs = [i for i, c in enumerate(code) for o in c.get("outputs", []) if o.get("output_type") == "error"]
sans_exec = [i for i, c in enumerate(code) if c.get("execution_count") is None]
print("cellules de code :", len(code), "| avec sortie d'erreur :", len(erreurs), erreurs, "| non exécutées :", len(sans_exec))
print("--- sorties de la dernière cellule de code ---")
for o in code[-1].get("outputs", []):
    t = o.get("output_type")
    if t == "stream":
        print("[stream]", "".join(o["text"]))
    elif t in ("display_data", "execute_result"):
        print("[%s]" % t, "".join(o["data"].get("text/plain", [])))
    else:
        print("[%s]" % t, json.dumps(o)[:500])
