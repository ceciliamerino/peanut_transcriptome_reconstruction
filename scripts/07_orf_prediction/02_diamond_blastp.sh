#!/usr/bin/env bash

# Construction of the DIAMOND database from NCBI nr.
# DIAMOND v2.1.10.

set -euo pipefail

DB_DIR="/path/to/databases/nr"
THREADS=64

cd "$DB_DIR"

diamond makedb \
    --in nr.gz \
    -d nr \
    --threads "$THREADS"

diamond dbinfo -d nr
