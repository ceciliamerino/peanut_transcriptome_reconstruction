#!/usr/bin/env bash

# Transcriptome curation using EvidentialGene v2022.04.05.
# Activate the appropriate software environment before running.
#
# Usage:
# bash evidentialgene_curation.sh <label> <input_fasta>

set -eo pipefail

ET="${1:?Assembly label required}"
FA="${2:?Input FASTA required}"

FA=$(realpath "$FA")

PROJECT="/path/to/project"

export EVIGENES="/path/to/evigene/scripts"
BLAST_BIN="/path/to/blast/bin"

export PATH="$BLAST_BIN:$EVIGENES:$EVIGENES/prot:$PATH"

NT=${SLURM_CPUS_PER_TASK:-32}

OUT="$PROJECT/evigene_out/$ET"

mkdir -p "$OUT"
cd "$OUT"

[ -s "$ET.cdna" ] || cp "$FA" "$ET.cdna"

perl "$EVIGENES/prot/tr2aacds4_22a.pl" \
  -cdnaseq "$ET.cdna" \
  -species=fabales \
  -NCPU "$NT" \
  -MAXMEM 150000 \
  -logfile

echo "Curated sequences:"

for f in okayset/*.mrna okayset/*.aa; do
  [ -s "$f" ] && echo "$f sequences=$(grep -c '^>' "$f")"
done

echo "EVIDENTIALGENE_OK ${ET} $(date -Is)"
