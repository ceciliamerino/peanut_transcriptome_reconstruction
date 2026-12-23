#!/usr/bin/env bash

# Normalize host-associated paired-end reads using ORNA v2.0
# before rnaSPAdes assembly.
#
# Usage:
# bash orna_normalization.sh <genotype>

set -eo pipefail

G="${1:?Genotype required (Asc|FA|Gra)}"

PROJECT="/path/to/project"

IN="$PROJECT/rc_input"
OUT="$PROJECT/orna/$G"

mkdir -p "$OUT"
cd "$OUT"

NT=${SLURM_CPUS_PER_TASK:-32}

ORNA \
  -pair1 "$IN/${G}_1.fq.gz" \
  -pair2 "$IN/${G}_2.fq.gz" \
  -output "orna_${G}" \
  -base 1.7 \
  -kmer 21 \
  -type fastq \
  -nb-cores "$NT"

for f in orna_${G}*.fq; do
  [ -f "$f" ] && echo "$f: $(( $(wc -l < "$f") / 4 )) reads"
done

if command -v pigz >/dev/null; then
  pigz -p 16 -f orna_${G}*.fq
else
  echo "[INFO] FASTQ files remain uncompressed"
fi

echo "ORNA_OK ${G} $(date -Is)"
