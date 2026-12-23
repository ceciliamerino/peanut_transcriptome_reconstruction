#!/usr/bin/env bash

# Build the BBSplit reference database for host-pathogen read classification.
# BBTools v39.01
# Activate the appropriate software environment before running.
# Edit the paths below to match your local installation.

set -eo pipefail

G="/path/to/genomes"
OUT="/path/to/project/bbsplit_ref_tfrezzii_new"

mkdir -p "$OUT"

bbsplit.sh build=1 \
  path="$OUT" \
  ref_tifrunner="$G/arachis/arahy.Tifrunner.gnm2.J5K5.genome_main.fna.gz" \
  ref_shitouqi="$G/arachis/arahy.Shitouqi.gnm1.L4VP.genome_main.fna.gz" \
  ref_fuhuasheng="$G/arachis/arahy.Fuhuasheng.gnm1.XX5Y.genome_main.fna.gz" \
  ref_bailey="$G/arachis/arahy.BaileyII.gnm1.1JTF.genome_main.fna.gz" \
  ref_tfrezzii="$G/tfrezzii/GCA_054907475.1_ASM5490747v1_genomic.fna" \
  threads=64 -Xmx170g

echo "INDEX_OK $(date -Is)"
du -sb "$OUT" | awk '{print "index_size_bytes", $1}'
