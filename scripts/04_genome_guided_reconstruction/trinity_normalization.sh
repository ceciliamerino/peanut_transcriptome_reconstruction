#!/usr/bin/env bash

# In silico read normalization before genome-guided reconstruction.
# Trinity v2.15.2
#
# Usage:
# bash trinity_normalization.sh sample_list.txt
#
# The sample list contains library identifiers, one per line.

set -eo pipefail

LIST="${1:?Sample list required}"

PROJECT="/path/to/project"

D="$PROJECT/fastq_preproc"

TRINITY_IMAGE="$PROJECT/trinity_2.15.2.sif"

while read -r N; do

  [ -z "$N" ] && continue

  OUT="$PROJECT/norm/$N"

  mkdir -p "$OUT"

  if ls "$OUT"/*_1.fastq.gz.normalized_*.fq.ok >/dev/null 2>&1; then
    echo "[skip] $N already normalized"
    continue
  fi

  R1="$D/repair_clean_clumpify_${N}_1.fastq.gz"
  R2="$D/repair_clean_clumpify_${N}_2.fastq.gz"

  [ -s "$R1" ] && [ -s "$R2" ] || {
    echo "[ERROR] Missing FASTQ files for $N"
    exit 1
  }

  echo "[$(date -Is)] Normalizing $N"

  APPTAINERENV_LC_ALL=C apptainer exec \
    -B "$PROJECT" "$TRINITY_IMAGE" \
    /usr/local/bin/util/insilico_read_normalization.pl \
    --seqType fq \
    --JM 150G \
    --max_cov 50 \
    --left "$R1" \
    --right "$R2" \
    --pairs_together \
    --SS_lib_type FR \
    --output "$OUT" \
    --CPU 64

  echo "[$(date -Is)] Completed $N"

done < "$LIST"

echo "GG_NORMALIZATION_OK $(date -Is)"
