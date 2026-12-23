#!/usr/bin/env bash

# Curate genome-guided transcriptome assemblies using
# the same EvidentialGene workflow applied to RC assemblies.
#
# Usage:
# bash evidentialgene_curation.sh <label> <input_fasta>

set -eo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

bash "$SCRIPT_DIR/../03_de_novo_reconstruction/evidentialgene_curation.sh" "$@"
