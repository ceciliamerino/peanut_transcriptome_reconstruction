#!/usr/bin/env bash

# Build the GMAP/GSNAP reference index for TifRunner v2.
# GSNAP v2017-02-15
# Activate the appropriate software environment before running.

set -eo pipefail

PROJECT="/path/to/project"

GENOME="/path/to/genomes/arachis/arahy.Tifrunner.gnm2.J5K5.genome_main.fna.gz"

DB="$PROJECT/gmapdb"
TMP="$PROJECT/tmp_gmapbuild"

mkdir -p "$DB" "$TMP"

gmap_build \
  -D "$DB" \
  -d Tifrunner_gnm2 \
  -g \
  -T "$TMP" \
  "$GENOME"

echo "GSNAP_INDEX_OK $(date -Is)"

du -sb "$DB/Tifrunner_gnm2" |
  awk '{printf "index_size: %.1f GB\n", $1/1e9}'
