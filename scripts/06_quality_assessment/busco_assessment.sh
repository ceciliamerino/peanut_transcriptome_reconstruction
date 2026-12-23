#!/usr/bin/env bash

# Assess transcriptome completeness using BUSCO v5.7.1
# with the fabales_odb10 lineage dataset.
#
# Usage:
# bash busco_assessment.sh <label> <input_fasta>

set -eo pipefail

N="${1:?Assembly label required}"
F="${2:?Input FASTA required}"

F=$(realpath "$F")

PROJECT="/path/to/project"

BUSCO_DB="/path/to/busco"

BUSCO_IMAGE="$PROJECT/busco_5.7.1.sif"

OUT="$PROJECT/busco_out"

mkdir -p "$OUT"
cd "$OUT"

NT=${SLURM_CPUS_PER_TASK:-32}

[ -s "$F" ] || {
  echo "[ERROR] Missing FASTA file: $F"
  exit 1
}

apptainer exec \
  -B "$PROJECT" \
  -B "$BUSCO_DB" \
  -B "$(dirname "$F")" \
  "$BUSCO_IMAGE" busco \
  -i "$F" \
  -o "$N" \
  -m transcriptome \
  -l "$BUSCO_DB/lineages/fabales_odb10" \
  --offline \
  --download_path "$BUSCO_DB" \
  -c "$NT" \
  -f

grep -E 'C:|Complete BUSCOs|Single|Duplicated|Fragmented|Missing' \
  "$OUT/$N/short_summary"*.txt | head -8

echo "BUSCO_OK ${N} $(date -Is)"
