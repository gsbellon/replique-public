#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp rapports/zenodo-22832796/pdf_date.sh sd-92569:work/z22832796/
#   bash bin/capture.sh rapports/zenodo-22832796/pdf_date.log 'cd ~/work/z22832796 && sh pdf_date.sh'
# Après compare.sh : pour chaque PDF livré, nombre d'octets qui diffèrent de la version régénérée (cmp -l), puis comparaison
# octet par octet après remplacement de la seule valeur de /CreationDate (date par nature) dans les deux fichiers.
P=pkg/replication_package/output/figures/model
N=run/output/figures/model
export LC_ALL=C
n=0; ident=0; reste=0; maxoct=0
for f in $(ls "$P" | grep '\.pdf$'); do
  n=$((n+1))
  k=$(cmp -l "$P/$f" "$N/$f" | wc -l)
  [ "$k" -gt "$maxoct" ] && maxoct=$k
  sed 's/CreationDate (D:[0-9]*)/CreationDate (D:X)/' "$P/$f" > /tmp/a.pdf
  sed 's/CreationDate (D:[0-9]*)/CreationDate (D:X)/' "$N/$f" > /tmp/b.pdf
  if cmp -s /tmp/a.pdf /tmp/b.pdf; then ident=$((ident+1)); else reste=$((reste+1)); echo "différent après masque de la date : $f"; fi
done
echo "PDF : $n ; au plus $maxoct octets différents avant masque ; identiques après masque de CreationDate : $ident ; différents : $reste"
