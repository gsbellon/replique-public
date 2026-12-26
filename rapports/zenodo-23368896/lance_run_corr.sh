#!/bin/sh
# Ligne d'appel (depuis le pilote, à la racine du dépôt) :
#   scp rapports/zenodo-23368896/lance_run_corr.sh sd-92569:work/z23368896/
#   bash bin/lance_detache.sh work/z23368896 lance_run_corr.sh run_corr_total.log
# Variante « Hors paquet » : la commande documentée `python3 descarregar_xlsx.py` échoue telle que livrée (run1 : FileNotFoundError, le
# dossier dados_xlsx/ n'existe pas dans l'archive ; voir run_total.log et logs/). Correction minimale et nommée : créer, dans la copie
# propre du paquet, les dossiers `_dados-partilhados/dados_xlsx` et `_dados-partilhados/dados` (le second reçoit le parquet de
# construir_base.py, qui l'écrit sans le créer) ; rien d'autre ne change. Mêmes options de conteneur et mêmes étapes que lance_run.sh.
# Journal : run_corr_total.log jusqu'à FIN ; un journal par commande dans logs_corr/.
cd ~/work/z23368896 || exit 1
echo "DEBUT $(date -u +%Y-%m-%dT%H:%M:%SZ)"
rm -rf run2 logs_corr && mkdir logs_corr
cp -a pkg run2
mkdir run2/_dados-partilhados/dados_xlsx run2/_dados-partilhados/dados
OPTS="--rm --cap-drop all --security-opt no-new-privileges --read-only --tmpfs /tmp --memory 40g -v $HOME/work/z23368896/run2:/work:rw -e HOME=/tmp"

etape() {  # etape <réseau: net|none> <répertoire relatif à /work> <script>
  net="$1"; d="$2"; s="$3"
  n=$(echo "$s" | tr ' /' '__')
  t0=$(date +%s)
  if [ "$net" = net ]; then NETOPT=""; else NETOPT="--network none"; fi
  podman run $OPTS $NETOPT -w "/work/$d" localhost/replab-23368896 timeout 21600 python3 $s > "logs_corr/$n.log" 2>&1
  rc=$?
  echo "(cd $d && python3 $s) : code $rc durée $(( $(date +%s) - t0 )) s"
  echo "# code $rc" >> "logs_corr/$n.log"
  return $rc
}

for s in descarregar_xlsx.py construir_base.py verificar_manifesto.py; do
  if [ "$s" = descarregar_xlsx.py ]; then net=net; else net=none; fi
  etape $net _dados-partilhados/scripts $s
  rc=$?
  if [ "$rc" -ne 0 ] && [ "$s" != verificar_manifesto.py ]; then echo "ARRET après $s (code $rc)"; echo "FIN-ECHEC $(date -u +%Y-%m-%dT%H:%M:%SZ)"; exit 1; fi
done

for s in exclusividade24.py refinamentos.py primeiro_contrato_do_par.py registo_do_fecho.py margem_intensiva.py limite_desconto_nao_obtido.py robustez_selecao.py estabilidade_no_tempo.py cobertura_e_subalinea.py prova_da_propria_entidade.py prova_intra_entidade.py migracao_por_subalinea.py numeros_descritivos.py precos_por_subalinea.py comparacao_europeia.py; do
  etape none artigo-02/scripts $s
done
echo "FIN $(date -u +%Y-%m-%dT%H:%M:%SZ)"
