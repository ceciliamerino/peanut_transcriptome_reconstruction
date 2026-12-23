#!/usr/bin/env bash

# Genome-guided transcriptome reconstruction using Trinity v2.15.2.
#
# Usage:
# bash trinity_genome_guided.sh <genotype> [bam_directory]

set -eo pipefail

G="${1:?Genotype required (Asc|FA|Gra)}"

PROJECT="/path/to/project"

BAMD="${2:-$PROJECT/bam_tifrunner_N1}"
BAM="$BAMD/merged_${G}.bam"

OUTD="$PROJECT/trinity_gg_$(basename "$BAMD")/trinity_${G}"

TRINITY_IMAGE="$PROJECT/trinity_2.15.2.sif"

mkdir -p "$OUTD"

[ -s "$BAM" ] || {
  echo "[ERROR] Missing BAM file: $BAM"
  exit 1
}

NT=${SLURM_CPUS_PER_TASK:-32}

APPTAINERENV_LC_ALL=C apptainer exec \
  -B "$PROJECT" "$TRINITY_IMAGE" Trinity \
  --genome_guided_bam "$BAM" \
  --genome_guided_max_intron 15000 \
  --no_normalize_reads \
  --SS_lib_type RF \
  --max_memory 150G \
  --CPU "$NT" \
  --output "$OUTD"

echo "TRINITY_GG_OK ${G} $(date -Is)"
