#!/usr/bin/env python3
"""Écrit le corps text/plain décodé d'un message RECU-*.eml, sans les en-têtes.

Usage : python3 -I bin/corps_recu.py <RECU.eml> <sortie.txt>

Le texte est écrit tel quel (aucun jugement) ; le message cité (ligne de
soulignés suivie de « From: ») est conservé : c'est à l'auteur de la session
de désigner la partie qui est la réponse.
"""
import sys
from email import policy
from email.parser import BytesParser

with open(sys.argv[1], "rb") as f:
    msg = BytesParser(policy=policy.default).parse(f)
part = msg.get_body(preferencelist=("plain",))
texte = part.get_content()
with open(sys.argv[2], "w", encoding="utf-8", newline="\n") as f:
    f.write(texte)
