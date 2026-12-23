#!/usr/bin/env bash

# Predict coding regions in all 15 sequence sets.
# GeneMarkS-T v5.1
#
# A valid local installation and license are required.

set -eo pipefail

PROJECT="/path/to/project"

GMST="/path/to/gmst/gmst.pl"

OUT="$PROJECT/genemarkst"
FINAL="$PROJECT/filtrado_fungico_transcriptomas_nuevos"

mkdir -p "$OUT"

declare -A FA

for G in Asc FA Gra; do

  FA[GG_Trinity_$G]="$PROJECT/trinity_gg_bam_tifrunner_N1/trinity_$G/Trinity-GG.fasta"

  FA[RC_Trinity_$G]="$PROJECT/trinity_rc/trinity_$G.Trinity.fasta"

  FA[RC_rnaSPAdes_$G]="$PROJECT/rnaspades/$G/transcripts.fasta"

  FA[GG_final_$G]="$FINAL/GG_${G}_final.mrna"

  FA[RC_final_$G]="$FINAL/RC_${G}_final.mrna"

done

# Predict coding regions.

mapfile -t KEYS < <(printf '%s\n' "${!FA[@]}" | sort)

for K in "${KEYS[@]}"; do

  [ -s "${FA[$K]}" ] || {
    echo "[ERROR] Missing FASTA file: ${FA[$K]}"
    exit 1
  }

  (
    mkdir -p "$OUT/$K"
    cd "$OUT/$K"

    "$GMST" "${FA[$K]}" \
      --output "$OUT/$K.lst" \
      --strand direct \
      > "$OUT/$K.log" 2>&1
  )

  echo "Completed $K"

done

# Summarize predicted coding regions.

printf 'conjunto\ttranscriptos\tgenes_predichos\n' \
  > "$OUT/predicted_genes.tsv"

for K in "${KEYS[@]}"; do

  N=$(grep -c '^>' "${FA[$K]}")

  G=$(awk '
    BEGIN {r=0; n=0}
    {
      if (NF==0) {r=0; next}
      if ($1=="#" && $2=="Length") {r=1; next}
      if (r==1) n++
    }
    END {print n}
  ' "$OUT/$K.lst")

  printf '%s\t%s\t%s\n' "$K" "$N" "$G" \
    >> "$OUT/predicted_genes.tsv"

done

cat "$OUT/predicted_genes.tsv"

echo "GENEMARKST_OK $(date -Is)"
