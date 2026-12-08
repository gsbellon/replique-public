"""Imprime la source des cellules de code données d'un notebook, et les lignes qui touchent réseau, graine ou fichiers.
Appel : python3 -I source_nb.py <code.ipynb> <n° de cellule> [<n° de cellule> ...]   (ne lit que du JSON)"""
import json
import re
import sys

nb = json.load(open(sys.argv[1]))
for n in map(int, sys.argv[2:]):
    print("=== cellule", n)
    print("".join(nb["cells"][n]["source"]))
print("=== lignes repérées, toutes cellules")
pat = re.compile(r"seed|fetch_|http|savefig|to_csv|read_csv|open\(|gurobi|gp\.|n_jobs|Pool", re.I)
for i, c in enumerate(nb["cells"]):
    if c["cell_type"] != "code":
        continue
    for ln in "".join(c["source"]).splitlines():
        if pat.search(ln):
            print(i, ln.strip()[:140])
