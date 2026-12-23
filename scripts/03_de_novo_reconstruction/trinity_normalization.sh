#!/usr/bin/env bash

# In silico normalization before de novo Trinity assembly.
# Trinity v2.15.2
#
# Usage:
# bash trinity_normalization.sh <genotype>

set -eo pipefail

G="${1:?Genotype required (Asc|FA|Gra)}"

PROJECT="/path/to/project"

IN="$PROJECT/rc_input"
OUT="$PROJECT/rc_norm/$G"

TRINITY_IMAGE="$PROJECT/trinity_2.15.2.sif"

mkdir -p "$OUT"

APPTAINERENV_LC_ALL=C apptainer exec \
  -B "$PROJECT" "$TRINITY_IMAGE" \
  /usr/local/bin/util/insilico_read_normalization.pl \
  --seqType fq \
  --JM 100G \
  --max_cov 200 \
  --min_cov 1 \
  --max_CV 10000 \
  --left "$IN/${G}_1.fq.gz" \
  --right "$IN/${G}_2.fq.gz" \
  --pairs_together \
  --SS_lib_type RF \
  --PARALLEL_STATS \
  --output "$OUT" \
  --CPU 64

echo "RC_NORMALIZATION_OK ${G} $(date -Is)"
