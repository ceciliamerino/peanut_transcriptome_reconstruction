
#!/usr/bin/env bash

# Combine host-associated reads retained by BBSplit and
# additional host reads recovered and deduplicated by BBMap.
# BBTools v39.01
#
# Usage:
# bash combine_host_reads.sh <genotype>

set -eo pipefail

G="${1:?Genotype required (Asc|FA|Gra)}"

PROJECT="/path/to/project"

IN="$PROJECT/bbsplit_out_new"
REC="$PROJECT/bbmap_recovery_new/$G"
OUT="$PROJECT/rc_input"

mkdir -p "$OUT"

for m in 1 2; do

  : > "$OUT/lista_${G}_${m}.txt"

  for R in tifrunner shitouqi fuhuasheng bailey; do
    ls "$IN"/o.*_${G}_*_${R}_${m}.fq.gz |
      sort >> "$OUT/lista_${G}_${m}.txt"
  done

  echo "$REC/recuperadas_${G}_${m}.fq.gz" \
    >> "$OUT/lista_${G}_${m}.txt"

done

# Verify that the R1 and R2 file lists correspond.

diff \
  <(sed 's/_1\.fq\.gz$//; s/_1$//' "$OUT/lista_${G}_1.txt") \
  <(sed 's/_2\.fq\.gz$//; s/_2$//' "$OUT/lista_${G}_2.txt") \
  > /dev/null || {
    echo "[ERROR] R1 and R2 file lists do not correspond"
    exit 1
  }

echo "[$G] $(wc -l < "$OUT/lista_${G}_1.txt") files per read direction"

# Concatenate paired-end reads.

for m in 1 2; do
  xargs cat < "$OUT/lista_${G}_${m}.txt" \
    > "$OUT/${G}_${m}.fq.gz"
done

# Verify read pairing.

reformat.sh -Xmx100g \
  in1="$OUT/${G}_1.fq.gz" \
  in2="$OUT/${G}_2.fq.gz" \
  vpair 2>&1 | tail -8

echo "RC_COMBINATION_OK ${G} $(date -Is)"
