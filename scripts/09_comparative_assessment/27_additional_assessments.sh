#!/usr/bin/env bash
# Adapted from the executed December 2026 script. Set PROJECT and DB_ROOT
# to the actual project and database directories; activate the required tools.
# Pasos de los README de Para_analisis_revisores que quedaron sin hacer.
#   gmap        A4 y A5: realinea con GMAP (2 caminos, PSL) para registrar
#               identidad, cobertura y alineamientos multiples, y detectar
#               transcriptos ambiguos entre homeologos.
#   homeologos  A5: pares homeologos A-B de Tifrunner (mejor hit reciproco de
#               proteinas con DIAMOND + sintenia de cromosomas chrN <-> chrN+10)
#               y clasificacion de cada par en los seis transcriptomas.
#   backlib     A3: back-mapping por biblioteca (2 M pares por biblioteca, de los
#               bins de mani de BBSplit) y fraccion de alineamientos ambiguos.
#   ambiguos    A3: fraccion ambigua del back-mapping por genotipo ya corrido.
# Usage: bash 27_additional_assessments.sh {gmap|homeologos|backlib|ambiguos}
set -eo pipefail
PASO="${1:?falta el paso: gmap | homeologos | backlib | ambiguos}"
S="${PROJECT:-/path/to/project}"
DB_ROOT="${DB_ROOT:-/path/to/databases}"
F=$S/filtrado_fungico_transcriptomas_nuevos
M=$S/mapeo_genes
O=$S/revision_cecilia/pendientes; mkdir -p "$O"
NT="${THREADS:-64}"

case "$PASO" in
# ---------------------------------------------------------------------------
gmap)

  for E in GG RC; do for G in Asc FA Gra; do
    N=${E}_${G}
    [ -s "$O/$N.psl" ] || gmap -D "$DB_ROOT/gmapdb" -d Tifrunner_gnm2 -f psl -n 2 -t "$NT" \
        "$F/${N}_final.mrna" > "$O/$N.psl" 2> "$O/$N.gmap_psl.log"
  done; done
  # identidad = matches/(matches+mismatches); cobertura = bases alineadas/qSize
  # ambiguo_homeologo: 2.o camino con >=98 % de las coincidencias del 1.o y en
  # el cromosoma homeologo (chrN <-> chrN+10)
  python3 - "$O" <<'PY'
import sys, glob, os, re, collections, statistics as st
O = sys.argv[1]
def num(c):
    m = re.search(r'chr(\d+)$', c); return int(m.group(1)) if m else None
rows = ['conjunto\talineados\tidentidad_mediana\tcobertura_mediana\tcobertura>=0.9\tcon_2_caminos\tambiguos_homeologos']
for p in sorted(glob.glob(f'{O}/*_*.psl')):
    n = os.path.basename(p)[:-4]
    al = collections.defaultdict(list)
    for ln in open(p):
        f = ln.rstrip('\n').split('\t')
        if len(f) < 21 or not f[0].isdigit(): continue
        ma, mm, qs = int(f[0]), int(f[1]), int(f[10])
        al[f[9]].append((ma, mm, qs, f[13]))
    ide, cov, dos, amb = [], [], 0, 0
    with open(f'{O}/{n}.alineamientos.tsv', 'w') as o:
        o.write('transcripto\tcamino\tcromosoma\tidentidad\tcobertura\n')
        for t, v in al.items():
            v.sort(key=lambda x: -x[0])
            for i, (ma, mm, qs, c) in enumerate(v[:2], 1):
                o.write(f'{t}\t{i}\t{c}\t{ma/(ma+mm):.4f}\t{(ma+mm)/qs:.4f}\n')
            ma, mm, qs, c = v[0]
            ide.append(ma/(ma+mm)); cov.append((ma+mm)/qs)
            if len(v) > 1:
                dos += 1
                a, b = num(v[0][3]), num(v[1][3])
                if a and b and abs(a-b) == 10 and v[1][0] >= 0.98*v[0][0]: amb += 1
    rows.append(f'{n}\t{len(al)}\t{st.median(ide):.4f}\t{st.median(cov):.4f}\t{sum(c>=0.9 for c in cov)}\t{dos}\t{amb}')
open(f'{O}/A4_identidad_cobertura_multiples.tsv', 'w').write('\n'.join(rows) + '\n')
print('\n'.join(rows))
PY
  ;;
# ---------------------------------------------------------------------------
homeologos)

  P=$DB_ROOT/genomes/arachis/arahy.Tifrunner.gnm2.ann1.4K0L.protein_primary.faa.gz
  [ -s "$P" ] || { echo "Provide the TifRunner primary protein FASTA at $P"; exit 1; }
  cd "$O"
  # separar proteinas por subgenoma segun el cromosoma del gen (genes.bed del A4)
  python3 - "$P" "$M/genes.bed" <<'PY'
import sys, gzip, re
chrom = {l.split('\t')[3]: l.split('\t')[0] for l in open(sys.argv[2])}
out = {'A': open('prot_A.faa', 'w'), 'B': open('prot_B.faa', 'w')}
keep = None
for ln in gzip.open(sys.argv[1], 'rt'):
    if ln.startswith('>'):
        pid = ln[1:].split()[0]; gene = pid.rsplit('.', 1)[0]
        m = re.search(r'chr(\d+)$', chrom.get(gene, ''))
        keep = None if not m else ('A' if int(m.group(1)) <= 10 else 'B')
        if keep: out[keep].write(f'>{gene}\n')
    elif keep: out[keep].write(ln)
