#!/usr/bin/env bash

# Identification of candidate long ORFs using TransDecoder v5.7.1.
# Default minimum protein length: 100 amino acids.

set -euo pipefail

PROJECT="/path/to/project"

F="$PROJECT/filtrado_fungico_transcriptomas_nuevos"
OUT="$PROJECT/transdecoder"

mkdir -p "$OUT"

for E in GG RC; do
    for G in Asc FA Gra; do

        N="${E}_${G}"

        mkdir -p "$OUT/$N/td"

        TransDecoder.LongOrfs \
            -t "$F/${N}_final.mrna" \
            -O "$OUT/$N/td" \
            > "$OUT/$N.log" 2>&1

    done
done
