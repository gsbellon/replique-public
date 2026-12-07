#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp rapports/zenodo-24337499/lance_variantes.sh rapports/zenodo-24337499/Containerfile.variante sd-92569:work/z24337499/
#   bash bin/lance_detache.sh work/z24337499 lance_variantes.sh variantes.log
# Relève ensuite : bin/capture.sh rapports/zenodo-24337499/variantes.log 'cat ~/work/z24337499/variantes.log'
# Pour deux couples (numpy, scipy) autres que celui du premier passage (2.1.1, 1.14.1), relance sans réseau les seuls
# scripts dont la sortie diffère : revision_analysis.py B/D/E et revision_tables.py, puis compare à pkg/ par cmp.
cd ~/work/z24337499 || exit 1
rm -rf buildv && mkdir buildv && cp Containerfile.variante buildv/
O="--rm --network none --cap-drop all --security-opt no-new-privileges --read-only --tmpfs /tmp"
for v in "1.26.4 1.12.0" "2.2.6 1.15.2"; do
  set -- $v
  N=$1; S=$2; T=replab-minply-s$S
  echo "################ numpy $N scipy $S"
  podman build -q -t $T --build-arg NUMPY=$N --build-arg SCIPY=$S -f buildv/Containerfile.variante buildv
  podman run $O $T python -c "import sys, numpy, scipy; print(sys.version.split()[0], 'numpy', numpy.__version__, 'scipy', scipy.__version__)"
  R=runv_$S
  rm -rf $R && mkdir $R && cp -a pkg/. $R/
  D="-v $PWD/$R:/work:rw -e HOME=/tmp -e PYTHONDONTWRITEBYTECODE=1 -e MPLBACKEND=Agg -e PYTHONPATH=/work -w /work/solids"
  podman run $O $D $T timeout 1800 python3 revision_tables.py > $R.tables.out 2>&1
  echo "revision_tables code : $?"
  for f in OUTPUT_D_REV_2026-11-18.txt OUTPUT_E_REV_2026-11-18.txt tab_d.tex tab_e.tex; do
    if cmp pkg/solids/$f $R/solids/$f; then echo "== $f : identique (cmp)"; else echo "== $f : DIFFERE (cmp)"; fi
  done
  for k in B D E; do
    podman run $O $D $T timeout 1800 python3 revision_analysis.py $k revision_2026-11/repeated_runs/runs_$k.jsonl > $R.analysis_$k.out 2>&1
    echo "revision_analysis $k code : $?"
    if cmp pkg/solids/revision_2026-11/repeated_runs/OUTPUT_$k.txt $R.analysis_$k.out; then echo "== OUTPUT_$k.txt : identique (cmp)"; else echo "== OUTPUT_$k.txt : DIFFERE (cmp)"; diff pkg/solids/revision_2026-11/repeated_runs/OUTPUT_$k.txt $R.analysis_$k.out | head -6; fi
  done
done
echo "=== fin $(date -u +%H:%M:%SZ)"