PY
  diamond makedb --in prot_A.faa -d prot_A -p "$NT" --quiet
  diamond makedb --in prot_B.faa -d prot_B -p "$NT" --quiet
  diamond blastp -q prot_A.faa -d prot_B --max-target-seqs 1 --evalue 1e-10 --more-sensitive -p "$NT" \
    --outfmt 6 qseqid sseqid pident length qlen slen evalue bitscore -o A_vs_B.tsv --quiet
  diamond blastp -q prot_B.faa -d prot_A --max-target-seqs 1 --evalue 1e-10 --more-sensitive -p "$NT" \
    --outfmt 6 qseqid sseqid pident length qlen slen evalue bitscore -o B_vs_A.tsv --quiet
  python3 - "$M" <<'PY'
import sys, re, collections
M = sys.argv[1]
chrom = {l.split('\t')[3]: l.split('\t')[0] for l in open(f'{M}/genes.bed')}
def best(f):
    d = {}
    for l in open(f):
        q, s, pid, ln, ql, sl, ev, bs = l.rstrip('\n').split('\t')
        if q not in d or float(bs) > d[q][1]: d[q] = (s, float(bs), float(pid))
    return d
ab, ba = best('A_vs_B.tsv'), best('B_vs_A.tsv')
n = lambda g: int(re.search(r'chr(\d+)$', chrom[g]).group(1))
pares = []
for a, (b, bs, pid) in ab.items():
    if ba.get(b, (None,))[0] == a and n(b) == n(a) + 10:   # MHR + sintenia de cromosoma
        pares.append((a, b, pid))
with open('pares_homeologos_Tifrunner.tsv', 'w') as o:
    o.write('gen_A\tcrom_A\tgen_B\tcrom_B\tidentidad_proteica\n')
    for a, b, pid in pares: o.write(f'{a}\t{chrom[a]}\t{b}\t{chrom[b]}\t{pid}\n')
rbh_total = sum(1 for a,(b,_,_) in ab.items() if ba.get(b,(None,))[0]==a)
res = [f'# pares: {len(pares)} (MHR totales {rbh_total}; se exige chrN<->chrN+10)',
       'conjunto\tambos\tsolo_A\tsolo_B\tninguno\tpct_ambos']
for E in ('GG','RC'):
    for G in ('Asc','FA','Gra'):
        g = {l.split('\t')[1] for l in open(f'{M}/{E}_{G}.transcripto_gen.tsv')}
        c = collections.Counter(('ambos' if a in g and b in g else 'solo_A' if a in g else 'solo_B' if b in g else 'ninguno') for a,b,_ in pares)
        res.append(f"{E}_{G}\t{c['ambos']}\t{c['solo_A']}\t{c['solo_B']}\t{c['ninguno']}\t{100*c['ambos']/len(pares):.1f}")
open('A5_pares_homeologos_por_transcriptoma.tsv','w').write('\n'.join(res)+'\n')
print('\n'.join(res))
PY
  ;;
# ---------------------------------------------------------------------------
backlib)

  D=$O/backmapping_por_biblioteca; mkdir -p "$D"; cd "$D"
  IN=$S/bbsplit_out_new
  echo -e "biblioteca\testrategia\tpct_lecturas_alineadas\tpct_pares_apareados\tpct_ambiguas" > resumen.tsv
  for R1 in $IN/o.*_tifrunner_1.fq.gz; do
    L=$(basename "$R1" _tifrunner_1.fq.gz); L=${L#o.}
    G=$(cut -d_ -f2 <<< "$L")
    if [ ! -s "${L}_sub_1.fq.gz" ]; then
      cat $IN/o.${L}_{tifrunner,shitouqi,fuhuasheng,bailey}_1.fq.gz > t1.fq.gz
      cat $IN/o.${L}_{tifrunner,shitouqi,fuhuasheng,bailey}_2.fq.gz > t2.fq.gz
      reformat.sh -Xmx60g in1=t1.fq.gz in2=t2.fq.gz out1=${L}_sub_1.fq.gz out2=${L}_sub_2.fq.gz \
        samplereadstarget=2000000 sampleseed=42 2> /dev/null
      rm -f t1.fq.gz t2.fq.gz
    fi
    for E in GG RC; do
      # indice en disco, construido una sola vez por transcriptoma
      [ -d "idx_${E}_${G}/ref" ] || bbmap.sh -Xmx170g threads="$NT" ref="$F/${E}_${G}_final.mrna" \
        path="idx_${E}_${G}" 2> "idx_${E}_${G}.log"
      [ -s "${L}_$E.stats.txt" ] || bbmap.sh -Xmx170g threads="$NT" path="idx_${E}_${G}" \
        in1=${L}_sub_1.fq.gz in2=${L}_sub_2.fq.gz statsfile=${L}_$E.stats.txt 2> ${L}_$E.log
      awk -v l="$L" -v e="$E" -F'\t' '
        /^mated pairs:/ {gsub(/[% ]/,"",$2); mp=$2}
        /^mapped:/ && !m {gsub(/[% ]/,"",$2); ma=$2; m=1}
        /^ambiguous:/ && !a {gsub(/[% ]/,"",$2); am=$2; a=1}
        END {print l"\t"e"\t"ma"\t"mp"\t"am}' ${L}_$E.stats.txt >> resumen.tsv
    done
  done
  cat resumen.tsv
  ;;
# ---------------------------------------------------------------------------
ambiguos)
  for f in $S/backmapping/*.stats.txt; do
    echo "== $(basename $f .stats.txt)"; grep -E '^(mapped|ambiguous|mated pairs):' "$f" | head -6
  done | tee "$O/A3_ambiguos_backmapping_genotipo.txt"
  ;;
*) echo "paso desconocido: $PASO"; exit 1 ;;
esac
echo "PASO_OK $PASO $(date -Is)"
