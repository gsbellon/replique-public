#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp rapports/zenodo-24469011/lance_run.sh sd-92569:work/z24469011/
#   bin/capture.sh rapports/zenodo-24469011/run.log 'cd ~/work/z24469011 && sh lance_run.sh'
# Copie propre du paquet (pkg/src/data_and_code_v8 intact pour la comparaison) sans les dossiers de sorties, puis les
# quatre commandes du README dans l'ordre, dans l'image replab-frl : sans réseau, sans capacité, racine en lecture seule.
rm -rf run && mkdir run
cp -a pkg/src/data_and_code_v8 run/
rm -rf run/data_and_code_v8/main_results run/data_and_code_v8/timing_reanalysis run/data_and_code_v8/revision_analyses
pod() {
  podman run --rm --network none --cap-drop all --security-opt no-new-privileges --read-only --tmpfs /tmp \
    -v "$PWD/run/data_and_code_v8:/work:rw" -w /work -e HOME=/tmp -e MPLCONFIGDIR=/tmp -e PYTHONDONTWRITEBYTECODE=1 \
    localhost/replab-frl timeout 3600 "$@"
}
etape() {
  N="$1"; shift
  t0=$(date +%s)
  echo "début $N : $(date -u +%Y-%m-%dT%H:%M:%SZ)"
  pod "$@" > "run/$N.stdout" 2> "run/$N.stderr"
  echo "code $N : $? ; durée (s) : $(( $(date +%s) - t0 ))"
}
etape s02 python 02_FRL_recompute_extended.py
etape s03 python 03_reanalyza_extended.py
etape s03b python 03b_girf_E1_extended.py
etape s05 python 05_nove_analyzy.py
tail -n 5 run/s02.stderr run/s03.stderr run/s03b.stderr run/s05.stderr
find run/data_and_code_v8 -type f | wc -l
