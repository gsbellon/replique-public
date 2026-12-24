#!/usr/bin/env bash
# Valide bin/compare_txt.py sur des cas connus (CLAUDE.md art. 5 bis).
#   bash bin/test_compare_txt.sh
# Chaque cas : référence, nouveau, options, code attendu (0 identique, 1 diffère, 2 usage). Aucun accès réseau.
set -uo pipefail
src="$(cd "$(dirname "$0")" && pwd)"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
ko=0
T="--rtol 1e-6 --atol 1e-9"

ecrit() { printf '%b' "$2" > "$tmp/$1"; }
cas() { # cas <description> <attendu> <réf> <nouveau> [options...]
  local desc="$1" att="$2" r="$3" n="$4"; shift 4
  python3 -I "$src/compare_txt.py" "$@" "$tmp/$r" "$tmp/$n" > "$tmp/out" 2>&1
  local rc=$?
  if [ "$rc" = "$att" ]; then echo "PASSE  $desc (code $rc)"; else echo "ECHEC  $desc (attendu $att, obtenu $rc)"; sed 's/^/        /' "$tmp/out"; ko=1; fi
}

ecrit ref 'Model fit\nalpha = 1.0, beta = 0.25\nresiduals: [0.0, 1.5, -2.0]\nconverged: True\n'
ecrit meme 'Model fit\nalpha = 1.0, beta = 0.25\nresiduals: [0.0, 1.5, -2.0]\nconverged: True\n'
cas "fichiers identiques" 0 ref meme

# un même nombre écrit autrement : pas une différence
ecrit np 'Model fit\nalpha = np.float64(1.0), beta = np.float64(0.25)\nresiduals: [np.float64(0.0), np.float64(1.5), np.float64(-2.0)]\nconverged: True\n'
cas "enveloppe np.float64(...)" 0 ref np
ecrit npint 'n = np.int64(3), m = numpy.float32(2.5)\n'; ecrit npint_ref 'n = 3, m = 2.5\n'
cas "enveloppes np.int64 et numpy.float32" 0 npint_ref npint
ecrit zero 'Model fit\nalpha = 1.0, beta = 0.25\nresiduals: [-0., 1.5, -2.0]\nconverged: True\n'
cas "signe d'un zéro (-0. contre 0.0)" 0 ref zero
ecrit forme 'Model fit\nalpha = 1, beta = 0.2500\nresiduals: [0, 1.50, -2.]\nconverged: True\n'
cas "mise en forme (1 contre 1.0, 0.2500 contre 0.25)" 0 ref forme
ecrit expo_ref 'tol = 1e-05\n'; ecrit expo 'tol = 0.00001\n'
cas "exposant (1e-05 contre 0.00001)" 0 expo_ref expo
ecrit blancs 'Model fit\nalpha =   1.0,   beta = 0.25   \nresiduals: [0.0,\t1.5, -2.0]\nconverged: True\n'
cas "blancs répétés et de fin de ligne" 0 ref blancs
ecrit crlf 'Model fit\r\nalpha = 1.0, beta = 0.25\r\nresiduals: [0.0, 1.5, -2.0]\r\nconverged: True\r\n'
cas "fins de ligne CRLF" 0 ref crlf
ecrit sansfin 'Model fit\nalpha = 1.0, beta = 0.25\nresiduals: [0.0, 1.5, -2.0]\nconverged: True'
cas "pas de saut de ligne final" 0 ref sansfin
python3 -I "$src/compare_txt.py" "$tmp/ref" "$tmp/np" | grep -q "hors différences : 2 ligne" && echo "PASSE  représentations dénombrées (2 lignes)" || { echo "ECHEC  représentations dénombrées"; ko=1; }

# tolérance numérique
ecrit proche 'Model fit\nalpha = 1.0000004, beta = 0.25\nresiduals: [0.0, 1.5, -2.0]\nconverged: True\n'
cas "écart de 4e-7 relatif, sans tolérance" 1 ref proche
cas "écart de 4e-7 relatif, au critère du 6 ter" 0 ref proche $T
ecrit loin 'Model fit\nalpha = 1.00001, beta = 0.25\nresiduals: [0.0, 1.5, -2.0]\nconverged: True\n'
cas "écart de 1e-5 relatif, au critère du 6 ter" 1 ref loin $T
ecrit pres0_ref 'x = 0.0\n'; ecrit pres0 'x = 5e-10\n'; ecrit loin0 'x = 5e-9\n'
cas "5e-10 contre zéro, au critère du 6 ter" 0 pres0_ref pres0 $T
cas "5e-9 contre zéro, au critère du 6 ter" 1 pres0_ref loin0 $T
ecrit signe 'Model fit\nalpha = -1.0, beta = 0.25\nresiduals: [0.0, 1.5, -2.0]\nconverged: True\n'
cas "signe d'un nombre non nul" 1 ref signe $T

