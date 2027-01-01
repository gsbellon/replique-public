# Critère de verdict — écrit avant toute exécution (article 6 ter)

Paquet : Zenodo 25846776 (`CAOR_V36_Checked_Zenodo.zip`, MD5 `6d81dd96…`, voir `telechargement.log`), version 3.6. Le README cite un article (titre dans la fiche) sans DOI ; aucune lecture de l'article : portée **paquet**.

Commandes documentées (README.md, « Quick start »), depuis la racine du paquet extrait, dans l'ordre : `python reproduce.py check`, `python reproduce.py validation --output independent`, `python reproduce.py render --output figures`. Les modes `extension` et `full` exigent les archives UCI (`bike.zip`, `seoul.zip`) « obtained separately » : hors de cette exécution, parce que la sortie réseau d'un paquet inconnu se limite aux dépôts nommés et que ces archives n'entrent pas dans le paquet ; ils sont dits non exécutés, et leurs sorties (six tables S6 issues des données UCI, etc.) ne sont pas régénérées. Exécution : image verrouillée (`Containerfile` : Python 3.12.16 par empreinte, `code/requirements.txt` en versions exactes), sans réseau, sans capacité, racine en lecture seule, copie du paquet montée en écriture ; une exécution de chaque commande.

Couverture visée : *régénération* limitée aux sorties que ces modes régénèrent (mode `validation` : contrôles des exemples du théorème 10, spectres, sélection contre énumération, test de risque minimal a posteriori ; mode `render` : figures et fragments de tableaux à partir des résultats livrés) ; *contrôles internes* pour `check` (empreintes `SHA256SUMS`, `code/verify.py` contre `reference/`).

Critère de *reproduit* :

1. Les trois commandes sortent avec le code 0, assertions actives (aucune option d'optimisation).
2. Les contrôles du paquet passent : `Package integrity OK`, `verify.py`, `compare36.py` (« compare all nine S6 CSV files against the archived values, excluding time fields »).
3. Chaque CSV que le mode `validation` écrit (fichiers `*36.csv` et ceux de `witness36`, `audit36`, `enumerate36`, `stress36`, `summary36`) est comparé au fichier de `reference/` par `bin/compare_csv.py --rtol 1e-6 --atol 1e-9`, sauf les colonnes de temps, que le paquet exclut lui-même et que le rapport nomme hors verdict. Les fichiers que `reproduce.py` ne fait que recopier depuis `reference/` (`*36.csv` copiés avant les scripts) ne comptent pas comme régénérés si aucun script ne les réécrit : le rapport le vérifie script par script et le dit.
4. Les figures et `.tex` du mode `render` (PDF/PNG) ne se comparent pas : hors verdict ; les `.tex` se comparent aux fichiers du paquet, s'il y en a, par `bin/compare_txt.py`.
5. Aucun fichier livré n'est modifié (`sha256sum -c SHA256SUMS` avant et après).

Un seul écart au-delà de ce critère fait un *divergent* ; un échec d'exécution du paquet tel que livré fait un *inexécutable*, avec correction minimale nommée en « Hors paquet » si elle existe.
Tolérance : celle du contrat (`--rtol 1e-6 --atol 1e-9`) ; le paquet n'annonce de tolérance que dans `compare36.py` (le rapport la citera avec sa source ; si elle est plus large que le contrat, le critère du contrat reste celui du verdict).
