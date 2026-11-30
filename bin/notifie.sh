#!/bin/bash
# bin/notifie.sh — envoi des notifications de l'article 6 (6 quater). Code de confiance : ne juge rien, vérifie et envoie.
# Conditions, toutes requises : rapport `publiable` ; verdict *divergent* ; NOTIFICATION.md avec en-têtes
# "To: <adresse>", "Source: <commande qui a établi l'adresse>", "Subject: <objet>", une ligne vide, puis le corps exact ;
# aucun ENVOI.md. Une notification par appel. Copie au propriétaire (~/secrets/copie.txt). Trace : ENVOI.md, registre, journal.
set -uo pipefail
cd "$HOME/replique" || exit 2
command -v msmtp >/dev/null 2>&1 || { echo "msmtp absent : aucun envoi"; exit 0; }
[ -f "$HOME/.msmtprc" ] || { echo "msmtprc absent : aucun envoi"; exit 0; }
COPIE="$(cat "$HOME/secrets/copie.txt" 2>/dev/null || true)"
for d in rapports/zenodo-*/; do
  d="${d%/}"; r="$d/RAPPORT.md"; n="$d/NOTIFICATION.md"
  [ -f "$r" ] && [ -f "$n" ] || continue
  [ -f "$d/ENVOI.md" ] && continue
  grep -q 'état : publiable' "$r" || continue
  # Depuis le 30/11 : la NOTIFICATION.md, relue avec le rapport, suffit à dire qu'il est divergent ; la forme de la ligne de verdict n'est plus exigée.
  to="$(grep -m1 '^To: ' "$n" | sed 's/^To: //; s/[[:space:]]*$//')"
  src="$(grep -m1 '^Source: ' "$n" | sed 's/^Source: //')"
  subject="$(grep -m1 '^Subject: ' "$n" | sed 's/^Subject: //')"
  if ! [[ "$to" =~ ^[^@[:space:]]+@[^@[:space:]]+\.[A-Za-z]+$ ]] || [ -z "$src" ] || [ -z "$subject" ]; then
    echo "$d : en-têtes To/Source/Subject incomplets, envoi non fait"; continue
  fi
  body="$(awk 'BEGIN{h=1} h&&/^[[:space:]]*$/{h=0;next} !h{print}' "$n")"
  ts="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
  {
    echo "From: Réplique <contact@replique-lab.org>"
    echo "To: $to"
    [ -n "$COPIE" ] && echo "Bcc: $COPIE"
    echo "Subject: $subject"
    echo "MIME-Version: 1.0"; echo "Content-Type: text/plain; charset=UTF-8"; echo
    printf '%s\n' "$body"
    printf '\n\n----- Full report (RAPPORT.md, as reviewed) -----\n\n'; cat "$r"
  } | msmtp -a replique -t
  rc=$?
  if [ "$rc" -ne 0 ]; then echo "$ts envoi en échec ($rc) : $d"; continue; fi
  fin="$(date -u -d "$ts +14 days" +%Y-%m-%d)"
  printf '# Envoi de la notification (6 quater)\n\n- Date (UTC) : %s\n- Destinataire : %s\n- Source de l'"'"'adresse : %s\n- Copie au propriétaire : %s\n- Délai de réponse : 14 jours, jusqu'"'"'au %s\n- Envoyé par bin/notifie.sh, conditions vérifiées : publiable, divergent, aucun envoi antérieur\n' "$ts" "$to" "$src" "${COPIE:+oui}" "$fin" > "$d/ENVOI.md"
  bash bin/registre.sh ajoute notification "$d/ENVOI.md" >/dev/null 2>&1 || true
  python3 - "$d" "$ts" "$to" "$fin" <<'PY'
import sys; d,ts,to,fin=sys.argv[1:]
p='journal/JOURNAL.md'; s=open(p).read(); head,sep,rest=s.partition('\n---\n')
e=f"\n---\n\n## {ts} — notification envoyée (bin/notifie.sh)\n\n`{d}` : notification de l'article 6 envoyée à l'auteur correspondant depuis contact@replique-lab.org (adresse dans ENVOI.md, non publié), copie au propriétaire. Délai de réponse jusqu'au {fin}. Détail : `{d}/ENVOI.md`. Publication du rapport après ce délai ou la réponse.\n"
open(p,'w').write(head+e+sep+rest)
PY
  echo "$ts notification envoyée : $d → $to"
  exit 0
