#!/usr/bin/env bash
# Adapted from the executed December 2026 script. Set PROJECT and DB_ROOT
# to the actual project and database directories; activate the required tools.
# Comparative summaries for the December 2026 manuscript revision.
# Formaliza como script calculos que se habian corrido como comandos sueltos
# (contenido genico, subgenomas, union de referencias, resumen Kraken2) y agrega
# tres controles nuevos: transcriptos unicos con prediccion de GeneMarkS-T,
# desglose de los 148 transcriptos no tabulados de PlusPFP y cruce de los 501
# no vegetales con la anotacion de Tifrunner y con DIAMOND.
# Uso: bash 25_comparative_summaries.sh   (salidas en $S/revision_cecilia/)
set -eo pipefail
S="${PROJECT:-/path/to/project}"
DB_ROOT="${DB_ROOT:-/path/to/databases}"
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
O=$S/revision_cecilia; mkdir -p "$O"


# ---------------------------------------------------------------- 1. GeneMarkS-T
# predicted_genes.tsv (script 19) cuenta FILAS de genes del .lst = regiones
# codificantes predichas en total, igual que rnaQUAST. Aqui se agrega el numero
# de transcriptos distintos con >=1 prediccion y el maximo por transcripto.
echo -e "conjunto\ttranscriptos\tregiones_predichas\ttranscriptos_con_prediccion\tmax_por_transcripto" > "$O/genemarkst_regiones_vs_transcriptos.tsv"
for L in $S/genemarkst/*.lst; do
  K=$(basename "$L" .lst)
  N=$(awk -F'\t' -v k="$K" '$1==k{print $2}' $S/genemarkst/predicted_genes.tsv)
  awk -v k="$K" -v n="$N" '
    /^FASTA definition line:/ {id=$4; r=0; next}
    NF==0 {r=0; next}
    $1=="#" && $2=="Length" {r=1; next}
    r==1 {g++; c[id]++}
    END {m=0; for (i in c) {t++; if (c[i]>m) m=c[i]}
         printf "%s\t%s\t%d\t%d\t%d\n", k, n, g, t, m}' "$L"
done | sort >> "$O/genemarkst_regiones_vs_transcriptos.tsv"

# ---------------------------------------------- 2 y 3. Contenido genico y subgenomas
# Anotacion: arahy.Tifrunner.gnm2.ann1.4K0L.gene_models_main.gff3 (PeanutBase).
# Subgenoma A = chr01-chr10; B = chr11-chr20; el resto son scaffolds.
M=$S/mapeo_genes
echo -e "genotipo\tgenes_GG\tgenes_RC\tcompartidos\tsolo_GG\tsolo_RC" > "$O/contenido_genico.tsv"
for G in Asc FA Gra; do
  cut -f2 $M/GG_$G.transcripto_gen.tsv | sort -u > "$O/genes_GG_$G.txt"
  cut -f2 $M/RC_$G.transcripto_gen.tsv | sort -u > "$O/genes_RC_$G.txt"
  printf '%s\t%s\t%s\t%s\t%s\t%s\n' $G $(wc -l < "$O/genes_GG_$G.txt") $(wc -l < "$O/genes_RC_$G.txt") \
    $(comm -12 "$O/genes_GG_$G.txt" "$O/genes_RC_$G.txt" | wc -l) \
    $(comm -23 "$O/genes_GG_$G.txt" "$O/genes_RC_$G.txt" | wc -l) \
    $(comm -13 "$O/genes_GG_$G.txt" "$O/genes_RC_$G.txt" | wc -l) >> "$O/contenido_genico.tsv"
done
echo -e "conjunto\tsubgenoma_A\tsubgenoma_B\tscaffolds" > "$O/subgenomas_A_B.tsv"
for E in GG RC; do for G in Asc FA Gra; do
  cut -f2,3 $M/${E}_$G.transcripto_gen.tsv | sort -u | awk -F'\t' -v n=${E}_$G '
    {c=$2; if (c ~ /chr(0[1-9]|10)$/) a++; else if (c ~ /chr(1[1-9]|20)$/) b++; else s++}
    END {printf "%s\t%d\t%d\t%d\n", n, a, b, s}' >> "$O/subgenomas_A_B.tsv"
done; done

# ------------------------------------------------- 6. Union de referencias (BBMap)
echo -e "genotipo\tentrada_pares\tBaileyII\tFuhuasheng\tShitouqi\tTifrunner\tunion\tmejor_referencia\tunion_menos_mejor" > "$O/bbmap_recuperacion_por_referencia.tsv"
for G in Asc FA Gra; do
  D=$S/bbmap_recovery_new/$G
  E=$(zcat $D/entrada_1.fq.gz | awk 'END{print NR/4}')
  declare -A C=()
  for R in BaileyII Fuhuasheng Shitouqi Tifrunner; do
    C[$R]=$(zcat $D/mapeadas_${R}_1.fq.gz | awk 'END{print NR/4}')
  done
  U=$(wc -l < $D/nombres_unicos.txt)
  B=$(for R in "${!C[@]}"; do echo -e "${C[$R]}\t$R"; done | sort -k1,1nr | head -1)
  printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' $G $E ${C[BaileyII]} ${C[Fuhuasheng]} ${C[Shitouqi]} ${C[Tifrunner]} \
    $U "$(cut -f2 <<< "$B")" $((U - $(cut -f1 <<< "$B"))) >> "$O/bbmap_recuperacion_por_referencia.tsv"
done

# --------------------------------------------------------------------- 4. Kraken2
# Clasifica cada transcripto por el linaje completo de su taxon (tomado del arbol
# del report), de modo que todas las categorias sumen el total.
K=$S/kraken2/pluspfp16_20261022
: > "$O/kraken_pfp16_no_vegetales_por_transcripto.tsv"
for N in GG_Asc GG_FA GG_Gra RC_Asc RC_FA RC_Gra; do
  python3 "$SCRIPT_DIR/kraken_linajes.py" $K/$N.report.txt $K/$N.out.txt.gz $N "$O/tmp_$N.tsv"
  cat "$O/tmp_$N.tsv" >> "$O/kraken_pfp16_no_vegetales_por_transcripto.tsv"; rm -f "$O/tmp_$N.tsv"
done > "$O/kraken_pfp16_categorias.txt"
cat "$O/kraken_pfp16_categorias.txt"

# Validacion de los no vegetales: gen anotado de mani solapado (GMAP) y mejor hit
# en nr (DIAMOND, sobre el peptido mas largo de TransDecoder).
echo -e "conjunto\ttranscripto\tcategoria_kraken\ttaxon_kraken\tlongitud\tgen_tifrunner\tcromosoma\thit_nr\tpident\tevalue" > "$O/validacion_no_vegetales.tsv"
while IFS=$'\t' read -r N T C X L; do
  GN=$(awk -F'\t' -v t="$T" '$1==t{print $2"\t"$3; exit}' $M/$N.transcripto_gen.tsv)
  DH=$(awk -F'\t' -v t="$T" 'index($1, t".")==1 {print $2"\t"$3"\t"$11; exit}' $S/diamond/$N.blastp.tsv 2>/dev/null)
  printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\n' "$N" "$T" "$C" "$X" "$L" "${GN:-NA	NA}" "${DH:-NA	NA	NA}"
done < "$O/kraken_pfp16_no_vegetales_por_transcripto.tsv" >> "$O/validacion_no_vegetales.tsv"
echo "--- no vegetales con gen anotado de mani:"
awk -F'\t' 'NR>1{n[$3]++; if($6!="NA") g[$3]++} END{for(c in n) printf "%s\t%d\tcon_gen=%d\n", c, n[c], g[c]}' "$O/validacion_no_vegetales.tsv"
echo "RESUMENES_OK $(date -Is)"
