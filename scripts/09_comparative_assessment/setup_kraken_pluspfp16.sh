#!/usr/bin/env bash
# Adapted from the executed December 2026 script. Set PROJECT and DB_ROOT
# to the actual project and database directories; activate the required tools.
set -euo pipefail

DB_ROOT="${DB_ROOT:-/path/to/databases}"
mkdir -p "$DB_ROOT/kraken2/pluspfp16_20261022"
cd "$DB_ROOT/kraken2"
curl -fL -C - -o k2_pluspfp_16_GB_20261022.tar.gz https://genome-idx.s3.amazonaws.com/kraken/k2_pluspfp_16_GB_20261022.tar.gz
tar -xzf k2_pluspfp_16_GB_20261022.tar.gz -C pluspfp16_20261022
rm -f k2_pluspfp_16_GB_20261022.tar.gz
du -sh pluspfp16_20261022
echo "KRAKEN_PFP16_OK $(date -Is)"
