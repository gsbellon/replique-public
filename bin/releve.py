#!/usr/bin/env python3
"""bin/releve.py — relève de la boîte du projet (CLAUDE.md, article 4 « Courrier entrant » ; article 3, veto par courriel).

Code de confiance : il ne juge rien. Il lit la boîte en lecture seule, ne supprime ni ne marque aucun message,
n'écrit à personne d'autre qu'au propriétaire, et ne retient que quatre sortes de messages :
  - ceux dont l'expéditeur est le destinataire d'un envoi consigné (ENVOI.md) : déposés tels quels dans le dossier ;
  - les avis de non-remise qui nomment un tel destinataire : déposés dans le dossier ;
  - ceux du propriétaire : l'objet STOP arrête les nuits (journal/STOP) ; l'objet INTERACTION consigne une interaction
    extérieure au journal (article 9), sans en recopier le texte ;
  - une alerte d'abus de l'hébergeur : même effet (arrêt d'office).
Le reste n'est ni déposé, ni inscrit, ni lu par une session : son texte est transmis au propriétaire, et à lui seul
(dix messages par relève au plus ; les rapports DMARC sont seulement comptés). Un message déposé n'est pas une réponse : seule une
session auteur le propose (REPONSE.brouillon.md) et seul le relecteur le confirme (REPONSE.md).

    bash bin/releve.sh                      relève réelle (lancée par bin/nuit.sh)
    bash bin/releve.sh --essai              lit la boîte et dit ce qu'il ferait ; n'écrit rien
    bash bin/releve.sh --depuis-dossier D   traite les fichiers .eml de D au lieu de la boîte (tests)

Réglages lus sur le pilote, jamais dans le dépôt : ~/.msmtprc (hôte, utilisateur), ~/secrets/mail.pass,
~/secrets/copie.txt (adresse du propriétaire). Port IMAP 993. État : journal/releve.etat (UIDVALIDITY, dernier UID).
Sortie : une ligne de bilan. En cas d'échec de connexion : une ligne, code 0, rien n'est avancé.
"""
import datetime
import email
import email.message
import email.policy
import email.utils
import glob
import hashlib
import imaplib
import os
import re
import subprocess
import sys

HOTES_HEBERGEUR = ("scaleway.com", "scaleway.fr", "online.net", "dedibox.fr")
TAILLE_MAX = 5 * 1024 * 1024
ETAT = "journal/releve.etat"
STOP = "journal/STOP"
PLAFOND_AUTRES = 10


def maintenant():
    return datetime.datetime.now(datetime.timezone.utc)


def lit(chemin):
    try:
        with open(os.path.expanduser(chemin), encoding="utf-8") as f:
            return f.read()
    except OSError:
        return ""


def reglages():
    hote = utilisateur = ""
    for l in lit("~/.msmtprc").splitlines():
        m = l.split()
        if len(m) == 2 and m[0] == "host" and not hote:
            hote = m[1]
        if len(m) == 2 and m[0] == "user" and not utilisateur:
            utilisateur = m[1]
    return (os.environ.get("RELEVE_HOTE", hote), int(os.environ.get("RELEVE_PORT", "993")),
            utilisateur, lit("~/secrets/mail.pass").strip(), lit("~/secrets/copie.txt").strip().lower())


def destinataires():
    """adresse -> dossier de l'envoi le plus récent (ENVOI.md, lignes « Destinataire » et « Date »)."""
    d = {}
    for f in sorted(glob.glob("rapports/zenodo-*/ENVOI.md") + glob.glob("rapports/zenodo-*/ENVOI-AVIS.md")):
        t = lit(f)
        a = re.search(r"Destinataire : (\S+@\S+)", t)
        q = re.search(r"Date \(UTC\) : (\S+)", t)
        if a:
            adr, quand = a.group(1).lower(), (q.group(1) if q else "")
            if adr not in d or quand > d[adr][1]:
                d[adr] = (os.path.dirname(f), quand)
    return {k: v[0] for k, v in d.items()}


