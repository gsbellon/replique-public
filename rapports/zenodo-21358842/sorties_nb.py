"""Décrit les sorties livrées dans un notebook : par cellule, types de sortie, taille du texte, premières lignes.
Appel : python3 -I sorties_nb.py <code.ipynb>   (ne lit que du JSON, n'exécute rien)"""
import json
import sys

nb = json.load(open(sys.argv[1]))
for i, c in enumerate(nb["cells"]):
    if c["cell_type"] != "code":
        continue
    print("== cellule", i, "source :", "".join(c["source"])[:80].replace("\n", " / "))
    for o in c.get("outputs", []):
        t = o["output_type"]
        if t == "stream":
            txt = "".join(o["text"])
            print("  stream", o["name"], len(txt), "car.", repr(txt[:150]))
        elif t in ("display_data", "execute_result"):
            print("  ", t, sorted(o["data"].keys()))
        else:
            print("  ", t)
