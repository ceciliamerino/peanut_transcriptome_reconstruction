
#!/usr/bin/env python3

# Generate supplementary assembly statistics and BUSCO tables (S2 and S3).
#
# Usage:
# python3 generate_supplementary_tables.py output_directory

import csv
import glob
import re
import sys
from pathlib import Path
from decimal import Decimal, ROUND_HALF_UP

S = "/path/to/project"
O = Path(sys.argv[1])

O.mkdir(parents=True, exist_ok=True)

GEN = {
    "Asc": "Ascasubi",
    "FA": "FAVar-2",
    "Gra": "Granoleico"
}

ROT = {
    "Trinity": "Trinity",
    "rnaSPAdes": "rnaSPAdes",
    "final": "Final transcriptome"
}


def q(x, n):
    return str(
        Decimal(x).quantize(
            Decimal(1).scaleb(-n),
            ROUND_HALF_UP
        )
    )


with open(f"{S}/assembly_stats/assembly_stats_15.tsv") as f:
    st = {
        r["conjunto"]: r
        for r in csv.DictReader(f, delimiter="\t")
    }

assert len(st) == 15

with open(f"{S}/genemarkst/predicted_genes.tsv") as f:
    gm = {
        r["conjunto"]: r
        for r in csv.DictReader(f, delimiter="\t")
    }


def busco(n):

    f, = glob.glob(f"{S}/busco_out/{n}/short_summary*.txt")

    with open(f) as handle:
        t = handle.read()

    assert "BUSCO version is: 5.7.1" in t
    assert "fabales_odb10" in t

    def g(pattern):
        return int(re.search(r"(\d+)\s+" + pattern, t).group(1))

    b = dict(
        C=g("Complete BUSCOs"),
        S=g("Complete and single"),
        D=g("Complete and dup"),
        F=g("Fragmented"),
        M=g("Missing"),
        n=g("Total BUSCO")
    )

    assert b["n"] == 5366
    assert b["C"] + b["F"] + b["M"] == 5366
    assert b["S"] + b["D"] == b["C"]

    return b


def pc(v):
    return q(Decimal(v) * 100 / 5366, 2)


def k(v):
    return q(Decimal(v) / 1000, 3)


def m(v):
    return q(Decimal(v) / 10**6, 3)


def p(v):
    return q(Decimal(v) * 100, 2)


# Convert BBTools N/L labels to conventional N50/L50 definitions.

FIL = [
    ("Scaffolds", "n_scaffolds", str),
    ("Contigs", "n_contigs", str),
    ("Total scaffold length (Mb)", "scaf_bp", m),
    ("Total contig length (Mb)", "contig_bp", m),
    ("Gaps (%)", "gap_pct", str),
    ("Scaffold N50 (kb)", "scaf_L50", k),
    ("Scaffold L50", "scaf_N50", str),
    ("Contig N50 (kb)", "ctg_L50", k),
    ("Contig L50", "ctg_N50", str),
    ("Scaffold N90 (bp)", "scaf_L90", str),
    ("Scaffold L90", "scaf_N90", str),
    ("Contig N90 (bp)", "ctg_L90", str),
    ("Contig L90", "ctg_N90", str),
    ("Max scaffold length (kb)", "scaf_max", k),
    ("Max contig length (kb)", "ctg_max", k),
    ("GC Content (%)", "gc_avg", p),
    ("GC Content SD (%)", "gc_std", p)
]

BF = [
    ("Complete BUSCOs (%)", "C"),
    ("Single-copy BUSCOs (%)", "S"),
    ("Duplicated BUSCOs (%)", "D"),
    ("Fragmented BUSCOs (%)", "F"),
    ("Missing BUSCOs (%)", "M")
]

all_results = []

for t, e, sets in (
    ("S2", "RC", ("Trinity", "rnaSPAdes", "final")),
    ("S3", "GG", ("Trinity", "final"))
):

    c = [(a, s) for a in GEN for s in sets]
    B = {}

    for a, s in c:

        label = f"{e}_{a}" if s == "final" else f"{e}_{s}_{a}"

        B[a, s] = busco(label)

        assert (
            gm[f"{e}_{s}_{a}"]["transcriptos"]
            == st[f"{e}_{s}_{a}"]["n_scaffolds"]
        )

        all_results.append((e, ROT[s], GEN[a], B[a, s]))

    with open(O / f"{t}_estadisticas_y_BUSCO.csv", "w", newline="") as f:

        w = csv.writer(f)

        w.writerow(
            ["Statistic"] + [f"{GEN[a]} - {ROT[s]}" for a, s in c]
        )

        for name, column, fn in FIL:
            w.writerow(
                [name] + [fn(st[f"{e}_{s}_{a}"][column]) for a, s in c]
            )

        w.writerow(
            ["Predicted genes (GeneMarkS-T)"]
            + [gm[f"{e}_{s}_{a}"]["genes_predichos"] for a, s in c]
        )

        for name, x in BF:
            w.writerow([name] + [pc(B[a, s][x]) for a, s in c])


H = [
    "completos_pct", "unicos_pct", "duplicados_pct",
    "fragmentados_pct", "ausentes_pct",
    "completos", "unicos", "duplicados",
    "fragmentados", "ausentes", "n_buscos"
]


def row(b):
    return (
        [pc(b[x]) for x in "CSDFM"]
        + [b[x] for x in "CSDFM"]
        + [b["n"]]
    )


with open(O / "BUSCO_quince_conjuntos.csv", "w", newline="") as f:

    w = csv.writer(f)
    w.writerow(["estrategia", "conjunto", "genotipo"] + H)

    for e, s, g, b in all_results:
        w.writerow([e, s, g] + row(b))

print("TABLES_OK")
