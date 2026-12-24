#!/usr/bin/env python3
# Adapted from the executed December 21, 2026 script.
# Sample SD across libraries is additionally reported for manuscript summaries.
# Tabla final de registros primarios de GSNAP -N 1 por biblioteca (36), .
# Primarios: samtools 1.18 flagstat (script 31), verificados contra samtools view -c.
# Lecturas de entrada: FASTQ normalizados (script 32). Primarios extra = primarios - lecturas.
# pct_lecturas_cota_inferior supone que todo primario extra es un registro mapeado de una
# lectura ya contada: (primarios_mapeados - extra) / lecturas.
import csv,glob,os,statistics as st
O=os.path.join(os.environ.get('PROJECT', '/path/to/project'), 'revision_cecilia', 'flagstat_primarios')
L={r['biblioteca']:r for r in csv.DictReader(open(f'{O}/lecturas_entrada_gsnap.tsv'),delimiter='\t')}
R=[]
for f in sorted(glob.glob(f'{O}/*.flagstat_1.18.tsv')):
    n=os.path.basename(f).split('.')[0]; v={}
    for l in open(f): a=l.rstrip('\n').split('\t'); v[a[2]]=a[0]
    p,pm=int(v['primary']),int(v['primary mapped'])
    cp,cpm=[int(x) for x in open(f'{O}/{n}.control_view.tsv').read().split()[1:]]
    assert (p,pm)==(cp,cpm)
    lec=int(L[n]['lecturas_R1'])+int(L[n]['lecturas_R2']); ex=p-lec; assert ex>=0
    R.append(dict(biblioteca=n,genotipo=n.split('_')[1],lecturas_entrada=lec,primarios=p,primarios_mapeados=pm,primarios_no_mapeados=p-pm,
      pct_primarios_mapeados=round(100*pm/p,4),primarios_extra=ex,pct_lecturas_cota_inferior=round(100*(pm-ex)/lec,4)))
assert len(R)==36
with open(f'{O}/tabla_primarios_gsnap_N1_36_bibliotecas.csv','w',newline='') as f:
    w=csv.DictWriter(f,fieldnames=list(R[0])); w.writeheader(); w.writerows(R)
P=sum(r['primarios'] for r in R); M=sum(r['primarios_mapeados'] for r in R); Lt=sum(r['lecturas_entrada'] for r in R); E=sum(r['primarios_extra'] for r in R)
res=[('bibliotecas',36),('media_pct_primarios_mapeados',round(st.mean(r['pct_primarios_mapeados'] for r in R),4)),
 ('sd_pct_primarios_mapeados',round(st.stdev(r['pct_primarios_mapeados'] for r in R),4)),
 ('mediana',round(st.median(r['pct_primarios_mapeados'] for r in R),4)),('min',min(r['pct_primarios_mapeados'] for r in R)),('max',max(r['pct_primarios_mapeados'] for r in R)),
 ('total_primarios',P),('total_primarios_mapeados',M),('pct_total',round(100*M/P,4)),('total_lecturas_entrada',Lt),('total_primarios_extra',E),
 ('pct_extra_sobre_lecturas',round(100*E/Lt,4)),('media_pct_cota_inferior',round(st.mean(r['pct_lecturas_cota_inferior'] for r in R),4)),('pct_total_cota_inferior',round(100*(M-E)/Lt,4))]
for g in ('Asc','FA','Gra'):
    q=[r for r in R if r['genotipo']==g]
    res+= [(f'media_{g}',round(st.mean(r['pct_primarios_mapeados'] for r in q),4)),(f'sd_{g}',round(st.stdev(r['pct_primarios_mapeados'] for r in q),4)),(f'total_{g}',round(100*sum(r['primarios_mapeados'] for r in q)/sum(r['primarios'] for r in q),4))]
with open(f'{O}/resumen_primarios_gsnap_N1.tsv','w') as f:
    for k,v in res: f.write(f'{k}\t{v}\n')
for k,v in res: print(k,v)
