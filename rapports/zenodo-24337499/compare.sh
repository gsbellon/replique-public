#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt), après la fin de lance_run.sh :
#   scp bin/compare_json.py rapports/zenodo-24337499/compare.sh sd-92569:work/z24337499/
#   bin/capture.sh rapports/zenodo-24337499/compare.log 'cd ~/work/z24337499 && sh compare.sh'
# Livré = pkg/ ; régénéré = run/ (lance_run.sh). Fichiers texte, TeX, PNG : cmp (octet par octet) ;
# JSON : bin/compare_json.py (égalité exacte, rien d'ignoré). Rien n'est exclu : la liste finale est diff -rq complet.
cd ~/work/z24337499 || exit 1
S=pkg/solids
R=run/solids
echo "=== tables et sorties écrites par les scripts : cmp livré / régénéré"
for f in tab_cf.tex OUTPUT_CF_2026-09-28.txt tab_b_S4.tex tab_b_S8.tex tab_b_m2.tex OUTPUT_B_2026-10-01.txt tab_hb4.tex tab_lp.tex tab_thick.tex tab_lp_cf.tex tab_lp_full.tex tab_lp_lpv.tex tab_mesh_delivered.tex tab_mesh_thick.tex tab_fe.tex OUTPUT_FE_2026-09-28.txt tab_c.tex OUTPUT_C_2026-10-01.txt tab_d.tex tab_e.tex OUTPUT_D_REV_2026-11-18.txt OUTPUT_E_REV_2026-11-18.txt tab_delamination_mesh.tex tab_feasibility_b.tex fig_convergence_b.png fig_convergence_b.pdf fig_dfa.tex; do
  if cmp $S/$f $R/$f; then echo "== $f : identique (cmp)"; else echo "== $f : DIFFERE (cmp)"; fi
done
echo "=== sha256 des tables livrées et régénérées"
sha256sum $S/tab_*.tex $R/tab_*.tex
echo "=== sorties de revision_analysis.py contre OUTPUT_*.txt livrés"
for k in B D E; do
  if cmp $S/revision_2026-11/repeated_runs/OUTPUT_$k.txt run_revision_analysis_$k.out; then echo "== OUTPUT_$k.txt : identique (cmp)"; else echo "== OUTPUT_$k.txt : DIFFERE (cmp)"; fi
done
echo "=== exp4 --restat : data/exp4_optimiser_comparison.json (compare_json.py exact)"
python3 -I compare_json.py pkg/data/exp4_optimiser_comparison.json run/data/exp4_optimiser_comparison.json | tail -15
if cmp pkg/data/exp4_optimiser_comparison.json run/data/exp4_optimiser_comparison.json; then echo "== exp4 json : identique (cmp)"; else echo "== exp4 json : DIFFERE (cmp)"; fi
echo "=== diff complet de revision_analysis.py (livré < ; régénéré >)"
for k in B D E; do echo "-- $k"; diff $S/revision_2026-11/repeated_runs/OUTPUT_$k.txt run_revision_analysis_$k.out; done
echo "=== diff complet des deux OUTPUT_*_REV qui diffèrent"
diff $S/OUTPUT_D_REV_2026-11-18.txt $R/OUTPUT_D_REV_2026-11-18.txt
diff $S/OUTPUT_E_REV_2026-11-18.txt $R/OUTPUT_E_REV_2026-11-18.txt
echo "=== figure : octets différents (cmp -l | wc -l) et tailles"
cmp -l $S/fig_convergence_b.png $R/fig_convergence_b.png | wc -l
ls -l $S/fig_convergence_b.png $R/fig_convergence_b.png
echo "=== sorties de revision_checks.py"
for k in B D E; do echo "-- $k"; cat run_revision_checks_$k.out; done
echo "=== diff -rq pkg run (tous les fichiers différents ou ajoutés)"
diff -rq pkg run
echo "=== fin"
