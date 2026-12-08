#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp rapports/zenodo-21358842/prefetch.sh sd-92569:work/z21358842/
#   bin/capture.sh rapports/zenodo-21358842/prefetch.log 'cd ~/work/z21358842 && sh prefetch.sh'
# Étape réseau, séparée de l'exécution du paquet : seul le code de scikit-learn (pas celui du paquet) télécharge la base
# California housing dans sk_data/ (README : « sklearn.datasets.fetch_california_housing() »). L'exécution du notebook se
# fait ensuite sans réseau, avec SCIKIT_LEARN_DATA=/sk_data.
rm -rf sk_data && mkdir sk_data
podman run --rm --cap-drop all --security-opt no-new-privileges --read-only --tmpfs /tmp \
  -v "$PWD/sk_data:/sk_data:rw" -e SCIKIT_LEARN_DATA=/sk_data -e HOME=/tmp \
  localhost/replab-biasvar python -c "from sklearn.datasets import fetch_california_housing as f; d = f(); print(d.data.shape, d.target.shape)"
echo "code : $?"
find sk_data -type f
sha256sum sk_data/*/*
