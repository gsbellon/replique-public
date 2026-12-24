#!/usr/bin/env bash
# Essai de non-régression de `registre.sh verifie` sur un registre volumineux (CLAUDE.md art. 7).
#   bash bin/test_registre_volume.sh
# Travaille hors de l'arbre ; le dépôt n'est jamais modifié. Construit 3 100 entrées, supprime 41 fichiers, en altère 41 :
# `verifie` doit les signaler tous, à chaque passage. Puis essaie `retire`.
# Raison d'être : jusqu'au 2026-12-24, `verifie` n'en signalait qu'une partie dès que la liste des chemins dépassait
# le tampon d'un tube (64 Ko), et pouvait répondre OK à tort.
set -uo pipefail
src="$(cd "$(dirname "$0")/.." && pwd)"
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/bin" "$tmp/registre" && cp "$src/bin/registre.sh" "$tmp/bin/" && cd "$tmp" || exit 2
ko=0
dit() { if [ "$2" = "$3" ]; then echo "PASSE  $1 ($2)"; else echo "ECHEC  $1 (attendu $3, obtenu $2)"; ko=1; fi; }
python3 - <<'PY'
import hashlib, os
prev = '0' * 64; out = []
for n in range(1, 3101):
    d = 'rapports/zenodo-%08d' % (20000000 + n // 40); os.makedirs(d, exist_ok=True)
    f = '%s/fichier_de_resultat_numero_%05d.log' % (d, n); open(f, 'w').write('contenu %d\n' % n)
    s = hashlib.sha256(open(f, 'rb').read()).hexdigest()
    c = '\t'.join([str(n), '2026-12-24T00:00:00Z', 'log', f, s, prev]); e = hashlib.sha256(c.encode()).hexdigest()
    out.append(c + '\t' + e); prev = e
open('registre/chaine.tsv', 'w').write('\n'.join(out) + '\n')
PY
chemin() { sed -n "${1}p" registre/chaine.tsv | cut -f4; }
bash bin/registre.sh verifie > o 2>&1; dit "registre intact de 3 100 entrées : code de sortie" $? 0
for n in $(seq 50 75 3050); do rm "$(chemin $n)"; done
for n in $(seq 80 75 3080); do echo x >> "$(chemin $n)"; done
for passage in 1 2 3; do
  bash bin/registre.sh verifie > o 2>&1
  dit "passage $passage : fichiers supprimés signalés" "$(grep -c ' absent$' o)" 41
  dit "passage $passage : fichiers altérés signalés" "$(grep -c 'modifié depuis' o)" 41
  dit "passage $passage : pas de ligne OK" "$(grep -c '^OK' o)" 0
done
bash bin/registre.sh retire "$(chemin 50)" > /dev/null 2>&1; dit "retrait d'un fichier absent : code de sortie" $? 0
bash bin/registre.sh verifie > o 2>&1; dit "après retrait : fichiers supprimés signalés" "$(grep -c ' absent$' o)" 40
bash bin/registre.sh retire "$(chemin 50)" > /dev/null 2>&1; dit "second retrait du même chemin : refusé" $? 2
bash bin/registre.sh retire "$(chemin 51)" > /dev/null 2>&1; dit "retrait d'un fichier présent : refusé" $? 2
bash bin/registre.sh retire rapports/jamais-inscrit.log > /dev/null 2>&1; dit "retrait d'un chemin jamais inscrit : refusé" $? 2
echo revenu > "$(chemin 50)"
bash bin/registre.sh verifie > o 2>&1; dit "fichier revenu après retrait : signalé" "$(grep -c 'présent malgré son retrait' o)" 1
bash bin/registre.sh ajoute log "$(chemin 50)" > /dev/null 2>&1
bash bin/registre.sh verifie > o 2>&1; dit "réinscrit après retrait : plus signalé" "$(grep -c 'présent malgré son retrait' o)" 0
dit "chaînage et numérotation après ces opérations : entrées en défaut" "$(grep -c 'chaînage\|hachage invalide\|numéro' o)" 0
[ $ko = 0 ] && echo "TOUT PASSE" || echo "AU MOINS UN ECHEC"
exit $ko
