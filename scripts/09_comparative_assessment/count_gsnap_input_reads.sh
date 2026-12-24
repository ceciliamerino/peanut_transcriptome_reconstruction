#!/usr/bin/env bash
# Adapted from the executed December 21, 2026 script.
# Set PROJECT to the project directory (absolute path without spaces).
# Lecturas de entrada de GSNAP por biblioteca (FASTQ normalizados left/right.norm.fq),
# para comparar con los registros primarios: con -N 1, GSNAP 2017 escribe algunas
# lecturas como mas de un registro primario, de modo que primarios > lecturas.
set -eo pipefail
S="${PROJECT:-/path/to/project}"; O=$S/revision_cecilia/flagstat_primarios
mkdir -p "$O"
cuenta() { N=$1; l=$(( $(wc -l < $2/norm/$N/left.norm.fq) / 4 )); r=$(( $(wc -l < $2/norm/$N/right.norm.fq) / 4 )); printf '%s\t%s\t%s\n' $N $l $r; }
export -f cuenta
{ printf 'biblioteca\tlecturas_R1\tlecturas_R2\n'; xargs -P 12 -I{} bash -c "cuenta {} $S" < $S/samples_mani.txt | sort; } > $O/lecturas_entrada_gsnap.tsv
echo LECTURAS_ENTRADA_OK $(date -Is)
