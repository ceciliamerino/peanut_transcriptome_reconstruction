
#!/usr/bin/env bash

# Concatenate Trinity and rnaSPAdes assemblies,
# verify unique transcript identifiers, and initiate
# EvidentialGene curation.
#
# Usage:
# bash concatenate_and_curate.sh <genotype>

set -eo pipefail

G="${1:?Genotype required (Asc|FA|Gra)}"

PROJECT="/path/to/project"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

T="$PROJECT/trinity_rc/trinity_${G}.Trinity.fasta"
R="$PROJECT/rnaspades/${G}/transcripts.fasta"

D="$PROJECT/rc_concat"
C="$D/RC_${G}.cdna"

mkdir -p "$D"

# Concatenate transcriptome assemblies.

if [ ! -s "$C" ]; then
  {
    cat "$T"
    printf '\n'
    cat "$R"
  } | awk 'NF' > "$C"
fi

# Verify uniqueness of transcript identifiers.

tot=$(grep -c '^>' "$C")

uni=$(grep '^>' "$C" |
      sed 's/^>//; s/[ \t].*//' |
      sort -u |
      wc -l)

echo "[$G] Total transcripts=$tot; unique identifiers=$uni"

[ "$tot" -eq "$uni" ] || {
  echo "[ERROR] Duplicate transcript identifiers"
  exit 1
}

# Perform EvidentialGene curation.

bash "$SCRIPT_DIR/evidentialgene_curation.sh" \
  "RC_${G}" "$C"

echo "RC_CURATION_OK ${G} $(date -Is)"
