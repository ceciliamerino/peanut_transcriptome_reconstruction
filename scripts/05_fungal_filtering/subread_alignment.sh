
#!/usr/bin/env bash

# Align curated transcriptomes against the chromosome-level
# genome of Thecaphora frezzii and remove potentially fungal-derived sequences.
# Subread v2.0.6
#
# Usage:
# bash subread_alignment.sh RC
# bash subread_alignment.sh GG

set -eo pipefail

STRATEGY="${1:?Reconstruction strategy required (RC|GG)}"

case "$STRATEGY" in
  RC|GG) ;;
  *)
    echo "[ERROR] Strategy must be RC or GG"
    exit 1
    ;;
esac

PROJECT="/path/to/project"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

IDX="$PROJECT/subread_idx_tfrezzii_new/tfrezzii_new"
OUT="$PROJECT/filtrado_fungico_transcriptomas_nuevos"

mkdir -p "$OUT"

for G in Asc FA Gra; do

  N="${STRATEGY}_${G}"
  F="$PROJECT/evigene_out/$N/okayset/$N.okay.mrna"

  [ -s "$F" ] || {
    echo "[ERROR] Missing curated transcriptome: $F"
    exit 1
  }

  if [ ! -s "$OUT/$N.ids.txt" ]; then

    echo "[$(date -Is)] Aligning $N"

    subread-align \
      -i "$IDX" \
      -r "$F" \
      -T 64 \
      -o "$OUT/$N.sam" \
      --SAMoutput \
      -t 1 2>&1 | tail -3

    python3 "$SCRIPT_DIR/02_extract_transcript_ids.py" \
      "$OUT/$N.sam" "$OUT/$N"

    gzip -f "$OUT/$N.sam"

  fi

  python3 "$SCRIPT_DIR/03_filter_fasta_by_ids.py" \
    "$F" \
    "$OUT/$N.ids.txt" \
    "$OUT/${N}_final.mrna"

done

echo "FUNGAL_FILTERING_OK ${STRATEGY} $(date -Is)"
