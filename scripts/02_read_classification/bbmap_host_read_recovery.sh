
#!/usr/bin/env bash

# Recover additional host-derived reads using BBMap.
# BBTools v39.01
# Activate the appropriate software environment before running.
#
# Usage:
# bash bbmap_host_read_recovery.sh <genotype>
#
# Genotype: Asc, FA, or Gra

set -eo pipefail

G="${1:?Genotype required (Asc|FA|Gra)}"

PROJECT="/path/to/project"
REFDIR="/path/to/genomes/arachis"

IN="$PROJECT/bbsplit_out_new"
OUT="$PROJECT/bbmap_recovery_new/$G"

mkdir -p "$OUT"
cd "$OUT"

# Step 1. Combine fungal-bin and unassigned reads.

for m in 1 2; do
  if [ ! -s "entrada_${m}.fq.gz" ]; then
    ls "$IN"/o.*_${G}_*_tfrezzii_${m}.fq.gz \
       "$IN"/unmapped_*${G}*_${m}.fq.gz |
       sort > "lista_${m}.txt"

    xargs cat < "lista_${m}.txt" > "entrada_${m}.fq.gz"
  fi
done

echo "[input] $(du -b entrada_1.fq.gz | cut -f1) + $(du -b entrada_2.fq.gz | cut -f1) bytes"

# Step 2. Map reads independently against each peanut reference.

: > nombres_todos.txt

for REF in "$REFDIR"/*.genome_main.fna.gz; do

  N=$(basename "$REF" .genome_main.fna.gz |
      sed 's/^arahy\.//; s/\..*//')

  if [ ! -s "mapeadas_${N}_1.fq.gz" ]; then

    bbmap.sh -Xmx170g threads=64 nodisk \
      in1=entrada_1.fq.gz \
      in2=entrada_2.fq.gz \
      ref="$REF" \
      outm1="mapeadas_${N}_1.fq.gz" \
      outm2="mapeadas_${N}_2.fq.gz" \
      statsfile="stats_${N}.txt" 2>&1 | tail -5

  fi

  zcat "mapeadas_${N}_1.fq.gz" |
    awk 'NR%4==1' |
    sed 's/^@//; s/[ \t].*//; s|/[12]$||' >> nombres_todos.txt

  echo "[$N] $(zcat mapeadas_${N}_1.fq.gz | awk 'END{print NR/4}') mapped read pairs"

done

# Step 3. Deduplicate read identifiers and recover unique read pairs.

sort -u nombres_todos.txt > nombres_unicos.txt

echo "[dedup] $(wc -l < nombres_todos.txt) -> $(wc -l < nombres_unicos.txt) unique identifiers"

filterbyname.sh -Xmx170g \
  in=entrada_1.fq.gz \
  in2=entrada_2.fq.gz \
  names=nombres_unicos.txt \
  include=t \
  out="recuperadas_${G}_1.fq.gz" \
  out2="recuperadas_${G}_2.fq.gz" 2>&1 | tail -4

echo "[total] Input: $(zcat entrada_1.fq.gz | awk 'END{print NR/4}') pairs"

echo "[total] Recovered: $(zcat recuperadas_${G}_1.fq.gz | awk 'END{print NR/4}') pairs"

echo "RECOVERY_OK ${G} $(date -Is)"

  
