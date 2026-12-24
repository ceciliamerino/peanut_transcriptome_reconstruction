#!/usr/bin/env bash
# Adapted from the executed December 2026 script. Set PROJECT and DB_ROOT
# to the actual project and database directories; activate the required tools.
# Analisis 3 - back-mapping: porcentaje de lecturas vegetales que alinean contra
# cada transcriptoma final. Dentro de un genotipo, ambas estrategias reciben
# exactamente el mismo subconjunto de 40 M de pares (80 M de lecturas), semilla fija 42.
set -eo pipefail
G="${1:?provide genotype: Asc, FA or Gra}"
S="${PROJECT:-/path/to/project}"
DB_ROOT="${DB_ROOT:-/path/to/databases}"
F=$S/filtrado_fungico_transcriptomas_nuevos
OUT=$S/backmapping; mkdir -p "$OUT"
NT="${THREADS:-32}"

if [ ! -s "$OUT/${G}_sub_1.fq.gz" ]; then
  reformat.sh -Xmx100g in1="$S/rc_input/${G}_1.fq.gz" in2="$S/rc_input/${G}_2.fq.gz" \
    out1="$OUT/${G}_sub_1.fq.gz" out2="$OUT/${G}_sub_2.fq.gz" \
    samplereadstarget=40000000 sampleseed=42 2>&1 | tail -3
fi
for E in GG RC; do
  N=${E}_${G}
  if [ ! -s "$OUT/$N.stats.txt" ]; then
    echo "[$(date -Is)] back-mapping $N"
    bbmap.sh -Xmx170g threads="$NT" nodisk \
      ref="$F/${N}_final.mrna" \
      in1="$OUT/${G}_sub_1.fq.gz" in2="$OUT/${G}_sub_2.fq.gz" \
      statsfile="$OUT/$N.stats.txt" 2> "$OUT/$N.bbmap.log"
  fi
  grep -E 'Reads Used|mated pairs|bad pairs' "$OUT/$N.stats.txt" | sed "s/^/[$N] /" || true
done
echo "BACKMAP_OK ${G} $(date -Is)"
