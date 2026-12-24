#!/usr/bin/env bash
# Adapted from the executed December 2026 script. Set PROJECT and DB_ROOT
# to the actual project and database directories; activate the required tools.
# Tamizaje taxonomico de los seis transcriptomas finales con Kraken2.
# Se corre con dos bases: PlusPF (sin plantas) y PlusPFP (con plantas), para
# medir cuantas asignaciones se deben a la ausencia de referencias vegetales.
set -eo pipefail
DB="${1:?provide database: pluspf_20261022 or pluspfp16_20261022}"
case "$DB" in
  pluspf_20261022|pluspfp16_20261022) ;;
  *) echo "Unsupported database: $DB" >&2; exit 1 ;;
esac

S="${PROJECT:-/path/to/project}"
DB_ROOT="${DB_ROOT:-/path/to/databases}"
F=$S/filtrado_fungico_transcriptomas_nuevos
OUT=$S/kraken2/$DB; mkdir -p "$OUT"
NT="${THREADS:-64}"
for E in GG RC; do for G in Asc FA Gra; do
  N=${E}_${G}
  kraken2 --db "$DB_ROOT/kraken2/$DB" --threads "$NT" --use-names \
    --report "$OUT/${N}.report.txt" --output "$OUT/${N}.out.txt" \
    "$F/${E}_${G}_final.mrna" > "$OUT/${N}.resumen.txt" 2>&1
  gzip -f "$OUT/${N}.out.txt"
  echo "LISTO $N"; tail -3 "$OUT/${N}.resumen.txt"
done; done
echo "KRAKEN2_OK $DB $(date -Is)"
