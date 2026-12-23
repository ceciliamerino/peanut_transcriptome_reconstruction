#!/usr/bin/env bash

# Reference-based transcriptome quality assessment.
# rnaQUAST v2.3.0
#
# Usage:
# bash rnaquast_reference.sh <genotype>

set -eo pipefail

G="${1:?Genotype required (Asc|FA|Gra)}"

PROJECT="/path/to/project"
GENOME_DIR="/path/to/genomes/arachis"

F="$PROJECT/filtrado_fungico_transcriptomas_nuevos"

REF="$GENOME_DIR/arahy.Tifrunner.gnm2.J5K5.genome_main.fna"

GFF="$GENOME_DIR/arahy.Tifrunner.gnm2.ann1.4K0L.gene_models_main.gff3"

INDEX="$PROJECT/gmapdb/Tifrunner_gnm2"

OUT="$PROJECT/rnaquast_ref2/$G"

RNAQUAST_IMAGE="$PROJECT/rnaquast_2.3.0.sif"

NT=${SLURM_CPUS_PER_TASK:-32}

mkdir -p "$(dirname "$OUT")"

[ -s "$REF" ] || zcat "${REF}.gz" > "$REF"
[ -s "$GFF" ] || zcat "${GFF}.gz" > "$GFF"

apptainer exec \
  -B "$PROJECT" \
  -B "$GENOME_DIR" \
  "$RNAQUAST_IMAGE" rnaQUAST.py \
  --threads "$NT" \
  --transcripts "$F/GG_${G}_final.mrna" "$F/RC_${G}_final.mrna" \
  --reference "$REF" \
  --gtf "$GFF" \
  --gmap_index "$INDEX" \
  --min_alignment 50 \
  --lower_threshold 0.5 \
  --upper_threshold 0.95 \
  --strand_specific \
  -o "$OUT"

echo "RNAQUAST_OK ${G} $(date -Is)"
