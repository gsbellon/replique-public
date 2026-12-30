"""Écarts numériques entre une table .tex livrée et son homologue régénéré, ligne par ligne appariée par clé.

Ligne d'appel (sur l'exécuteur, après scp de ce fichier dans work/z19066186/) :
  python3 -I ecarts_nombres.py <livré.tex> <régénéré.tex> <nb de cellules de clé>
Les lignes de données sont celles qui contiennent « & » et au moins une cellule numérique ; la clé est formée des
premières cellules (contre-obliques retirées, car le paquet régénère « $Y\\_0$ » là où il livre « $Y_0$ »). Les lignes sans
homologue sont comptées à part. Critère : relatif 1e-6 ou absolu 1e-9 (|a-b| <= atol + rtol*|b|), celui du contrat.
Les différences de mise en page (légende, étiquette, \\footnotesize, \\addlinespace) ne sont pas lues ici : elles sortent de
compare_txt.py (compare.log).
"""
import re
import sys

RTOL, ATOL = 1e-6, 1e-9
NUM = re.compile(r"^-?\d+(\.\d+)?([eE][-+]?\d+)?$")


def lignes(chemin, nkey):
    res = {}
    for l in open(chemin, encoding="utf-8"):
        l = l.strip()
        if "&" not in l:
            continue
        cells = [c.strip().replace("\\\\", "").replace("\\", "") for c in l.rstrip("\\").split("&")]
        cells = [c.strip() for c in cells]
        if not any(NUM.match(c) for c in cells[nkey:]):
            continue
        res[tuple(cells[:nkey])] = cells[nkey:]
    return res


def main():
    livre, regen, nkey = sys.argv[1], sys.argv[2], int(sys.argv[3])
    a, b = lignes(livre, nkey), lignes(regen, nkey)
    print("lignes de données : livré %d, régénéré %d" % (len(a), len(b)))
    print("sans homologue côté régénéré :", [k for k in a if k not in b])
    print("sans homologue côté livré :", [k for k in b if k not in a])
    tot = hors = 0
    pire = 0.0
    for k in a:
        if k not in b:
            continue
        for i, (x, y) in enumerate(zip(a[k], b[k])):
            if not (NUM.match(x) and NUM.match(y)):
                if x != y:
                    print("texte différent", k, i, repr(x), repr(y))
                continue
            fx, fy = float(x), float(y)
            tot += 1
            d = abs(fx - fy)
            rel = d / abs(fy) if fy else float("inf") if d else 0.0
            if d > ATOL + RTOL * abs(fy):
                hors += 1
                pire = max(pire, rel)
                print("hors critère", k, "col", i, x, y, "relatif %.2e" % rel)
    print("valeurs numériques appariées : %d ; au-delà du critère : %d ; relatif maximal : %.2e" % (tot, hors, pire))


main()
