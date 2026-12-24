#!/usr/bin/env python3

# Remove potentially fungal-derived transcripts from
# EvidentialGene-curated transcriptome FASTA files.
#
# Usage:
# python3 03_filter_fasta_by_ids.py input.fasta ids.txt output.fasta

import sys

fasta, ids, output = sys.argv[1:4]

with open(ids) as f:
    excluded = {line.strip() for line in f if line.strip()}

n_in = 0
n_out = 0
write_sequence = False

with open(fasta) as f, open(output, "w") as out:

    for line in f:

        if line.startswith(">"):

            n_in += 1

            tid = line[1:].split()[0]
            write_sequence = tid not in excluded

            if write_sequence:
                n_out += 1

        if write_sequence:
            out.write(line)

print(
    f"{output}\tinput={n_in}"
    f"\tremoved={n_in - n_out}"
    f"\tfinal={n_out}"
)
