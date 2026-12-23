
#!/usr/bin/env bash

# De novo transcriptome assembly using Trinity v2.15.1.
# Input reads were previously normalized with Trinity v2.15.2.
#
# Usage:
# bash trinity_assembly.sh <genotype>

set -eo pipefail

G="${1:?Genotype required (Asc|FA|Gra)}"

PROJECT="/path/to/project"

N="$PROJECT/rc_norm/$G"
OUT="$PROJECT/trinity_rc/trinity_${G}"

TRINITY_IMAGE="$PROJECT/trinity_2.15.1.sif"

R1=$(ls "$N"/${G}_1.fq.gz.normalized_*.fq)
R2=$(ls "$N"/${G}_2.fq.gz.normalized_*.fq)

[ -s "$R1" ] && [ -s "$R2" ] || {
  echo "[ERROR] Missing normalized reads for $G"
  exit 1
}

mkdir -p "$(dirname "$OUT")"

NT=${SLURM_CPUS_PER_TASK:-32}

APPTAINERENV_LC_ALL=C apptainer exec \
  -B "$PROJECT" "$TRINITY_IMAGE" Trinity \
  --seqType fq \
  --left "$R1" \
  --right "$R2" \
  --SS_lib_type RF \
  --no_normalize_reads \
  --CPU "$NT" \
  --max_memory 150G \
  --output "$OUT"

echo "TRINITY_RC_OK ${G} $(date -Is)"
