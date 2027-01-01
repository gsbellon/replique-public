#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp rapports/zenodo-23377524/lance_run.sh sd-92569:work/z23377524/
#   bash bin/lance_detache.sh work/z23377524 lance_run.sh run_total.log
# pkg/ reste intact (c'est le livré, avec results/ de référence). Deux copies :
#   smoke/ : `Rscript run_all.R --smoke-test` (commande du README, quelques secondes) ;
#   run/   : copie sans results/ (aucune sortie livrée n'est relue), où tournent les étapes du README, dans cet ordre :
#            1 (figures 1-3), puis 4 à 8 (simulations de l'annexe C.2 et analyse ; indépendantes du nombre de processus),
#            puis 2 à 3 avec VIRAL_N_CORES=13 (le README : mêmes tirages que les auteurs), puis 9 à 14.
# C'est `Rscript run_all.R` découpé par --from/--to/--only (options du README) ; aucune modification du code.
# Conteneur : sans réseau, sans capacité, racine en lecture seule, seul le dossier de la copie monté en écriture.
cd ~/work/z23377524 || exit 1
echo "DEBUT $(date -u +%Y-%m-%dT%H:%M:%SZ)"
rm -rf smoke run && mkdir smoke run
cp -a pkg/. smoke/
cp -a pkg/. run/
rm -rf run/results
P="podman run --rm --network none --cap-drop all --security-opt no-new-privileges --read-only --tmpfs /tmp"
t0=$(date +%s)
echo "=== smoke début : $(date -u +%Y-%m-%dT%H:%M:%SZ)"
$P -v "$PWD/smoke:/work:rw" -w /work -e HOME=/tmp -e VIRAL_N_CORES=7 localhost/replab-viral timeout 3000 Rscript run_all.R --smoke-test > smoke.stdout 2> smoke.stderr
echo "=== smoke code : $? ; durée (s) : $(( $(date +%s) - t0 ))"
tail -n 5 smoke.stderr
t0=$(date +%s)
echo "=== étape 1 début : $(date -u +%Y-%m-%dT%H:%M:%SZ)"
$P -v "$PWD/run:/work:rw" -w /work -e HOME=/tmp -e VIRAL_N_CORES=7 localhost/replab-viral timeout 3000 Rscript run_all.R --only 1 > run_s1.stdout 2> run_s1.stderr
echo "=== étape 1 code : $? ; durée (s) : $(( $(date +%s) - t0 ))"
tail -n 5 run_s1.stderr
t0=$(date +%s)
echo "=== étapes 4-8 début : $(date -u +%Y-%m-%dT%H:%M:%SZ)"
$P -v "$PWD/run:/work:rw" -w /work -e HOME=/tmp -e VIRAL_N_CORES=7 localhost/replab-viral timeout 150000 Rscript run_all.R --from 4 --to 8 > run_s4_8.stdout 2> run_s4_8.stderr
echo "=== étapes 4-8 code : $? ; durée (s) : $(( $(date +%s) - t0 ))"
tail -n 5 run_s4_8.stderr
echo "FIN-PARTIEL 4-8 $(date -u +%Y-%m-%dT%H:%M:%SZ)"
t0=$(date +%s)
echo "=== étapes 2-3 début : $(date -u +%Y-%m-%dT%H:%M:%SZ)"
$P -v "$PWD/run:/work:rw" -w /work -e HOME=/tmp -e VIRAL_N_CORES=13 localhost/replab-viral timeout 400000 Rscript run_all.R --from 2 --to 3 > run_s2_3.stdout 2> run_s2_3.stderr
echo "=== étapes 2-3 code : $? ; durée (s) : $(( $(date +%s) - t0 ))"
tail -n 5 run_s2_3.stderr
t0=$(date +%s)
echo "=== étapes 9-14 début : $(date -u +%Y-%m-%dT%H:%M:%SZ)"
$P -v "$PWD/run:/work:rw" -w /work -e HOME=/tmp -e VIRAL_N_CORES=7 localhost/replab-viral timeout 10000 Rscript run_all.R --from 9 --to 14 > run_s9_14.stdout 2> run_s9_14.stderr
echo "=== étapes 9-14 code : $? ; durée (s) : $(( $(date +%s) - t0 ))"
tail -n 5 run_s9_14.stderr
echo "FIN $(date -u +%Y-%m-%dT%H:%M:%SZ)"
