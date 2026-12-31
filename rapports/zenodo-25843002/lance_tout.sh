#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp rapports/zenodo-25843002/lance_tout.sh rapports/zenodo-25843002/Containerfile sd-92569:work/z25843002/
#   bash bin/lance_detache.sh work/z25843002 lance_tout.sh run_total.log
# Construit l'image, relève les versions, l'archive, puis exécute dans le conteneur verrouillé (sans réseau, sans capacité,
# racine en lecture seule, copie du paquet seule montée en écriture) verify_quick.sh puis reproduce_all.sh, deux fois (run1, run2).
cd ~/work/z25843002 || exit 1
echo "DEBUT $(date -u +%Y-%m-%dT%H:%M:%SZ)"
rm -rf build && mkdir build
cp Containerfile build/
podman build -t replab-25843002 -f build/Containerfile build
echo "code build : $?"
podman run --rm --network none --cap-drop all --security-opt no-new-privileges --read-only --tmpfs /tmp -e HOME=/tmp localhost/replab-25843002 cat /opt/versions.txt
mkdir -p ~/images
rm -f ~/images/zenodo-25843002.tar
podman save -o ~/images/zenodo-25843002.tar localhost/replab-25843002
sha256sum ~/images/zenodo-25843002.tar
podman image inspect --format '{{.Id}}' localhost/replab-25843002
rm -rf run1 run2 logs && mkdir run1 run2 logs
for r in run1 run2; do
  cp -a pkg/Myerson_Completion_Replication_v2.0.0/. $r/
  P="podman run --rm --network none --cap-drop all --security-opt no-new-privileges --read-only --tmpfs /tmp -v $HOME/work/z25843002/$r:/work:rw -w /work -e HOME=/tmp localhost/replab-25843002"
  t0=$(date +%s)
  $P sha256sum -c SHA256SUMS > logs/$r.0_sha256.log 2>&1
  echo "$r sha256sum -c SHA256SUMS : code $?"
  $P timeout 3600 bash verify_quick.sh > logs/$r.1_quick.log 2>&1
  echo "$r verify_quick.sh : code $?"
  $P timeout 14400 bash reproduce_all.sh > logs/$r.2_full.log 2>&1
  echo "$r reproduce_all.sh : code $?"
  echo "$r durée $(( $(date +%s) - t0 )) s"
done
echo "FIN $(date -u +%Y-%m-%dT%H:%M:%SZ)"
