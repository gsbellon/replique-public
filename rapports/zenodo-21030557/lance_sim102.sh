#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp rapports/zenodo-21030557/lance_sim102.sh sd-92569:work/z21030557/
#   bash bin/lance_detache.sh work/z21030557 lance_sim102.sh run_sim102.log
# Variante, hors du verdict principal (voir CRITERE.md, « une expérience de simulation isolée ») : rejoue UNE expérience de
# Monte Carlo du paquet, `python 102_properties_rcf_goldi_svar.py` (depuis simulations/experiments/, comme le fait
# 000_run_all_simulations.py), dans le conteneur verrouillé (sans réseau, racine en lecture seule, copie propre run3).
# Le script du paquet écrit results/simulations/102_properties_rcf_goldi_svar_mispecified/ dans la copie.
cd ~/work/z21030557 || exit 1
echo "DEBUT $(date -u +%Y-%m-%dT%H:%M:%SZ)"
rm -rf run3 && mkdir run3
cp -a pkg/replication-package/. run3/
P="podman run --rm --network none --cap-drop all --security-opt no-new-privileges --read-only --tmpfs /tmp -v $HOME/work/z21030557/run3:/work:rw -e HOME=/tmp -e MPLCONFIGDIR=/tmp -e PYTHONDONTWRITEBYTECODE=1 localhost/replab-21030557"
t0=$(date +%s)
$P sh -c 'cd /work/simulations/experiments && timeout 36000 python 102_properties_rcf_goldi_svar.py' > logs/run3.sim102.log 2>&1
echo "run3 expérience 102 : code $?  $(( $(date +%s) - t0 )) s"
echo "FIN $(date -u +%Y-%m-%dT%H:%M:%SZ)"
