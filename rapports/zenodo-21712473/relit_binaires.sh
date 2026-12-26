#!/bin/sh
# Ligne d'appel : voir relit_binaires.py. Lance le relecteur dans l'image du rapport, sans réseau, racine en lecture seule,
# copies livrée (pkg/3-replication-package) et régénérée (run1) montées en lecture seule.
cd ~/work/z21712473 || exit 1
podman run --rm --network none --cap-drop all --security-opt no-new-privileges --read-only --tmpfs /tmp -e HOME=/tmp \
  -v "$HOME/work/z21712473/pkg/3-replication-package:/livre:ro" -v "$HOME/work/z21712473/run1:/regen:ro" \
  -v "$HOME/work/z21712473/relit_binaires.py:/relit_binaires.py:ro" \
  localhost/replab-21712473 python /relit_binaires.py /livre /regen
echo "# diff des CSV dont le cmp diffère (fin de ligne, mise en forme) :"
for f in outputs/simulation/final_table_simulation.csv outputs/application/final_table_application.csv outputs/application/final_table_application_fullsample.csv data/simulation/simulation_fixed_populations.csv; do
  echo "--- $f"
  diff pkg/3-replication-package/$f run1/$f | head -8 | cut -c1-200
done
