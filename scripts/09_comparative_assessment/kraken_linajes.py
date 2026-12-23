#!/usr/bin/env python3
# Original Kraken2 lineage classification from the December 2026 revision.
import sys, gzip, re, collections
rep, out, conj, ids_out = sys.argv[1:5]
anc, stack = {}, []
for ln in open(rep):
    f = ln.rstrip('\n').split('\t')
    if len(f) < 6: continue
    tid, name = int(f[4]), f[5]
    depth = (len(name) - len(name.lstrip(' '))) // 2
    stack = stack[:depth] + [tid]
    anc[tid] = list(stack)
def cat(t):
    if t == 0: return 'no_clasificado'
    p = set(anc.get(t, [t]))
    if 33090 in p: return 'Viridiplantae'
    if 2 in p: return 'Bacteria'
    if 2157 in p: return 'Archaea'
    if 10239 in p: return 'Virus'
    if 4751 in p: return 'Fungi'
    if 9606 in p: return 'Homo_sapiens'
    if 33208 in p: return 'Metazoa_no_humano'
    if t in (1, 131567, 2759, 33154): return "nodo_superior_sin_resolver"
    if 2759 in p: return 'otros_eucariotas'
    return 'nodo_superior_sin_resolver'
cnt = collections.Counter()
with gzip.open(out, 'rt') as fh, open(ids_out, 'w') as o:
    for ln in fh:
        f = ln.split('\t')
        m = re.search(r'\(taxid (\d+)\)', f[2])
        t = int(m.group(1)) if m else int(f[2])
        c = cat(t); cnt[c] += 1
        if c not in ('Viridiplantae', 'no_clasificado'):
            o.write(f'{conj}\t{f[1]}\t{c}\t{f[2]}\t{f[3]}\n')
print(conj + '\t' + '\t'.join(f'{k}={v}' for k, v in sorted(cnt.items())) + f'\ttotal={sum(cnt.values())}')
