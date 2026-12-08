"""Met en table longue les flux stdout d'un notebook (critère : CRITERE.md).
Une ligne par jeton : cellule, sortie, ligne, rang, nature (txt|num), valeur. Les nombres sont les jetons qui ont la forme
d'un nombre décimal ou entier ; tout le reste de la ligne est du texte (découpé aux nombres). stderr, display_data et
execute_result ne sont pas lus (hors verdict, CRITERE.md).
Appel : python3 -I extrait_sorties.py <notebook.ipynb> <sortie.csv>   (ne lit que du JSON, n'exécute rien)"""
import csv
import json
import re
import sys

NOMBRE = re.compile(r"[-+]?(?:\d+\.\d*|\.\d+|\d+)(?:[eE][-+]?\d+)?")

nb = json.load(open(sys.argv[1]))
with open(sys.argv[2], "w", newline="") as f:
    w = csv.writer(f)
    w.writerow(["cellule", "sortie", "ligne", "rang", "nature", "valeur"])
    for i, c in enumerate(nb["cells"]):
        if c["cell_type"] != "code":
            continue
        for k, o in enumerate(c.get("outputs", [])):
            if o["output_type"] != "stream" or o["name"] != "stdout":
                continue
            for n, ligne in enumerate("".join(o["text"]).split("\n")):
                pos, rang = 0, 0
                for m in NOMBRE.finditer(ligne):
                    if m.start() > pos:
                        w.writerow([i, k, n, rang, "txt", ligne[pos:m.start()]])
                        rang += 1
                    w.writerow([i, k, n, rang, "num", m.group()])
                    rang += 1
                    pos = m.end()
                if pos < len(ligne) or not ligne:
                    w.writerow([i, k, n, rang, "txt", ligne[pos:]])
