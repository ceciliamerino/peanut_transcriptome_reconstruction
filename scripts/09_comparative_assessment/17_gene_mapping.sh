#!/usr/bin/env bash
# Adapted from the executed December 2026 script. Set PROJECT and DB_ROOT
# to the actual project and database directories; activate the required tools.
# Analisis 4 y 5 - alineamiento de los transcriptomas finales contra Tifrunner v2
# y asignacion de cada transcripto al gen anotado que solapa.
set -eo pipefail
G="${1:?provide genotype: Asc, FA or Gra}"
S="${PROJECT:-/path/to/project}"
DB_ROOT="${DB_ROOT:-/path/to/databases}"
F=$S/filtrado_fungico_transcriptomas_nuevos
GFF=$DB_ROOT/genomes/arachis/arahy.Tifrunner.gnm2.ann1.4K0L.gene_models_main.gff3
OUT=$S/mapeo_genes; mkdir -p "$OUT"
NT="${THREADS:-32}"

# genes.bed una sola vez
if [ ! -s "$OUT/genes.bed" ]; then
  awk 'BEGIN{FS=OFS="\t"} !/^#/ && $3=="gene" {
    id=$9; sub(/.*ID=/,"",id); sub(/;.*/,"",id);
    print $1, $4-1, $5, id, ".", $7 }' "$GFF" | sort -k1,1 -k2,2n > "$OUT/genes.bed"
  echo "[genes] $(wc -l < $OUT/genes.bed)"
fi

for E in GG RC; do
  N=${E}_${G}
  if [ ! -s "$OUT/$N.bed" ]; then
    echo "[$(date -Is)] alineando $N"
    gmap -D "$DB_ROOT/gmapdb" -d Tifrunner_gnm2 -f samse -n 1 -t "$NT" \
      --nofails "$F/${N}_final.mrna" 2> "$OUT/$N.gmap.log" \
    | awk 'BEGIN{FS=OFS="\t"} !/^@/ && $3!="*" {
        n=split($6,a,/[0-9]+/); len=0; m=$6;
        while (match(m,/^[0-9]+[MIDNSHP=X]/)) {
          op=substr(m,RSTART+RLENGTH-1,1); v=substr(m,RSTART,RLENGTH-1)+0;
          if (op=="M"||op=="D"||op=="N"||op=="="||op=="X") len+=v;
          m=substr(m,RLENGTH+1) }
        print $3, $4-1, $4-1+len, $1 }' | sort -k1,1 -k2,2n > "$OUT/$N.bed"
  fi
  echo "[$N] alineados=$(wc -l < $OUT/$N.bed)"
done

for E in GG RC; do
  N=${E}_${G}
  bedtools intersect -a "$OUT/$N.bed" -b "$OUT/genes.bed" -wa -wb -f 0.5 \
    | awk 'BEGIN{FS=OFS="\t"} {print $4, $8, $1}' | sort -u > "$OUT/$N.transcripto_gen.tsv"
  echo "[$N] asignaciones=$(wc -l < $OUT/$N.transcripto_gen.tsv) genes=$(cut -f2 $OUT/$N.transcripto_gen.tsv | sort -u | wc -l)"
done
echo "MAPEO_GENES_OK ${G} $(date -Is)"
