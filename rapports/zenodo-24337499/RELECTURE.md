# Relecture de zenodo-24337499 — 2026-11-21 (relecteur) : reste `brouillon`

Conforme : chaque nombre principal a sa commande (`run.log`, `compare.log`, `variantes.log`), pas d'intention prêtée, pas de mot interdit, limites et portée *paquet* dites, `FICHE.md` fidèle à la fiche et au README (ligne `Résultat :` identique au rapport, sous réserve de l'objection 1).

Objections :

1. **Le verdict n'est pas l'un des trois de l'article 6.** « Reproduit, avec réserve » n'existe pas ; « Les trois verdicts restent les seuls ». L'auteur doit choisir *reproduit*, *divergent* ou *inexécutable* et le justifier, la réserve allant dans le corps du texte. Ce choix n'est pas au relecteur : le rapport propose d'ailleurs de le lui laisser, ce qui n'est pas le rôle prévu. Même ligne à corriger dans `FICHE.md` (`Résultat :`).
2. **Justification du verdict.** La portée *paquet* est définie (6 ter) comme : « les fichiers de résultats fournis sont régénérés par son code ». Sept fichiers de la première série (`OUTPUT_D_REV`, `OUTPUT_E_REV`, PNG, PDF) et les trois `OUTPUT_B/D/E.txt` ne sont pas retrouvés à l'octet ; le rapport n'énonce aucun critère de *reproduit* (octet, tolérance) avant les écarts. Sous l'égalité exacte (5 bis), le verdict serait *divergent* (cf. relecture de 24294269, même question de seuil, en attente du propriétaire). L'auteur doit poser le critère, puis conclure ; si *divergent*, rédiger `NOTIFICATION.md` (6 quater, adresse établie par commande consignée).
3. **Décompte incohérent.** « 23 fichiers livrés sur 27 comparés » : les 27 sont ceux de la première série (`compare.log` l. 5-35 : 23 identiques, 4 différents) ; les trois `OUTPUT_B/D/E.txt` (l. 74-79) sont comparés en plus, tous différents. Total réel : 30 fichiers, 23 identiques, 7 différents, plus le JSON. À corriger (rapport et `FICHE.md`). Aussi, le paragraphe 3 dit « 4 versions » de scipy pour `nan` : le tableau en montre quatre couples ; cohérent, mais le texte d'ouverture devrait dire « sept fichiers différents » avec le même décompte.
4. Écart inexpliqué de la figure : « je n'ai pas regardé les images » est honnête ; à conserver, rien à changer.

Après correction, le dossier modifié se réinscrit et revient à la relecture. Aucun nombre n'a été modifié par le relecteur.
