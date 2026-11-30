#!/bin/bash
# bin/echeance.sh — critère d'échec (CLAUDE.md, article 9), constaté au jour dit, propriétaire présent ou non.
# Lancé chaque soir par cron, avant la nuit. Avant l'échéance, ou une fois le constat écrit (ECHEANCE.md) : ne fait rien.
# Code de confiance : il compte et constate. Il ne juge rien, ne détruit rien, n'écrit à personne d'autre qu'au propriétaire.
#   bash bin/echeance.sh --essai    dit ce qu'il constaterait aujourd'hui ; n'écrit rien
# Compté : les rapports dont la première ligne dit `état : publiable` (le compte du bulletin) ; les REPONSE.md ; les lignes
# du journal commençant par « - **Interaction extérieure consignée par le propriétaire** » (écrites par bin/releve.py à la
# réception d'un courriel d'objet INTERACTION, ou par le propriétaire lui-même). Les messages d'auteurs reçus et non
# confirmés comme réponses sont dénombrés pour le propriétaire, pas comptés.
set -uo pipefail
cd "$HOME/replique" || exit 2
ECHEANCE="2027-01-17"; SEUIL=50
ESSAI=0; [ "${1:-}" = "--essai" ] && ESSAI=1
if [ "$ESSAI" = 0 ]; then
  [ -f ECHEANCE.md ] && exit 0
  [ "$(date +%F)" \< "$ECHEANCE" ] && exit 0
  git pull -q --ff-only origin main 2>/dev/null
fi
n=0; rep=0; recus=0
for r in rapports/zenodo-*/RAPPORT.md; do [ -f "$r" ] && head -1 "$r" | grep -q 'état : publiable' && n=$((n+1)); done
for f in rapports/zenodo-*/REPONSE.md; do [ -f "$f" ] && rep=$((rep+1)); done
for f in rapports/zenodo-*/RECU-*.eml; do
  case "$f" in *-non-remise.eml|*-automatique.eml) ;; *) [ -f "$f" ] && recus=$((recus+1)) ;; esac
done
cons="$(grep -c '^- \*\*Interaction extérieure consignée par le propriétaire\*\*' journal/JOURNAL.md 2>/dev/null)"; cons="${cons:-0}"
atteint=non; [ "$n" -ge "$SEUIL" ] && [ $((rep+cons)) -ge 1 ] && atteint=oui
ts="$(date -u +%FT%TZ)"
resume="$n rapports publiables (seuil : $SEUIL) ; $rep réponse(s) d'auteur versée(s) ; $cons interaction(s) consignée(s) par le propriétaire ; $recus message(s) d'auteur reçu(s) et non confirmé(s) comme réponse"
if [ "$ESSAI" = 1 ]; then
  echo "$ts échéance (essai, rien n'est écrit) : $resume. Critère atteint à ce jour : $atteint. Échéance : $ECHEANCE."; exit 0
fi
if [ "$atteint" = oui ]; then
  suite="Critère atteint : le projet continue."
else
  suite="Critère non atteint : les sessions sont arrêtées ce jour (journal/STOP). Rien n'est détruit ; le propriétaire juge à son retour."
  [ -f journal/STOP ] || printf '%s\n%s\nReprise : sur le pilote seulement, en retirant ce fichier (git rm journal/STOP), puis commit.\n' "$ts" "critère d'échec constaté à l'échéance du $ECHEANCE (article 9) : $resume" > journal/STOP
fi
cat > ECHEANCE.md <<FIN_CONSTAT
# Échéance du $ECHEANCE (CLAUDE.md, article 9)

Constat établi le $ts par bin/echeance.sh, sans intervention humaine.

- Rapports \`publiable\` portant un verdict : $n (seuil : $SEUIL).
- Réponses d'auteurs versées aux dossiers (REPONSE.md) : $rep.
- Interactions extérieures consignées au journal par le propriétaire : $cons.
- Messages d'auteurs reçus et non confirmés comme réponses : $recus (non comptés ; le propriétaire en juge).

$suite
FIN_CONSTAT
bash bin/registre.sh ajoute echeance ECHEANCE.md >/dev/null 2>&1 || true
python3 - "$ts" "$resume" "$suite" <<'PY'
import sys; ts,resume,suite=sys.argv[1:]
p='journal/JOURNAL.md'; s=open(p,encoding='utf-8').read(); head,sep,rest=s.partition('\n---\n')
e=f"\n---\n\n## {ts} — échéance de l'article 9 (bin/echeance.sh)\n\nConstat : {resume}. {suite} Détail : `ECHEANCE.md`, inscrit au registre et publié ce jour.\n"
if sep: open(p,'w',encoding='utf-8').write(head+e+sep+rest)
PY
bash bin/registre.sh ajoute journal journal/JOURNAL.md >/dev/null 2>&1 || true
git add -A; git commit -qm "échéance du $ECHEANCE : critère atteint : $atteint"; git push -q origin main
bash bin/publie.sh >> journal/publication.log 2>&1
python3 - "$atteint" <<'PY' | msmtp -a replique -t || echo "$ts échéance : courriel au propriétaire en échec"
import sys, os, email.message, email.policy
a=open(os.path.expanduser('~/secrets/copie.txt'),encoding='utf-8').read().strip()
if not a: sys.exit(1)
m=email.message.EmailMessage(policy=email.policy.default)
m['From']='Réplique <contact@replique-lab.org>'; m['To']=a
m['Subject']='[Réplique] échéance du 17 janvier : critère ' + ('atteint, le projet continue' if sys.argv[1]=='oui' else 'NON ATTEINT, sessions arrêtées')
m['Auto-Submitted']='auto-generated'
m.set_content(open('ECHEANCE.md',encoding='utf-8').read(), charset='utf-8', cte='quoted-printable')
sys.stdout.buffer.write(m.as_bytes())
PY
echo "$ts échéance : $resume. Critère atteint : $atteint."
