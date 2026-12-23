#!/usr/bin/env bash

# Calculate assembly statistics for 15 sequence sets:
# nine individual assemblies and six final transcriptomes.
# BBTools v39.01

set -eo pipefail

PROJECT="/path/to/project"

OUT="$PROJECT/assembly_stats"
FINAL="$PROJECT/filtrado_fungico_transcriptomas_nuevos"

mkdir -p "$OUT"

TAB="$OUT/assembly_stats_15.tsv"

: > "$TAB"

calculate_stats() {

  K="$1"
  F="$2"

  [ -s "$F" ] || {
    echo "[ERROR] Missing FASTA file: $F"
    exit 1
  }

  stats.sh in="$F" > "$OUT/$K.stats.txt"

  stats.sh in="$F" format=3 \
    > "$OUT/$K.format3.tsv"

  if [ ! -s "$TAB" ]; then
    {
      printf 'conjunto\t'
      head -1 "$OUT/$K.format3.tsv"
    } > "$TAB"
  fi

  {
    printf '%s\t' "$K"
    tail -1 "$OUT/$K.format3.tsv"
  } >> "$TAB"

  echo "[$K] sequences=$(grep -c '^>' "$F")"
}

for G in Asc FA Gra; do

  calculate_stats "GG_Trinity_$G" \
    "$PROJECT/trinity_gg_bam_tifrunner_N1/trinity_$G/Trinity-GG.fasta"

  calculate_stats "GG_final_$G" \
    "$FINAL/GG_${G}_final.mrna"

  calculate_stats "RC_Trinity_$G" \
    "$PROJECT/trinity_rc/trinity_$G.Trinity.fasta"

  calculate_stats "RC_rnaSPAdes_$G" \
    "$PROJECT/rnaspades/$G/transcripts.fasta"

  calculate_stats "RC_final_$G" \
    "$FINAL/RC_${G}_final.mrna"

done

cat "$TAB"

echo "ASSEMBLY_STATS_OK $(date -Is)"