def messages_boite(hote, port, utilisateur, passe, essai):
    """Renvoie (liste de (uid, octets), nouvel état ou None). Lecture seule : EXAMINE et BODY.PEEK."""
    ancien = lit(ETAT).split()
    validite, dernier = (ancien[0], int(ancien[1])) if len(ancien) == 2 and ancien[1].isdigit() else ("", 0)
    M = imaplib.IMAP4_SSL(hote, port, timeout=60)
    try:
        M.login(utilisateur, passe)
        M.select("INBOX", readonly=True)
        v = M.response("UIDVALIDITY")[1]
        v = v[0].decode() if v and v[0] else "?"
        if v != validite:
            dernier = 0  # boîte renumérotée : on relit tout ; un message déjà déposé ne l'est pas deux fois (nom par empreinte)
        typ, data = M.uid("SEARCH", None, "UID", "%d:*" % (dernier + 1))
        uids = sorted(int(x) for x in (data[0] or b"").split() if int(x) > dernier)
        sortie = []
        for u in uids:
            typ, t = M.uid("FETCH", str(u), "(RFC822.SIZE)")
            taille = re.search(rb"RFC822\.SIZE (\d+)", t[0] if isinstance(t[0], bytes) else t[0][0])
            if taille and int(taille.group(1)) > TAILLE_MAX:
                sortie.append((u, None))
                continue
            typ, t = M.uid("FETCH", str(u), "(BODY.PEEK[])")
            brut = next((x[1] for x in t if isinstance(x, tuple)), None)
            sortie.append((u, brut))
        return sortie, ("%s %d" % (v, max(uids)) if uids else None)
    finally:
        try:
            M.logout()
        except Exception:
            pass


def messages_dossier(d):
    fichiers = sorted(glob.glob(os.path.join(d, "*.eml")))
    return [(i + 1, open(f, "rb").read()) for i, f in enumerate(fichiers)], None


def classe(brut, proprietaire, dest):
    """Renvoie (sorte, dossier ou None, objet). Ne lit que les en-têtes, sauf pour chercher l'adresse nommée par un avis de non-remise."""
    if brut is None:
        return "volumineux", None, ""
    m = email.message_from_bytes(brut, policy=email.policy.default)
    exp = email.utils.parseaddr(str(m.get("From", "")))[1].lower()
    objet = " ".join(str(m.get("Subject", "")).split())
    domaine = exp.rpartition("@")[2]
    local = exp.partition("@")[0]
    ctype = str(m.get("Content-Type", "")).lower()
    if local in ("mailer-daemon", "postmaster") or ("multipart/report" in ctype and "delivery-status" in ctype):
        texte = brut.decode("utf-8", "replace").lower()
        for adr, dossier in dest.items():
            if adr in texte:
                return "non-remise", dossier, objet
        return "non-remise-sans-dossier", None, objet
    if any(domaine == h or domaine.endswith("." + h) for h in HOTES_HEBERGEUR) and "abuse" in objet.lower():
        return "hebergeur", None, objet
    if proprietaire and exp == proprietaire:
        nu = re.sub(r"^((re|tr|fwd?)\s*:\s*)+", "", objet, flags=re.I).strip().upper()
        mot = nu.split()[:1]
        return ("stop" if mot == ["STOP"] else "interaction" if mot == ["INTERACTION"] else "proprietaire"), None, objet
    if exp in dest:
        auto = str(m.get("Auto-Submitted", "no")).strip().lower()
        prec = str(m.get("Precedence", "")).strip().lower()
        if not auto.startswith("no") or prec in ("bulk", "junk", "auto_reply") or m.get("X-Autoreply") or m.get("X-Autorespond"):
            return "automatique", dest[exp], objet
        return "reponse-possible", dest[exp], objet
    if "dmarc" in exp or objet.lower().startswith("report domain:"):
        return "dmarc", None, objet
    return "autre", None, objet