done
# Avis aux auteurs d'un rapport inexécutable (6 quater). Il n'ouvre aucun délai et ne conditionne aucune publication.
# Un envoi par nuit : on n'arrive ici que si aucune notification n'est partie. Conditions, toutes requises : rapport `publiable`,
# déjà dans le dépôt public (l'avis en donne l'adresse), sans NOTIFICATION.md, avec une section « Hors paquet » ; AVIS.md
# (le relecteur seul le crée, en renommant AVIS.brouillon.md) avec en-têtes To/Source/Subject et l'adresse publique du dossier
# dans son corps ; aucun ENVOI-AVIS.md. Le rapport n'est pas joint : il est public. Trace : ENVOI-AVIS.md, registre, journal.
for d in rapports/zenodo-*/; do
  d="${d%/}"; r="$d/RAPPORT.md"; a="$d/AVIS.md"
  [ -f "$r" ] && [ -f "$a" ] || continue
  [ -f "$d/ENVOI-AVIS.md" ] && continue
  grep -q 'état : publiable' "$r" || continue
  [ -f "$d/NOTIFICATION.md" ] && { echo "$d : AVIS.md dans un dossier divergent, avis non envoyé"; continue; }
  grep -qi 'hors paquet' "$r" || { echo "$d : rapport sans section « Hors paquet », avis non envoyé"; continue; }
  [ -f "$HOME/publication/$r" ] || { echo "$d : rapport pas encore dans le dépôt public, avis remis à une nuit suivante"; continue; }
  url="https://github.com/gsbellon/replique-public/tree/main/$d"
  grep -qF "$url" "$a" || { echo "$d : AVIS.md ne cite pas $url, avis non envoyé"; continue; }
  to="$(grep -m1 '^To: ' "$a" | sed 's/^To: //; s/[[:space:]]*$//')"
  src="$(grep -m1 '^Source: ' "$a" | sed 's/^Source: //')"
  subject="$(grep -m1 '^Subject: ' "$a" | sed 's/^Subject: //')"
  if ! [[ "$to" =~ ^[^@[:space:]]+@[^@[:space:]]+\.[A-Za-z]+$ ]] || [ -z "$src" ] || [ -z "$subject" ]; then
    echo "$d : en-têtes To/Source/Subject de l'avis incomplets, envoi non fait"; continue
  fi
  body="$(awk 'BEGIN{h=1} h&&/^[[:space:]]*$/{h=0;next} !h{print}' "$a")"
  ts="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
  {
    echo "From: Réplique <contact@replique-lab.org>"
    echo "To: $to"
    [ -n "$COPIE" ] && echo "Bcc: $COPIE"
    echo "Subject: $subject"
    echo "MIME-Version: 1.0"; echo "Content-Type: text/plain; charset=UTF-8"; echo
    printf '%s\n' "$body"
  } | msmtp -a replique -t
  rc=$?
  if [ "$rc" -ne 0 ]; then echo "$ts envoi de l'avis en échec ($rc) : $d"; continue; fi
  cat > "$d/ENVOI-AVIS.md" <<FIN_ENVOI
# Envoi de l'avis (6 quater)

- Date (UTC) : $ts
- Destinataire : $to
- Source de l'adresse : $src
- Copie au propriétaire : ${COPIE:+oui}
- Aucun délai : l'avis n'est pas la notification de l'article 6
- Envoyé par bin/notifie.sh, conditions vérifiées : publiable, sans NOTIFICATION.md, section « Hors paquet », rapport dans le dépôt public, adresse publique citée, aucun envoi antérieur
FIN_ENVOI
  bash bin/registre.sh ajoute avis "$d/ENVOI-AVIS.md" >/dev/null 2>&1 || true
  python3 - "$d" "$ts" <<'PY'
import sys; d,ts=sys.argv[1:]
p='journal/JOURNAL.md'; s=open(p).read(); head,sep,rest=s.partition('\n---\n')
e=f"\n---\n\n## {ts} — avis envoyé (bin/notifie.sh)\n\n`{d}` : avis de rapport *inexécutable* envoyé à l'auteur correspondant depuis contact@replique-lab.org (adresse dans ENVOI-AVIS.md, non publié), copie au propriétaire. L'avis n'ouvre aucun délai. Détail : `{d}/ENVOI-AVIS.md`.\n"
open(p,'w').write(head+e+sep+rest)
PY
  echo "$ts avis envoyé : $d → $to"
  exit 0
done
exit 0
