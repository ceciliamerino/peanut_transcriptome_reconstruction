#!/usr/bin/env bash

# Builds the BBSplit reference database used for host-pathogen read classification.
#
# Reference genome assemblies are listed in:
# ../../resources/README.md
#
# Edit the paths to the reference FASTA files before running.

REF_FUHUASHENG="/path/to/Fuhuasheng_reference.fna"
REF_SHITOUQI="/path/to/Shitouqi_reference.fna"
REF_TIFRUNNER="/path/to/Tifrunner_reference.fna"
REF_BAILEY="/path/to/BaileyII_reference.fna"
# Chromosome-level Thecaphora frezzii genome (GCA_054907475.1)
REF_TFREZZII="/path/to/GCA_054907475.1_genomic.fna"

bbsplit.sh \
  build=1 \
  ref_fuhuasheng="$REF_FUHUASHENG" \
  ref_shitouqi="$REF_SHITOUQI" \
  ref_tifrunner="$REF_TIFRUNNER" \
  ref_bailey="$REF_BAILEY" \
  ref_tfrezzii="$REF_TFREZZII" \
  -Xmx48g
