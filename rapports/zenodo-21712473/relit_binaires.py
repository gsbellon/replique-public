"""Ligne d'appel (dans le conteneur de l'image du rapport, réseau coupé, copies en lecture seule) :
  bin/capture.sh rapports/zenodo-21712473/relit_binaires.log 'cd ~/work/z21712473 && sh relit_binaires.sh'
Relit les quatre binaires que le critère (CRITERE.md) ne compare qu'octet par octet et dit, par objet, ce qui diffère :
  - deux pickles (livré / régénéré) : comparaison récursive exacte (dict, liste, tableau, DataFrame, scalaire) ;
  - deux .dta : lecture par pandas.read_stata, DataFrames comparés (égalité exacte puis égalité à 1e-6/1e-9), et en-tête décodé
    (les premiers 140 octets, affichés tels quels autour de la zone qui diffère).
Le code charge des pickles du paquet : il ne tourne qu'en conteneur."""
import pickle, sys
import numpy as np
import pandas as pd

P, R = sys.argv[1], sys.argv[2]   # racine livrée, racine régénérée


def diff(a, b, path, out):
    if type(a) is not type(b):
        out.append((path, f"type {type(a).__name__} -> {type(b).__name__}"))
        return
    if isinstance(a, dict):
        for k in sorted(set(a) | set(b), key=str):
            if k not in a or k not in b:
                out.append((f"{path}[{k!r}]", "clé absente d'un côté"))
            else:
                diff(a[k], b[k], f"{path}[{k!r}]", out)
    elif isinstance(a, (list, tuple)):
        if len(a) != len(b):
            out.append((path, f"longueur {len(a)} -> {len(b)}"))
        for i, (x, y) in enumerate(zip(a, b)):
            diff(x, y, f"{path}[{i}]", out)
    elif isinstance(a, np.ndarray):
        if a.shape != b.shape:
            out.append((path, f"forme {a.shape} -> {b.shape}"))
        elif not np.array_equal(a, b, equal_nan=a.dtype.kind == "f"):
            m = np.nanmax(np.abs(a.astype(float) - b.astype(float))) if a.dtype.kind in "fiu" else "?"
            out.append((path, f"tableau différent, écart absolu max {m}"))
    elif isinstance(a, pd.DataFrame):
        if not a.equals(b):
            num = a.select_dtypes("number").columns
            m = float(np.nanmax(np.abs(a[num].to_numpy(float) - b[num].to_numpy(float)))) if len(num) and a.shape == b.shape else "?"
            out.append((path, f"DataFrame différent {a.shape} -> {b.shape}, écart absolu max {m}"))
    elif isinstance(a, float):
        if not (a == b or (a != a and b != b)):
            out.append((path, f"{a!r} -> {b!r}"))
    else:
        try:
            ok = bool(a == b)
        except Exception:
            ok = repr(a) == repr(b)
        if not ok:
            out.append((path, f"{a!r} -> {b!r}"))


for rel in ["outputs/simulation/simulation_results.pkl", "outputs/simulation/simulation_run_metadata.pkl"]:
    print("---", rel)
    a = pickle.load(open(f"{P}/{rel}", "rb"))
    b = pickle.load(open(f"{R}/{rel}", "rb"))
    out = []
    diff(a, b, "$", out)
    print("type livré :", type(a).__name__, "| type régénéré :", type(b).__name__)
    print("différences d'objet :", len(out))
    for p, d in out[:20]:
        print("  ", p, ":", d)

for rel in ["data/simulation/simulation_fixed_populations.dta",
            "data/application/intermediate_analysis_ready/selected_schools_drawS100.dta"]:
    print("---", rel)
    a = pd.read_stata(f"{P}/{rel}")
    b = pd.read_stata(f"{R}/{rel}")
    print("forme :", a.shape, b.shape, "| equals exact :", a.equals(b))
    num = a.select_dtypes("number").columns
    if a.shape == b.shape:
        print("écart absolu max (numériques) :", float(np.nanmax(np.abs(a[num].to_numpy(float) - b[num].to_numpy(float)))))
        print("colonnes non numériques égales :", a.drop(columns=num).equals(b.drop(columns=num)))
    for nom, rac in (("livré", P), ("régénéré", R)):
        raw = open(f"{rac}/{rel}", "rb").read()
        print(nom, "taille", len(raw), "octets 0-200 :", raw[:200])