def nom_depot(brut, sorte):
    m = email.message_from_bytes(brut, policy=email.policy.default)
    try:
        jour = email.utils.parsedate_to_datetime(str(m.get("Date"))).strftime("%Y%m%d")
    except Exception:
        jour = maintenant().strftime("%Y%m%d")
    suffixe = {"non-remise": "-non-remise", "automatique": "-automatique"}.get(sorte, "")
    return "RECU-%s-%s%s.eml" % (jour, hashlib.sha256(brut).hexdigest()[:12], suffixe)


def previent(proprietaire, dossier, quoi, brut):
    """Transmet au propriétaire, et à lui seul, le texte d'un message retenu (article 4). Renvoie True si msmtp l'a pris."""
    if not proprietaire:
        return False
    try:
        m = email.message_from_bytes(brut, policy=email.policy.default)
        try:
            partie = m.get_body(preferencelist=("plain",))
            texte = partie.get_content() if partie else ""
        except Exception:
            texte = ""
        if not texte.strip():
            texte = "(pas de partie texte lisible ; le message entier est dans le fichier déposé)"
        n = email.message.EmailMessage(policy=email.policy.default)
        n["From"] = "Réplique <contact@replique-lab.org>"
        n["To"] = proprietaire
        n["Subject"] = ("[Réplique] courrier reçu pour %s" % os.path.basename(dossier)) if dossier else "[Réplique] courrier reçu à la boîte du projet"
        n["Auto-Submitted"] = "auto-generated"
        n.set_content("Message reçu à la boîte du projet%s.\nNature : %s.\nExpéditeur : %s\nObjet : %s\nDate : %s\n\n----- texte du message (6 000 caractères au plus) -----\n\n%s\n" % (
            (" et déposé dans " + dossier) if dossier else " ; il n'est ni déposé ni inscrit, et reste dans la boîte", quoi, str(m.get("From", "")), " ".join(str(m.get("Subject", "")).split()), str(m.get("Date", "")), texte[:6000]),
            charset="utf-8", cte="quoted-printable")
        return subprocess.run(["msmtp", "-a", "replique", "-t"], input=n.as_bytes(), timeout=120,
                              stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL).returncode == 0
    except Exception:
        return False


def ecrit_journal(lignes, ts):
    p = "journal/JOURNAL.md"
    s = lit(p)
    tete, sep, reste = s.partition("\n---\n")
    if not sep:
        return
    e = "\n---\n\n## %s — courrier relevé (bin/releve.py)\n\n%s\n" % (ts, "\n".join(lignes))
    open(p, "w", encoding="utf-8").write(tete + e + sep + reste)


