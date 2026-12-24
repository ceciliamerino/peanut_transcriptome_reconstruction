#!/usr/bin/env bash

# Final ORF prediction using TransDecoder v5.7.1
# with DIAMOND protein homology evidence.

set -euo pipefail

PROJECT="/path/to/project"

F="$PROJECT/filtrado_fungico_transcriptomas_nuevos"
OUT="$PROJECT/transdecoder"
DIAMOND="$PROJECT/diamond"

for E in GG RC; do
    for G in Asc FA Gra; do

        N="${E}_${G}"

        cd "$OUT/$N"

        TransDecoder.Predict \
            -t "$F/${N}_final.mrna" \
            -O "$OUT/$N/td" \
            --retain_blastp_hits "$DIAMOND/$N.blastp.outfmt6" \
            --single_best_only \
            > "$OUT/$N.predict.log" 2>&1

    done
done
