#!/usr/bin/env bash

# Align normalized RNA-seq reads against TifRunner v2.
# GSNAP v2017-02-15
# Activate the appropriate software environment before running.
#
# Usage:
# bash gsnap_align.sh sample_list.txt

set -eo pipefail

LIST="${1:?Sample list required}"

PROJECT="/path/to/project"

DB="$PROJECT/gmapdb"
OUTD="$PROJECT/bam_tifrunner_N1"

NT=${SLURM_CPUS_PER_TASK:-16}

mkdir -p "$OUTD"

while read -r N; do

  [ -z "$N" ] && continue

  BAM="$OUTD/$N.sorted.bam"

  if [ -f "$BAM.ok" ]; then
    echo "[skip] $N already processed"
    continue
  fi

  R1="$PROJECT/norm/$N/left.norm.fq"
  R2="$PROJECT/norm/$N/right.norm.fq"

  [ -s "$R1" ] && [ -s "$R2" ] || {
    echo "[ERROR] Missing normalized reads for $N"
    exit 1
  }

  echo "[$(date -Is)] Aligning $N"

  gsnap \
    -D "$DB" \
    --db Tifrunner_gnm2 \
    -A sam \
    -t "$NT" \
    -B 2 \
    -N 1 \
    "$R1" "$R2" \
    | samtools view -b -@ 4 - \
    | samtools sort -@ 8 -m 2G -o "$BAM" -

  samtools index -@ 4 "$BAM"

  samtools flagstat -@ 4 "$BAM" \
    > "$OUTD/$N.flagstat.txt"

  touch "$BAM.ok"

  echo "[$(date -Is)] Completed $N"

done < "$LIST"

echo "GSNAP_ALIGNMENT_OK $(date -Is)"
