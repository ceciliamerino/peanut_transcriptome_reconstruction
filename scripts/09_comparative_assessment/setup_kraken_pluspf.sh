#!/usr/bin/env bash
# Adapted from the executed December 2026 script. Set PROJECT and DB_ROOT
# to the actual project and database directories; activate the required tools.
set -euo pipefail

DB_ROOT="${DB_ROOT:-/path/to/databases}"
mkdir -p "$DB_ROOT/kraken2/pluspf_20261022"
cd "$DB_ROOT/kraken2"
URL=https://genome-idx.s3.amazonaws.com/kraken/k2_pluspf_20261022.tar.gz
curl -fL -C - -o k2_pluspf_20261022.tar.gz "$URL"
ls -l k2_pluspf_20261022.tar.gz
tar -xzf k2_pluspf_20261022.tar.gz -C pluspf_20261022
ls -l pluspf_20261022
rm -f k2_pluspf_20261022.tar.gz
echo "KRAKEN_SETUP_OK $(date -Is)"
