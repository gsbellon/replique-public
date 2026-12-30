#!/bin/sh
# Exécuté DANS le conteneur par lance_run.sh (monté en /scripts, lecture seule) ; répertoire courant : /work (copie du paquet).
# Enchaîne, sans les modifier, les commandes du README (section « Reproduce »), après un repère pour relever les fichiers écrits.
export PYTHONDONTWRITEBYTECODE=1 MPLCONFIGDIR=/tmp
touch /tmp/repere
sleep 2
python3 --version
# Le paquet livre aussi les fichiers qu'il va réécrire : sha256sum -c AVANT (état livré), puis APRES (état régénéré).
echo "=== sha256sum -c AVANT"
sha256sum -c SHA256SUMS.txt | tail -n 5
for etape in "python -m src.benchmark_builder" "python -m pytest" "python scripts/run_all_experiments.py" "python scripts/extra_diagnostics.py" "python scripts/make_paper_outputs.py"; do
  echo "=== ETAPE $etape  début $(date -u +%Y-%m-%dT%H:%M:%SZ)"
  s=$(date +%s)
  timeout 3000 sh -c "$etape" > /tmp/etape.log 2>&1
  rc=$?
  tail -n 40 /tmp/etape.log
  echo "=== code $rc durée $(( $(date +%s) - s )) s"
done
echo "=== sha256sum -c APRES"
sha256sum -c SHA256SUMS.txt | grep -v ': OK$'
echo "sha256sum -c APRES code $?"
echo "FIN_IN $(date -u +%Y-%m-%dT%H:%M:%SZ)"
find . -type f -newer /tmp/repere -not -path '*/__pycache__/*' -not -path './.pytest_cache/*' | sort > /work/.ecrits.txt
wc -l /work/.ecrits.txt
