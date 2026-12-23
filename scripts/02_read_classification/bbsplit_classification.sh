
#!/usr/bin/env bash

# Classify paired-end RNA-seq reads using BBSplit.
# BBTools v39.01
# Activate the appropriate software environment before running.
#
# Usage:
# bash bbsplit_classification.sh sample_list.txt
#
# The sample list contains R1 FASTQ filenames, one per line.

set -eo pipefail

LIST="${1:?Sample list required}"

PROJECT="/path/to/project"

REF="$PROJECT/bbsplit_ref_tfrezzii_new"
DIR="$PROJECT/fastq_preproc"
OUTDIR="$PROJECT/bbsplit_out_new"
STAT="$PROJECT/bbsplit_stats_new"

mkdir -p "$OUTDIR" "$STAT"

while read -r R1; do
  [ -z "$R1" ] && continue

  R2="${R1/_1.fastq.gz/_2.fastq.gz}"
  name="${R1/_1.fastq.gz/}"
  name="${name/repair_clean_clumpify_/}"

  (
    exec 9>"$OUTDIR/.lock_$name"

    flock -n 9 || {
      echo "[skip] $name is being processed by another job"
      exit 0
    }

    [ -f "$OUTDIR/$name.ok" ] && {
      echo "[skip] $name already processed"
      exit 0
    }

    if [ ! -s "$DIR/$R1" ] || [ ! -s "$DIR/$R2" ]; then
      echo "[ERROR] Missing FASTQ files for $name"
      exit 1
    fi

    echo "[$(date -Is)] Processing $name"

    bbsplit.sh \
      -Xmx170g threads=64 pigz=t \
      path="$REF" build=1 \
      in="$DIR/$R1" in2="$DIR/$R2" \
      basename="$OUTDIR/o.${name}_%_#.fq.gz" \
      outu1="$OUTDIR/unmapped_${name}_1.fq.gz" \
      outu2="$OUTDIR/unmapped_${name}_2.fq.gz" \
      refstats="$STAT/${name}.refstats.txt" \
      scafstats="$STAT/${name}.scafstats.txt"

    touch "$OUTDIR/$name.ok"
    echo "[$(date -Is)] Completed $name"
  )

done < "$LIST"

echo "CLASSIFICATION_OK $(date -Is)"
