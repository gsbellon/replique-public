#!/bin/bash
# bin/publie.sh — sas de publication (6 quater). Copie dans le dépôt public ce qui peut l'être, et rien d'autre.
# Publié : contrat, README, prompts, bin, registre, USAGE.tsv, SIGNATURE, journal avec quatorze jours de retard,
# rapports `publiable` ou `retiré` dont l'embargo est levé (non divergent ; ou divergent avec ENVOI.md de plus de 14 jours, ou REPONSE.md).
# Jamais publié : NOTIFICATION.md, ENVOI*, AVIS* (avis et brouillon d'avis) et le courrier reçu (RECU-*, adresses de tiers), journal/sessions, rapports en brouillon ou sous embargo.
# Le journal publié s'arrête avant la plus ancienne entrée qui nomme un dossier sous embargo : rien d'un rapport
# divergent ne sort avant la fin du délai de l'article 6, pas même par le journal (correctif du 2026-11-13).
set -uo pipefail
cd "$HOME/replique" || exit 2
PUB="$HOME/publication"; DEPOT_PUBLIC="git@github-public:gsbellon/replique-public.git"
# Divergent : le rapport le dit sur sa ligne de verdict, ou une NOTIFICATION.md existe (elle ne s'écrit que pour un divergent).
# La seconde condition date du 30/11 : un rapport corrigé en divergent sans reprendre la ligne de verdict avait été publié.
est_divergent() { [ -f "$1/NOTIFICATION.md" ] || grep -qi 'verdict[^:]*: \*\*divergent\*\*' "$1/RAPPORT.md" 2>/dev/null; }
# Conforme : RAPPORT.md est tel que sa dernière inscription au registre (6 quater).
conforme() { [ "$(awk -F'\t' -v p="$1/RAPPORT.md" '$4==p{h=$5} END{print h}' registre/chaine.tsv)" = "$(sha256sum "$1/RAPPORT.md" | cut -d' ' -f1)" ]; }
# Sous embargo : rapport divergent, sans réponse jointe, et non notifié, ou notifié depuis quatorze jours au plus,
# ou dont la notification est revenue non remise depuis l'envoi.
sous_embargo() {
  local d="$1" fin envoi nr
  est_divergent "$d" || return 1
  [ -f "$d/REPONSE.md" ] && return 1
  [ -f "$d/ENVOI.md" ] || return 0
  envoi="$(grep -m1 'Date (UTC)' "$d/ENVOI.md" | grep -o '[0-9]\{4\}-[0-9]\{2\}-[0-9]\{2\}' | head -1 | tr -d -)"
  for nr in "$d"/RECU-*-non-remise.eml; do
    [ -f "$nr" ] || continue
    nr="${nr##*/RECU-}"; nr="${nr%%-*}"
    [ -n "$envoi" ] && [ "$nr" -ge "$envoi" ] 2>/dev/null && return 0
  done
  fin="$(grep -m1 "jusqu" "$d/ENVOI.md" | grep -o '[0-9]\{4\}-[0-9]\{2\}-[0-9]\{2\}' | tail -1)"
  [ -n "$fin" ] && [ "$(date -u +%F)" \> "$fin" ] && return 1
  return 0
}
if [ ! -d "$PUB/.git" ]; then git clone -q "$DEPOT_PUBLIC" "$PUB" 2>/dev/null || { mkdir -p "$PUB" && git -C "$PUB" init -q -b main && git -C "$PUB" remote add origin "$DEPOT_PUBLIC"; }; fi
git -C "$PUB" pull -q --ff-only origin main 2>/dev/null || true
rm -rf "$PUB/rapports" "$PUB/journal" "$PUB/registre" "$PUB/bin" "$PUB/prompts"
mkdir -p "$PUB/rapports" "$PUB/journal"
cp CLAUDE.md README.md "$PUB/"; [ -f CLAUDE.en.md ] && cp CLAUDE.en.md "$PUB/"
# Constat de l'échéance (article 9), écrit par bin/echeance.sh : publié tel quel, il ne nomme aucun dossier.
rm -f "$PUB/ECHEANCE.md"; [ -f ECHEANCE.md ] && cp ECHEANCE.md "$PUB/"
cp -r bin prompts registre "$PUB/"; cp journal/USAGE.tsv "$PUB/journal/" 2>/dev/null; cp rapports/SIGNATURE.md "$PUB/rapports/" 2>/dev/null
EMBARGO=""
for d in rapports/zenodo-*/; do d="${d%/}"; sous_embargo "$d" && EMBARGO="$EMBARGO ${d##*zenodo-}"; done
echo "$(date -u +%FT%TZ) dossiers sous embargo :${EMBARGO:- aucun}"
# Registre publié : les lignes d'un dossier sous embargo sont réduites à leur numéro et à leurs hachages (6 quater, v2.5).
# En cas d'échec, rien n'est publié : mieux vaut une nuit sans publication qu'un registre en clair.
if [ -n "$EMBARGO" ]; then
python3 -I - registre/chaine.tsv "$PUB/registre/chaine.tsv" $EMBARGO <<'PY' || { echo "$(date -u +%FT%TZ) réduction du registre en échec : publication abandonnée"; exit 5; }
import sys
src,out,ids=sys.argv[1],sys.argv[2],sys.argv[3:]
cles=['zenodo-'+x for x in ids]; sortie=[]; n=0
for l in open(src,encoding='utf-8').read().split('\n'):
    c=l.split('\t')
    if len(c)==7 and any(k in c[3] for k in cles): l='\t'.join((c[0],c[5],c[6])); n+=1
    sortie.append(l)
