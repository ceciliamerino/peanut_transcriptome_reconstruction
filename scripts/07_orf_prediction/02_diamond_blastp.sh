#!/usr/bin/env bash

# Protein homology search using DIAMOND v2.1.10 against NCBI nr.

set -euo pipefail

PROJECT="/path/to/project"
DB="/path/to/databases/nr/nr.dmnd"
OUT="$PROJECT/diamond"
THREADS=64

mkdir -p "$OUT"

for E in GG RC; do
    for G in Asc FA Gra; do

        N="${E}_${G}"

        P=$(find "$PROJECT/transdecoder/$N/td" \
            -name longest_orfs.pep -type f -print -quit)

        if [[ -z "$P" ]]; then
            echo "ERROR: Candidate ORFs not found for $N" >&2
            exit 1
        fi

        diamond blastp \
            --query "$P" \
            --db "$DB" \
            --max-target-seqs 1 \
            --evalue 1e-5 \
            --threads "$THREADS" \
            --outfmt 6 qseqid sseqid pident length mismatch gapopen \
                qstart qend sstart send evalue bitscore qlen slen \
            --out "$OUT/$N.blastp.tsv" \
            2> "$OUT/$N.diamond.log"

        cut -f1-12 "$OUT/$N.blastp.tsv" \
            > "$OUT/$N.blastp.outfmt6"

    done
done
