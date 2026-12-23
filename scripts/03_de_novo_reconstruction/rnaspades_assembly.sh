#!/usr/bin/env bash

# Transcriptome assembly using rnaSPAdes v3.15.5.
# Input reads were previously normalized with ORNA v2.0.
#
# Usage:
# bash rnaspades_assembly.sh <genotype>

set -eo pipefail

G="${1:?Genotype required (Asc|FA|Gra)}"

PROJECT="/path/to/project"

IN="$PROJECT/orna/$G"
OUT="$PROJECT/rnaspades/$G"

mkdir -p "$(dirname "$OUT")"

NT=${SLURM_CPUS_PER_TASK:-32}

R1="$IN/orna_${G}_1.fq"
R2="$IN/orna_${G}_2.fq"

# Accept uncompressed or gzip-compressed FASTQ files.

if [ -s "${R1}.gz" ] && [ -s "${R2}.gz" ]; then
  R1="${R1}.gz"
  R2="${R2}.gz"
fi

[ -s "$R1" ] && [ -s "$R2" ] || {
  echo "[ERROR] Missing ORNA-normalized reads for $G"
  exit 1
}

rnaspades.py \
  -1 "$R1" \
  -2 "$R2" \
  --ss rf \
  -o "$OUT" \
  -t "$NT" \
  -m 170

echo "RNASPADES_OK ${G} $(date -Is)"
