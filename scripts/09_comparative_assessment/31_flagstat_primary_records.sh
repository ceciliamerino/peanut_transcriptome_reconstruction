#!/usr/bin/env bash
# Adapted from the executed December 21, 2026 script.
# Set PROJECT to the project directory (absolute path without spaces).
# Registros primarios de los 36 BAM de GSNAP con -N 1 (bam_tifrunner_N1), .
# samtools 1.18 flagstat informa "primary" y "primary mapped" (sin secundarios ni
# suplementarios). Los BAM incluyen las lecturas no mapeadas.
# Control independiente: samtools view -c -F 0x900 (primarios) y -F 0x904 (primarios mapeados).
set -eo pipefail
S="${PROJECT:-/path/to/project}"; B=$S/bam_tifrunner_N1; O=$S/revision_cecilia/flagstat_primarios
mkdir -p "$O"
samtools --version | head -1 > $O/version_samtools.txt
ls $B/*.sorted.bam | grep -v merged_ > $O/lista_bam.txt
[ "$(wc -l < $O/lista_bam.txt)" -eq 36 ] || { echo "[ERROR] no son 36 BAM"; exit 1; }
uno() {
  f=$1; N=$(basename $f .sorted.bam); O=$2
  samtools flagstat -@ 2 -O tsv $f > $O/$N.flagstat_1.18.tsv
  p=$(samtools view -c -@ 2 -F 0x900 $f); pm=$(samtools view -c -@ 2 -F 0x904 $f)
  printf '%s\t%s\t%s\n' $N $p $pm > $O/$N.control_view.tsv
}
export -f uno
xargs -P 12 -I{} bash -c 'uno {} '"$O" < $O/lista_bam.txt
echo FLAGSTAT_PRIMARIOS_OK $(date -Is)