# tout le reste est une différence
ecrit mot 'Model fit\nalpha = 1.0, gamma = 0.25\nresiduals: [0.0, 1.5, -2.0]\nconverged: True\n'
cas "mot différent" 1 ref mot $T
ecrit bool 'Model fit\nalpha = 1.0, beta = 0.25\nresiduals: [0.0, 1.5, -2.0]\nconverged: False\n'
cas "booléen différent" 1 ref bool $T
ecrit ligne_moins 'Model fit\nalpha = 1.0, beta = 0.25\nconverged: True\n'
cas "ligne manquante" 1 ref ligne_moins $T
ecrit ligne_plus 'Model fit\nalpha = 1.0, beta = 0.25\nresiduals: [0.0, 1.5, -2.0]\nconverged: True\nextra\n'
cas "ligne en trop" 1 ref ligne_plus $T
ecrit valeur_moins 'Model fit\nalpha = 1.0, beta = 0.25\nresiduals: [0.0, 1.5]\nconverged: True\n'
cas "valeur manquante dans une liste" 1 ref valeur_moins $T
ecrit duree_ref 'elapsed: 1.23 s\n'; ecrit duree 'elapsed: 4.56 s\n'
cas "durée différente : sort comme différence" 1 duree_ref duree $T
ecrit date_ref 'run 2026-01-02 10:11:12\n'; ecrit date 'run 2026-12-24 10:11:12\n'
cas "date différente : sort comme différence" 1 date_ref date $T
ecrit nan_ref 'x = nan, y = inf\n'; ecrit nan_meme 'x = nan, y = inf\n'; ecrit nan_autre 'x = 1.0, y = inf\n'
cas "nan et inf identiques" 0 nan_ref nan_meme $T
cas "nan contre un nombre" 1 nan_ref nan_autre $T
ecrit ident_ref 'model_v2 fitted on x1\n'; ecrit ident 'model_v3 fitted on x1\n'
cas "chiffre dans un identifiant : texte, donc différence" 1 ident_ref ident $T
ecrit version_ref 'numpy 1.18.1\n'; ecrit version 'numpy 1.18.2\n'
cas "numéro de version différent" 1 version_ref version $T
ecrit op_ref 'range 2-1\n'; ecrit op 'range 2-1.0000001\n'; ecrit op2 'range 2-3\n'
cas "moins entre deux nombres, second proche" 0 op_ref op $T
cas "moins entre deux nombres, second différent" 1 op_ref op2 $T
ecrit np_faux 'alpha = np.float64(2.0)\n'; ecrit np_faux_ref 'alpha = 1.0\n'
cas "enveloppe autour d'une autre valeur" 1 np_faux_ref np_faux $T

cas "fichier nouveau manquant" 1 ref inexistant
cas "fichier référence manquant" 1 inexistant ref
ecrit vide ''
cas "nouveau vide" 1 ref vide
cas "deux fichiers vides" 0 vide vide
cas "tolérance négative" 2 ref meme --rtol -1
for i in $(seq 1 60); do printf 'v%s = %s\n' "$i" "$i"; done > "$tmp/long_ref"
for i in $(seq 1 60); do printf 'v%s = %s\n' "$i" "$((i + 100))"; done > "$tmp/long"
python3 -I "$src/compare_txt.py" "$tmp/long_ref" "$tmp/long" > "$tmp/out" 2>&1
if grep -q '10 autres différences' "$tmp/out" && tail -n 1 "$tmp/out" | grep -q 'differe (60)'; then echo "PASSE  limite de détail (50 sur 60)"; else echo "ECHEC  limite de détail"; ko=1; fi

[ $ko = 0 ] && echo "TOUT PASSE" || echo "AU MOINS UN ECHEC"
exit $ko