if any(k in l for l in sortie for k in cles): sys.exit('identifiant sous embargo encore présent')
open(out,'w',encoding='utf-8').write('\n'.join(sortie))
print(f'registre publié : {n} lignes réduites')
PY
fi
python3 - "$PUB/journal/JOURNAL.md" $EMBARGO <<'PY'
import re,sys,datetime
out=sys.argv[1]; ids=sys.argv[2:]; s=open('journal/JOURNAL.md').read(); head,sep,rest=s.partition('\n---\n')
limite=(datetime.datetime.now(datetime.timezone.utc)-datetime.timedelta(days=14)).strftime('%Y-%m-%d')
blocs=rest.split('\n---\n')
# Entrées de la plus récente à la plus ancienne : on ne garde que celles qui suivent, dans le fichier, la plus ancienne entrée nommant un dossier sous embargo.
coupe=max([i for i,b in enumerate(blocs) if any(x in b for x in ids)],default=-1)
garde=[b for i,b in enumerate(blocs) if i>coupe and (m:=re.search(r'^## (\d{4}-\d{2}-\d{2})',b.strip(),re.M)) and m.group(1)<=limite]
note='\n\n> Journal publié avec quatorze jours de retard (article 6 quater)'+(', et arrêté avant la première entrée qui nomme un rapport sous embargo (article 6)' if coupe>=0 else '')+' ; le journal complet est dans le dépôt de travail, privé.\n'
open(out,'w').write(head+note+sep+'\n---\n'.join(garde))
PY
for d in rapports/zenodo-*/; do
  d="${d%/}"; r="$d/RAPPORT.md"; [ -f "$r" ] || continue
  grep -q 'état : publiable\|état : retiré' "$r" || continue
  sous_embargo "$d" && continue
  conforme "$d" || { echo "$(date -u +%FT%TZ) $d : RAPPORT.md non conforme à sa dernière inscription, non publié"; continue; }
  mkdir -p "$PUB/$d" && cp -r "$d/." "$PUB/$d/" && rm -f "$PUB/$d/NOTIFICATION.md" "$PUB/$d"/ENVOI* "$PUB/$d"/AVIS* "$PUB/$d"/*.brouillon.md "$PUB/$d"/*.tmp "$PUB/$d"/RECU-*
done
# Un fichier publié ne nomme pas un dossier sous embargo (6 quater, revue n° 9). Les mentions antérieures à la règle
# sont listées dans journal/MENTIONS-CONNUES.txt (non publié) ; toute autre est signalée ici, et le bulletin en fait une anomalie.
nouvelles=""
for x in $EMBARGO; do
  while IFS= read -r f; do
    [ -n "$f" ] || continue
    f="${f#"$PUB"/}"
    grep -qxF "$x $f" journal/MENTIONS-CONNUES.txt 2>/dev/null || nouvelles="$nouvelles $x:$f"
  done < <(grep -rl --exclude-dir=.git -- "$x" "$PUB" 2>/dev/null)
done
if [ -n "$nouvelles" ]; then echo "$(date -u +%FT%TZ) mention nouvelle d'un dossier sous embargo dans un fichier publié :$nouvelles"; fi
cd "$PUB" && git add -A
if ! git diff --cached --quiet; then git -c user.name=replab -c user.email=replab@replique-pilote commit -qm "publication $(date -u +%FT%TZ)" && git push -q -u origin main && echo "$(date -u +%FT%TZ) publication poussée"; else echo "$(date -u +%FT%TZ) rien à publier"; fi
