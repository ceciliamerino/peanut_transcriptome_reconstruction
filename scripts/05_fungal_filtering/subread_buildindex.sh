#!/usr/bin/env bash

# Build the Subread index from the chromosome-level
# genome assembly of Thecaphora frezzii.
# Subread v2.0.6
# Activate the appropriate software environment before running.

set -eo pipefail

PROJECT="/path/to/project"

GEN="/path/to/genomes/tfrezzii/GCA_054907475.1_ASM5490747v1_genomic.fna"

IDX="$PROJECT/subread_idx_tfrezzii_new/tfrezzii_new"

mkdir -p "$(dirname "$IDX")"

subread-buildindex \
  -o "$IDX" \
  "$GEN"

echo "SUBREAD_INDEX_OK $(date -Is)"