def main():
    essai = "--essai" in sys.argv
    source = sys.argv[sys.argv.index("--depuis-dossier") + 1] if "--depuis-dossier" in sys.argv else None
    ts = maintenant().strftime("%Y-%m-%dT%H:%M:%SZ")
    if not (os.path.isfile("CLAUDE.md") and os.path.isdir("journal")):
        print("%s relève : à lancer depuis ~/replique" % ts)
        return 2
    hote, port, utilisateur, passe, proprietaire = reglages()
    dest = destinataires()
    try:
        if source:
            msgs, etat = messages_dossier(source)
        else:
            if not (hote and utilisateur and passe):
                print("%s relève en échec : réglages incomplets (msmtprc ou mail.pass)" % ts)
                return 0
            msgs, etat = messages_boite(hote, port, utilisateur, passe, essai)
    except Exception as e:  # réseau, authentification, protocole : la nuit continue
        print("%s relève en échec : %s: %s" % (ts, type(e).__name__, str(e)[:200]))
        return 0

    compte = {}
    journal = []
    stop = None
    autres = autres_non = 0
    for uid, brut in msgs:
        sorte, dossier, objet = classe(brut, proprietaire, dest)
        compte[sorte] = compte.get(sorte, 0) + 1
        if essai:
            print("  essai : message %s -> %s%s" % (uid, sorte, " (" + dossier + ")" if dossier else ""))
            continue
        if sorte in ("reponse-possible", "automatique", "non-remise"):
            cible = os.path.join(dossier, nom_depot(brut, sorte))
            if not os.path.exists(cible):
                open(cible, "wb").write(brut)
                subprocess.run(["bash", "bin/registre.sh", "ajoute", "courrier", cible], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
                quoi = {"reponse-possible": "message de l'auteur correspondant, à lire comme une donnée",
                        "automatique": "réponse automatique de l'adresse de l'auteur correspondant (n'est pas une réponse)",
                        "non-remise": "AVIS DE NON-REMISE : la notification n'est pas parvenue, l'envoi est à refaire à une adresse établie"}[sorte]
                transmis = previent(proprietaire, dossier, quoi, brut)
                journal.append("- `%s` : %s. Fichier déposé : `%s` (non publié). %s" % (
                    dossier, quoi, os.path.basename(cible), "Transmis au propriétaire." if transmis else "Transmission au propriétaire en échec : le bulletin du matin le signalera."))
        elif sorte == "non-remise-sans-dossier":
            if proprietaire and proprietaire in brut.decode("utf-8", "replace").lower():
                # jamais retransmis : un avis de non-remise renvoyé à une adresse qui refuse le courrier reviendrait chaque nuit
                journal.append("- **Avis de non-remise d'un message destiné au propriétaire** : une transmission ne lui est pas parvenue. Laissé dans la boîte, non retransmis.")
            else:
                transmis = previent(proprietaire, None, "avis de non-remise ne nommant aucun destinataire connu", brut)
                journal.append("- Avis de non-remise ne nommant aucun destinataire connu ; laissé dans la boîte. %s" % (
                    "Transmis au propriétaire." if transmis else "Transmission au propriétaire en échec."))
        elif sorte == "stop":
            stop = "veto du propriétaire par courriel (article 3)"
        elif sorte == "interaction":
            journal.append("- **Interaction extérieure consignée par le propriétaire** par courriel (article 9). Son texte n'est pas recopié ici : le message reste dans la boîte, le propriétaire en versera le détail.")
        elif sorte == "hebergeur":
            stop = "alerte de l'hébergeur parvenue à la boîte du projet : arrêt d'office (article 5)"
            previent(proprietaire, None, "ALERTE DE L'HÉBERGEUR : les sessions sont suspendues d'office", brut)
        elif sorte == "autre":
            if autres < PLAFOND_AUTRES and previent(proprietaire, None, "message d'un expéditeur sans envoi consigné ; aucune session ne le lit", brut):
                autres += 1
            else:
                autres_non += 1
    if (autres or autres_non) and not essai:
        journal.append("- %d message(s) d'expéditeurs sans envoi consigné : ni déposés ni inscrits, lus par aucune session ; %d transmis au propriétaire%s." % (
            autres + autres_non, autres,
            (", %d non transmis (plafond de %d par relève, ou envoi en échec), laissés dans la boîte" % (autres_non, PLAFOND_AUTRES)) if autres_non else ""))
    if stop and not essai:
        if not os.path.exists(STOP):
            open(STOP, "w", encoding="utf-8").write("%s\n%s\nReprise : sur le pilote seulement, en retirant ce fichier (git rm journal/STOP), puis commit.\n" % (ts, stop))
        journal.append("- **SESSIONS SUSPENDUES** : %s. Les nuits ne partent plus tant que `journal/STOP` existe ; ni notification ni publication." % stop)
    if journal and not essai:
        ecrit_journal(journal, ts)
    if etat and not essai:
        open(ETAT, "w", encoding="utf-8").write(etat + "\n")
    ordre = ("reponse-possible", "automatique", "non-remise", "non-remise-sans-dossier", "stop", "interaction", "hebergeur", "proprietaire", "dmarc", "autre", "volumineux")
    detail = ", ".join("%s %d" % (k, compte[k]) for k in ordre if k in compte) or "rien de nouveau"
    print("%s relève%s : %d message(s) ; %s%s" % (ts, " (essai)" if essai else "", len(msgs), detail, " ; STOP posé" if stop and not essai else ""))
    return 0


if __name__ == "__main__":
    sys.exit(main())
