#!/usr/bin/env python3
"""Comparateur commun de sorties texte (CLAUDE.md art. 5 bis et 6 ter).

    python3 -I bin/compare_txt.py [--atol A] [--rtol R] [--max-detail N] REFERENCE NOUVEAU

Compare NOUVEAU (réexécution) à REFERENCE (sortie livrée par le paquet), ligne par ligne.
Chaque ligne est découpée en nombres et en texte. Deux nombres sont égaux si |a-b| <= atol + rtol*|ref|
(défaut : 0 et 0, égalité exacte de la valeur). Le texte entre les nombres doit être identique.

Un même nombre écrit autrement n'est pas une différence (6 ter) :
  - l'enveloppe d'un scalaire NumPy : `np.float64(1.0)` et `1.0`, `np.int64(3)` et `3` ;
  - le signe d'un zéro : `-0.` et `0.` ;
  - la mise en forme : `1`, `1.0` et `1.000` ; `1e-05` et `0.00001` ;
  - les blancs : une suite d'espaces ou de tabulations vaut un espace, les blancs de fin de ligne ne comptent pas ;
  - la fin de ligne : CRLF et LF.
Ces cas sont dénombrés sur la ligne « représentations différentes », pour que le rapport les dise.

Tout le reste est une différence : fichier manquant ou illisible, nombre de lignes, mot, ponctuation, nombre au-delà
de la tolérance, `nan` ou `inf` contre un nombre. Rien n'est ignoré : une date, une durée ou un chemin qui change
par nature sort comme différence, et c'est le rapport qui l'explique.

Ce qui compte comme un nombre : un littéral décimal, avec exposant éventuel, qui n'est collé ni à une lettre ni à un
soulignement (`v2`, `x1`, `float64` sont du texte). Le signe fait partie du nombre s'il n'est pas précédé d'un
chiffre, d'une lettre ou d'une parenthèse fermante (`2-1` se lit 2, moins, 1). `nan` et `inf` sont du texte.
Limite connue : un nombre écrit en toutes lettres ou en base seize n'est pas reconnu, et se compare comme du texte.

Code de sortie : 0 identiques (aux tolérances), 1 différences (listées, au plus 50 détaillées ; --max-detail N change
la limite, 0 = toutes), 2 erreur d'usage. Dernière ligne de sortie : « RESULTAT: identique » ou « RESULTAT: differe (n) ».
"""
import argparse
import math
import re
import sys

MAX_DETAIL = 50
ENVELOPPE = re.compile(r"\b(?:np|numpy)\.(?:float|int|uint|longdouble|double|single|half)\d*\(\s*([^()\s][^()]*?)\s*\)")
NOMBRE = re.compile(r"(?<![A-Za-z0-9_.])(?:(?<![A-Za-z0-9_)])[-+])?(?:\d+\.?\d*|\.\d+)(?:[eE][-+]?\d+)?(?![A-Za-z_0-9])")
BLANCS = re.compile(r"[ \t]+")


def lire(chemin):
    try:
        with open(chemin, encoding="utf-8-sig", newline="") as f:
            return f.read(), None
    except (OSError, UnicodeDecodeError) as e:
        return None, f"{chemin}: illisible ou manquant ({type(e).__name__}: {e})"


def lignes(texte):
    return texte.replace("\r\n", "\n").replace("\r", "\n").split("\n")


def decoupe(ligne):
    """Rend la liste des jetons d'une ligne : ('n', valeur, littéral) ou ('t', texte normalisé)."""
    brut = ligne
    while True:
        sans = ENVELOPPE.sub(lambda m: m.group(1), brut)
        if sans == brut:
            break
        brut = sans
    jetons, pos = [], 0
    for m in NOMBRE.finditer(brut):
        avant = brut[pos:m.start()]
        if avant:
            jetons.append(("t", avant))
        jetons.append(("n", float(m.group(0)), m.group(0)))
        pos = m.end()
    if brut[pos:]:
        jetons.append(("t", brut[pos:]))
    # blancs : normalisés sur la ligne entière, pour qu'un nombre plus court ne décale pas la comparaison
    sortie, texte = [], ""
    for j in jetons:
        if j[0] == "t":
            texte += j[1]
        else:
            sortie.append(("t", BLANCS.sub(" ", texte).strip()))
            sortie.append(j)
            texte = ""
    sortie.append(("t", BLANCS.sub(" ", texte).strip()))
    return sortie, brut != ligne


def nombres_egaux(r, n, atol, rtol):
    return abs(r - n) <= atol + rtol * abs(r)


def court(s, n=110):
    return s if len(s) <= n else s[:n] + "…"


def compare(ref, new, atol, rtol):
    diffs, autrement = [], 0
    lr, ln = lignes(ref), lignes(new)
    # une fin de fichier avec ou sans saut de ligne final n'est pas une différence
    while lr and lr[-1].strip() == "":
        lr.pop()
    while ln and ln[-1].strip() == "":
        ln.pop()
    if len(lr) != len(ln):
        diffs.append(f"nombre de lignes: {len(lr)} -> {len(ln)}")
    for i in range(min(len(lr), len(ln))):
        if lr[i] == ln[i]:
            continue
        jr, er = decoupe(lr[i])
        jn, en = decoupe(ln[i])
        if [j[0] for j in jr] != [j[0] for j in jn]:
            diffs.append(f"ligne {i + 1}: structure différente: {court(lr[i])!r} -> {court(ln[i])!r}")
            continue
        avant = len(diffs)
        ecrit_autrement = er != en
        for a, b in zip(jr, jn):
            if a[0] == "t":
                if a[1] != b[1]:
                    diffs.append(f"ligne {i + 1}: texte {court(a[1])!r} -> {court(b[1])!r}")
            elif not nombres_egaux(a[1], b[1], atol, rtol):
                diffs.append(f"ligne {i + 1}: {a[2]} -> {b[2]}")
            elif a[2] != b[2] and a[1] == b[1]:
                ecrit_autrement = True
        if len(diffs) == avant and ecrit_autrement:
            autrement += 1
    return diffs, autrement


def main():
    p = argparse.ArgumentParser()
    p.add_argument("--atol", type=float, default=0.0)
    p.add_argument("--rtol", type=float, default=0.0)
    p.add_argument("--max-detail", type=int, default=MAX_DETAIL,
                   help="différences détaillées au plus (défaut 50 ; 0 = toutes)")
    p.add_argument("reference")
    p.add_argument("nouveau")
    a = p.parse_args()
    if a.atol < 0 or a.rtol < 0 or math.isnan(a.atol) or math.isnan(a.rtol):
        print("tolérance invalide", file=sys.stderr)
        return 2
    ref, e1 = lire(a.reference)
    new, e2 = lire(a.nouveau)
    diffs = [e for e in (e1, e2) if e]
    autrement = 0
    if not diffs:
        diffs, autrement = compare(ref, new, a.atol, a.rtol)
    limite = len(diffs) if a.max_detail == 0 else a.max_detail
    for d in diffs[:limite]:
        print(d)
    if len(diffs) > limite:
        print(f"... {len(diffs) - limite} autres différences non détaillées")
    print(f"représentations différentes d'un même nombre, hors différences : {autrement} ligne(s)")
    if diffs:
        print(f"RESULTAT: differe ({len(diffs)})")
        return 1
    print(f"RESULTAT: identique (atol={a.atol}, rtol={a.rtol})")
    return 0


if __name__ == "__main__":
    sys.exit(main())
