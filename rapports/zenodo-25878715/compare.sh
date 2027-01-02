#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt), après `FIN` dans run_total.log :
#   scp bin/compare_json.py rapports/zenodo-25878715/compare.sh sd-92569:work/z25878715/
#   bin/capture.sh rapports/zenodo-25878715/compare.log 'cd ~/work/z25878715 && sh compare.sh'
# Critère : CRITERE.md (points 1 à 4), valeurs écrites avant exécution.
cd ~/work/z25878715 || exit 1
echo "## point 1 : codes de sortie et sha256sum"
grep -F " code " run_total.log
cat logs/00_sha256_avant.log logs/99_sha256_apres.log
echo "## point 2 : astra.json régénéré contre livré"
python3 -I compare_json.py --rtol 1e-6 --atol 1e-9 pkg/astra/results.json run/results/astra.json
echo "code compare_json : $?"
echo "## point 3 : valeurs annoncées (grep -F dans les journaux)"
for v in "[-6.7, 10.6]" "[0.0, 20.6]" "[-1.0, 16.8]" "[-6.9, 2.7]"; do echo "4.log $v :"; grep -c -F -- "$v" logs/4.log; done
for v in "0.8319" "742" "0.440" "0.301" "0.487" "0.389"; do echo "7.log $v :"; grep -c -F -- "$v" logs/7.log; done
for v in "188/200" "0.940" "113/140" "0.807"; do echo "8.log $v :"; grep -c -F -- "$v" logs/8.log; done
for v in "154/201" "104/201"; do echo "6.log $v :"; grep -c -F -- "$v" logs/6.log; done
for v in "'difference_pp': 5.3097345132743365" "'interval_pp': [1.0204081632653061, 10.416666666666668]"; do echo "3.log $v :"; grep -c -F -- "$v" logs/3.log; done
python3 -I -c "print(round(5.3097345132743365, 1), round(1.0204081632653061, 1), round(10.416666666666668, 1))"
echo "## point 4 : fichiers livrés modifiés ou créés (diff -rq pkg run)"
diff -rq pkg run
echo "code diff : $?"
