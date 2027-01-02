#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt), après telechargement.log :
#   scp rapports/zenodo-25878715/lance_tout.sh rapports/zenodo-25878715/Containerfile rapports/zenodo-25878715/requirements.txt sd-92569:work/z25878715/
#   bash bin/lance_detache.sh work/z25878715 lance_tout.sh run_total.log
# Construit l'image, relève les versions, l'archive, puis exécute dans le conteneur verrouillé (sans réseau, sans capacité,
# racine en lecture seule, copie du paquet seule montée en écriture) les commandes documentées qui n'exigent pas les volumes PDF.
cd ~/work/z25878715 || exit 1
echo "DEBUT $(date -u +%Y-%m-%dT%H:%M:%SZ)"
rm -rf build && mkdir build
cp Containerfile requirements.txt build/
podman build -t replab-25878715 -f build/Containerfile build
echo "code build : $?"
podman run --rm --network none --cap-drop all --security-opt no-new-privileges --read-only --tmpfs /tmp -e HOME=/tmp localhost/replab-25878715 cat /opt/versions.txt
mkdir -p ~/images
rm -f ~/images/zenodo-25878715.tar
podman save -o ~/images/zenodo-25878715.tar localhost/replab-25878715
sha256sum ~/images/zenodo-25878715.tar
podman image inspect --format '{{.Id}}' localhost/replab-25878715
rm -rf run logs && mkdir logs
cp -a pkg run
mkdir run/results run/figures
P="podman run --rm --network none --cap-drop all --security-opt no-new-privileges --read-only --tmpfs /tmp -v $HOME/work/z25878715/run:/work:rw -w /work -e HOME=/tmp -e PYTHONDONTWRITEBYTECODE=1 localhost/replab-25878715"
(cd run && sha256sum -c checksums.sha256 > ../logs/00_sha256_avant.log 2>&1)
echo "sha256sum -c avant : code $?"
n=0
for c in "check.py --output results" "astra/rescore.py" "astra/rescore.py --intervals --out results/astra.json" "register_intervals.py" "partition_scores.py" "blind_scores.py" "linebreak_check.py" "topic_quality.py" "plot_figures.py --output figures"; do
  n=$((n+1))
  t0=$(date +%s)
  $P timeout 3600 python $c > logs/$n.log 2>&1
  echo "$n python $c : code $? ; durée $(( $(date +%s) - t0 )) s"
done
(cd run && sha256sum -c checksums.sha256 > ../logs/99_sha256_apres.log 2>&1)
echo "sha256sum -c après : code $?"
echo "FIN $(date -u +%Y-%m-%dT%H:%M:%SZ)"
