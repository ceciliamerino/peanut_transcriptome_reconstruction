#!/usr/bin/env bash

# Deduplication of predicted protein sequences using SeqKit v2.10.1.

set -euo pipefail

PROJECT="/path/to/project"

IN="$PROJECT/transdecoder"
OUT="$PROJECT/protein_analysis"

mkdir -p "$OUT"

for E in GG RC; do
    for G in Asc FA Gra; do

        N="${E}_${G}"

        seqkit rmdup -s \
            "$IN/$N/${N}_final.mrna.transdecoder.pep" \
            -o "$OUT/${N}.unique.pep"

    done
done

