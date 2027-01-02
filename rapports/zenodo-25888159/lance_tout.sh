#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt), après telechargement.log :
#   scp rapports/zenodo-25888159/lance_tout.sh rapports/zenodo-25888159/Containerfile rapports/zenodo-25888159/requirements.txt sd-92569:work/z25888159/
#   bash bin/lance_detache.sh work/z25888159 lance_tout.sh run_total.log
# Construit l'image, relève les versions, l'archive, puis exécute dans le conteneur verrouillé (sans réseau, sans capacité,
# racine en lecture seule, copie du paquet seule montée en écriture) la route « résultats seuls » du README.
# Le paquet exige que sorties et environnements restent hors du répertoire extrait : sorties dans /out, copie du paquet dans /work.
cd ~/work/z25888159 || exit 1
echo "DEBUT $(date -u +%Y-%m-%dT%H:%M:%SZ)"
rm -rf build && mkdir build
cp Containerfile requirements.txt build/
podman build -t replab-25888159 -f build/Containerfile build
echo "code build : $?"
podman run --rm --network none --cap-drop all --security-opt no-new-privileges --read-only --tmpfs /tmp -e HOME=/tmp localhost/replab-25888159 cat /opt/versions.txt
mkdir -p ~/images
rm -f ~/images/zenodo-25888159.tar
podman save -o ~/images/zenodo-25888159.tar localhost/replab-25888159
sha256sum ~/images/zenodo-25888159.tar
podman image inspect --format '{{.Id}}' localhost/replab-25888159
rm -rf run out logs && mkdir logs out
cp -a pkg run
P="podman run --rm --network none --cap-drop all --security-opt no-new-privileges --read-only --tmpfs /tmp -v $HOME/work/z25888159/run:/work:ro -v $HOME/work/z25888159/out:/out:rw -w /work -e HOME=/tmp -e PYTHONDONTWRITEBYTECODE=1 localhost/replab-25888159"
n=0
for c in "code/verify_package.py" "code/verify_results.py --json /out/verify_results.json" "code/regenerate_figures.py --out /out/figures"; do
  n=$((n+1))
  t0=$(date +%s)
  $P timeout 1800 python -B $c > logs/$n.log 2>&1
  echo "$n python -B $c : code $? ; durée $(( $(date +%s) - t0 )) s"
done
echo "FIN $(date -u +%Y-%m-%dT%H:%M:%SZ)"
