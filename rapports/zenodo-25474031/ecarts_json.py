"""Ordre de grandeur des écarts de results.json (livré contre régénéré).

Ligne d'appel (depuis le pilote, à la racine du dépôt) :
  scp rapports/zenodo-25474031/ecarts_json.py sd-92569:work/z25474031/
  bin/capture.sh rapports/zenodo-25474031/ecarts_json.log 'cd ~/work/z25474031 && python3 -I ecarts_json.py pkg/replication_package/results/results.json run1/results/results.json'

Parcourt les deux JSON ; pour chaque nombre dont l'écart dépasse le critère (|a-b| <= 1e-9 + 1e-6*|a|, celui de CRITERE.md),
imprime chemin, valeur livrée, valeur régénérée, écart absolu et relatif ; puis, par ensemble de premier niveau, le nombre
d'écarts et le plus grand écart relatif. Ne décide de rien : les écarts au-delà du critère sont ceux de compare_json.py."""
import json, sys, math, collections

def marche(a, b, chemin, sortie):
    if isinstance(a, dict) and isinstance(b, dict):
        for k in sorted(set(a) | set(b)):
            if k in a and k in b:
                marche(a[k], b[k], f"{chemin}.{k}", sortie)
            else:
                sortie.append((f"{chemin}.{k}", "clé absente d'un côté", None, None))
    elif isinstance(a, list) and isinstance(b, list):
        if len(a) != len(b):
            sortie.append((chemin, f"longueurs {len(a)} / {len(b)}", None, None))
        for i, (x, y) in enumerate(zip(a, b)):
            marche(x, y, f"{chemin}[{i}]", sortie)
    elif isinstance(a, (int, float)) and isinstance(b, (int, float)) and not isinstance(a, bool) and not isinstance(b, bool):
        if a != b and not (isinstance(a, float) and isinstance(b, float) and math.isnan(a) and math.isnan(b)):
            if abs(a - b) > 1e-9 + 1e-6 * abs(a):
                sortie.append((chemin, a, b, abs(a - b)))
    elif a != b:
        sortie.append((chemin, a, b, None))

A = json.load(open(sys.argv[1])); B = json.load(open(sys.argv[2]))
S = []
marche(A, B, "$", S)
par = collections.defaultdict(list)
for chemin, a, b, d in S:
    rel = (d / abs(a)) if (d is not None and a) else None
    par[chemin.split(".")[1].split("[")[0]].append(rel)
    print(chemin, a, b, "abs=%.3g" % d if d is not None else "", "rel=%.3g" % rel if rel is not None else "")
print("TOTAL écarts au-delà du critère :", len(S))
for k, v in par.items():
    r = [x for x in v if x is not None]
    print("ensemble", k, ": écarts", len(v), "; plus grand relatif", "%.3g" % max(r) if r else "n/a")
