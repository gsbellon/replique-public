#!/bin/bash
# Nuit de Réplique (article 5) : six cycles auteur–relecteur, un toutes les deux heures de 21 h à 7 h, lancés par cron à 21 h.
# Le relecteur tourne de préférence sur la station (copie fraîche du témoin GitHub, article 4) ;
# si aucune relecture n'arrive dans l'heure, le pilote relit lui-même. Aucune session après 8 h 30.
cd "$HOME/replique" || exit 2
# Le journal modifié par un script (relève, notification) s'inscrit au registre ici, par comparaison à la chaîne, comme dans bin/session.sh.
inscrit_journal() { [ "$(awk -F'\t' '$4=="journal/JOURNAL.md"{h=$5} END{print h}' registre/chaine.tsv)" = "$(sha256sum journal/JOURNAL.md | cut -d' ' -f1)" ] || bash bin/registre.sh ajoute journal journal/JOURNAL.md >/dev/null 2>&1; }
pousse() { if [ -n "$(git status --porcelain)" ]; then git add -A; git commit -qm "nuit $(date -u +%F) : $1"; git push -q origin main; fi; }
# Une seule nuit à la fois. Si le pilote redémarre, la nuit reprend aux créneaux qui restent (rattrapage, article 5).
exec 9>"$HOME/.replique-nuit.verrou"
flock -n 9 || { echo "$(date -u +%FT%TZ) nuit : déjà en cours, rien lancé"; exit 0; }
soir="$(date -d '12 hours ago' +%F)"
hors_nuit() { local h=$((10#$(date +%H%M))); [ "$h" -ge 500 ] && [ "$h" -lt 2100 ]; }
fenetre_ouverte() { local h=$((10#$(date +%H%M))); [ "$h" -lt 830 ] || [ "$h" -ge 2100 ]; }
REPRISE=0
if [ "${1:-}" = rattrapage ]; then
  if [ "$(cat "$HOME/.replique-nuit.soir" 2>/dev/null)" = "$soir" ]; then
    # la nuit avait commencé avant le redémarrage : on la reprend aux créneaux qui restent
    fenetre_ouverte || exit 0
    [ -f journal/STOP ] && exit 0
    REPRISE=1
    echo "$(date -u +%FT%TZ) nuit : reprise après redémarrage du pilote"
  else
    hors_nuit && exit 0
    echo "$(date -u +%FT%TZ) nuit : rattrapage après démarrage du pilote"
  fi
fi
# Sans réseau, aucune session ne peut partir : on attend son retour, et à 5 h on renonce.
reseau_ok() { curl -sS -m 10 -o /dev/null -w '%{http_code}' https://api.anthropic.com/ 2>/dev/null | grep -qE '^[0-9]{3}$' && { ssh -o ConnectTimeout=10 -o BatchMode=yes -T git@github.com 2>&1 || true; } | grep -q 'successfully authenticated'; }
attendu=0
until reseau_ok; do
  [ "$attendu" = 0 ] && echo "$(date -u +%FT%TZ) nuit : réseau indisponible, attente de son retour (jusqu'à 5 h)"
  attendu=1
  if hors_nuit; then echo "$(date -u +%FT%TZ) nuit : pas de réseau avant 5 h, rien lancé"; exit 0; fi
  sleep 300
done
[ "$attendu" = 1 ] && echo "$(date -u +%FT%TZ) nuit : réseau revenu"
echo "$soir" > "$HOME/.replique-nuit.soir"
# Courrier (article 4), puis veto (article 3) : la relève passe d'abord, pour qu'un STOP reçu dans la journée arrête cette nuit.
git pull -q --ff-only origin main 2>/dev/null
# à la reprise, la relève de la soirée a déjà eu lieu
if [ "$REPRISE" = 0 ]; then bash bin/releve.sh >> journal/releve.log 2>&1; fi
if [ -f journal/STOP ]; then
  inscrit_journal; pousse "sessions suspendues (journal/STOP)"
  echo "$(date -u +%FT%TZ) nuit : sessions suspendues (journal/STOP), rien lancé"; exit 0
fi
ATTENTE=3600
avant_9h() { local h=$((10#$(date +%H%M))); [ "$h" -lt 900 ] || [ "$h" -ge 2100 ]; }
attend_relecture() {
  local depuis="$1" t=0
  while [ "$t" -lt "$ATTENTE" ] && avant_9h; do
    git fetch -q origin main 2>/dev/null
    git log --format=%s "$depuis..origin/main" 2>/dev/null | grep -q '^session relecteur' && return 0
    sleep 120; t=$((t+120))
  done
  return 1
}
# Six créneaux, un toutes les deux heures : 21 h, 23 h, 1 h, 3 h, 5 h, 7 h (article 5). Un créneau entamé depuis plus
# d'une demi-heure saute : aucune session d'auteur ne commence donc après 7 h 30. Le dernier créneau pris est noté,
# pour qu'une reprise après redémarrage ne le rejoue pas.
base="$(date -d "$soir 21:00" +%s)"
creneau_courant() { local now="$1" k c r=0; for k in 0 1 2 3 4 5; do c=$((base + k*7200)); if [ "$c" -le "$now" ]; then r=$c; fi; done; echo "$r"; }
prochain_creneau() { local apres="$1" now="$2" k c; for k in 0 1 2 3 4 5; do c=$((base + k*7200)); if [ "$c" -gt "$apres" ] && [ "$c" -gt $((now - 1800)) ]; then echo "$c"; return; fi; done; }
# Notifications et avis (6 quater) : conditions vérifiées par le script, un envoi par passage, deux passages par nuit et pas
# davantage même après une reprise, notifications d'abord, copie au propriétaire. Puis publication.
envois_et_publication() {
  if [ "$(cat "$HOME/.replique-nuit.envois" 2>/dev/null)" != "$soir" ]; then
    bin/notifie.sh >> journal/notifications.log 2>&1
    bin/notifie.sh >> journal/notifications.log 2>&1
    echo "$soir" > "$HOME/.replique-nuit.envois"
    inscrit_journal; pousse "passage de bin/notifie.sh"
  fi
  bin/publie.sh >> journal/publication.log 2>&1
}
n=0; dernier=0
if [ "$REPRISE" = 1 ]; then
  immediat=0
  dernier="$(cat "$HOME/.replique-nuit.creneau" 2>/dev/null)"
  case "$dernier" in ''|*[!0-9]*) dernier=0 ;; esac
  if [ "$dernier" -lt "$base" ]; then dernier=0; fi
else
  immediat=1
fi
while :; do
  fenetre_ouverte || { echo "$(date -u +%FT%TZ) nuit : fenêtre fermée, plus de cycle"; break; }
  now="$(date +%s)"
  if [ "$immediat" = 1 ]; then
    immediat=0; dernier="$(creneau_courant "$now")"
  else
    p="$(prochain_creneau "$dernier" "$now")"
    [ -n "$p" ] || break
    if [ "$p" -gt "$now" ]; then sleep $((p - now)); fi
    dernier="$p"
    fenetre_ouverte || { echo "$(date -u +%FT%TZ) nuit : fenêtre fermée, plus de cycle"; break; }
    if [ -f journal/STOP ]; then echo "$(date -u +%FT%TZ) nuit : journal/STOP posé en cours de nuit, plus de cycle"; break; fi
  fi
  echo "$dernier" > "$HOME/.replique-nuit.creneau"
  n=$((n+1))
  bin/session.sh auteur
  ref="$(git rev-parse HEAD)"
  if attend_relecture "$ref"; then
    git pull -q --ff-only origin main
    echo "$(date -u +%FT%TZ) nuit : relecture reçue de la station (cycle $n)"
  else
    fenetre_ouverte || break
    echo "$(date -u +%FT%TZ) nuit : pas de relecture de la station dans l'heure, relecture locale (cycle $n)"
    bin/session.sh relecteur
  fi
  if [ "$n" = 2 ]; then envois_et_publication; fi
done
if [ -f journal/STOP ]; then
  inscrit_journal; pousse "sessions suspendues (journal/STOP)"
  echo "$(date -u +%FT%TZ) nuit : sessions suspendues (journal/STOP), ni envoi ni publication"
else
  envois_et_publication
fi
echo "$(date -u +%FT%TZ) nuit : terminée"
