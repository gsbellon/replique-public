#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp bin/compare_json.py rapports/zenodo-23368896/compare.sh sd-92569:work/z23368896/
#   bin/capture.sh rapports/zenodo-23368896/compare.log 'cd ~/work/z23368896 && sh compare.sh'
# Compare, par le comparateur commun (--rtol 1e-6 --atol 1e-9, critère de CRITERE.md écrit avant l'exécution), chaque
# sortie régénérée (run2/artigo-02/saida/, variante corrigée) à son homologue livré (pkg/artigo-02/saidas-esperadas/, intact),
# puis octet par octet (cmp, sha256sum). Seize fichiers livrés ; quatorze attendus régénérés (voir CRITERE.md).
P=pkg/artigo-02/saidas-esperadas
R=run2/artigo-02/saida
echo "=== Fichiers régénérés"
ls -l "$R"
echo "=== Manifeste (verificar_manifesto.py, journal de l'exécution)"
cat logs_corr/verificar_manifesto.py.log
echo "=== Comparaisons"
for n in resultados refinamentos primeiro_contrato_do_par registo_do_fecho margem_intensiva limite_desconto_nao_obtido \
  robustez_selecao estabilidade_no_tempo cobertura_e_subalinea prova_da_propria_entidade prova_intra_entidade \
  migracao_por_subalinea numeros_descritivos precos_por_subalinea comparacao_europeia robustez_logit_probit; do
  echo "--- $n.json"
  if [ ! -f "$R/$n.json" ]; then echo "ABSENT du régénéré"; continue; fi
  python3 -I compare_json.py --rtol 1e-6 --atol 1e-9 "$P/$n.json" "$R/$n.json" | tail -n 30
  cmp "$P/$n.json" "$R/$n.json"; echo "cmp : code $?"
  sha256sum "$P/$n.json" "$R/$n.json"
done
echo "=== Journaux d'exécution (fin)"
for f in logs_corr/*.log; do echo "--- $f"; tail -n 6 "$f"; done
