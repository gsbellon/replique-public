"""Ligne d'appel (dans le conteneur de l'image du rapport, réseau coupé, copies en lecture seule) :
  bin/capture.sh rapports/zenodo-21712473/relit_binaires_complet.log 'cd ~/work/z21712473 && sh relit_binaires_complet.sh'
Reprise de relit_binaires.py (relecture du 2026-12-26) : pour les deux pickles de résultats, liste TOUTES les valeurs
flottantes qui diffèrent (livré, régénéré, écart relatif, écart absolu), sans limite de vingt, puis le maximum relatif
et le nombre de valeurs au-delà du critère du contrat (rtol 1e-6, atol 1e-9 : |a-b| <= atol + rtol*|b|).
Le code charge des pickles du paquet : il ne tourne qu'en conteneur."""
import pickle, sys
import numpy as np

P, R = sys.argv[1], sys.argv[2]
RTOL, ATOL = 1e-6, 1e-9
vals = []     # (chemin, livré, régénéré)
autres = []   # différences non flottantes


def diff(a, b, path):
    if type(a) is not type(b):
        autres.append((path, f"type {type(a).__name__} -> {type(b).__name__}"))
    elif isinstance(a, dict):
        for k in sorted(set(a) | set(b), key=str):
            if k not in a or k not in b:
                autres.append((f"{path}[{k!r}]", "clé absente d'un côté"))
            else:
                diff(a[k], b[k], f"{path}[{k!r}]")
    elif isinstance(a, (list, tuple)):
        if len(a) != len(b):
            autres.append((path, f"longueur {len(a)} -> {len(b)}"))
        for i, (x, y) in enumerate(zip(a, b)):
            diff(x, y, f"{path}[{i}]")
    elif isinstance(a, np.ndarray):
        if a.shape != b.shape:
            autres.append((path, f"forme {a.shape} -> {b.shape}"))
        elif a.dtype.kind in "fiu":
            for idx in np.ndindex(a.shape):
                x, y = float(a[idx]), float(b[idx])
                if not (x == y or (x != x and y != y)):
                    vals.append((f"{path}{list(idx)}", x, y))
        elif not np.array_equal(a, b):
            autres.append((path, "tableau non numérique différent"))
    elif isinstance(a, (float, np.floating)):
        x, y = float(a), float(b)
        if not (x == y or (x != x and y != y)):
            vals.append((path, x, y))
    else:
        try:
            ok = bool(a == b)
        except Exception:
            ok = repr(a) == repr(b)
        if not ok:
            autres.append((path, f"{a!r} -> {b!r}"))


rel = "outputs/simulation/simulation_results.pkl"
a = pickle.load(open(f"{P}/{rel}", "rb"))
b = pickle.load(open(f"{R}/{rel}", "rb"))
diff(a, b, "$")
print("---", rel)
print("valeurs flottantes différentes :", len(vals), "| autres différences :", len(autres))
for p, x, y in vals:
    ab = abs(x - y)
    re = ab / abs(x) if x != 0 else float("inf")
    print(f"  {p} : {x!r} -> {y!r} | relatif {re:.3e} | absolu {ab:.3e}")
for p, d in autres:
    print("  autre", p, ":", d)
if vals:
    rels = [abs(x - y) / abs(x) if x != 0 else float("inf") for _, x, y in vals]
    print("relatif maximal :", f"{max(rels):.3e}", "| absolu maximal :", f"{max(abs(x - y) for _, x, y in vals):.3e}")
    hors = sum(1 for _, x, y in vals if abs(x - y) > ATOL + RTOL * abs(y))
    print(f"valeurs au-delà du critère (rtol {RTOL}, atol {ATOL}) :", hors)
