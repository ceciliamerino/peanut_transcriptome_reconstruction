#!/usr/bin/env bash

# Merge coordinate-sorted BAM files by peanut genotype.
# Each genotype comprises 12 RNA-seq libraries.
#
# Usage:
# bash merge_bams_by_cultivar.sh <genotype> [bam_directory]

set -eo pipefail

G="${1:?Genotype required (Asc|FA|Gra)}"

PROJECT="/path/to/project"

BAMD="${2:-$PROJECT/bam_tifrunner_N1}"
OUT="$BAMD/merged_${G}.bam"

mapfile -t L < <(ls "$BAMD"/*_${G}_*.sorted.bam | sort)

echo "[$G] ${#L[@]} BAM files to merge"

[ "${#L[@]}" -eq 12 ] || {
  echo "[ERROR] Expected 12 BAM files for $G"
  exit 1
}

samtools merge -@ 16 -f "$OUT" "${L[@]}"

samtools index -@ 8 "$OUT"

samtools view -H "$OUT" | grep '@HD'

samtools flagstat -@ 8 "$OUT" \
  > "${OUT%.bam}.flagstat.txt"

echo "BAM_MERGE_OK ${G} $(date -Is)"
