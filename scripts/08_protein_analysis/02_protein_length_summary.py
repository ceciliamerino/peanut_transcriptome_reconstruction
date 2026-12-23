#!/usr/bin/env python3

# Summary of predicted protein sequences and protein lengths.

from pathlib import Path
import csv
import numpy as np

PROJECT = Path("/path/to/project")
TRANSCRIPTS = PROJECT / "filtrado_fungico_transcriptomas_nuevos"
PROTEINS = PROJECT / "transdecoder"
OUT = PROJECT / "protein_analysis"


def count_fasta(path):
    with open(path) as handle:
        return sum(line.startswith(">") for line in handle)


def protein_lengths(path):
    lengths = []
    sequence = []

    def add_length():
        seq = "".join(sequence)
        if seq.endswith("*"):
            seq = seq[:-1]
        lengths.append(len(seq))

    with open(path) as handle:
        for line in handle:
            line = line.strip()
            if line.startswith(">"):
                if sequence:
                    add_length()
                sequence = []
            else:
                sequence.append(line)

        if sequence:
            add_length()

    return lengths


with open(OUT / "protein_length_summary.tsv", "w") as handle:
    writer = csv.writer(handle, delimiter="\t")

    writer.writerow([
        "Dataset", "Transcripts", "Predicted_proteins",
        "Unique_proteins", "Median_aa", "P99_aa", "Maximum_aa",
        "Predicted_to_transcripts_ratio",
        "Unique_to_transcripts_ratio",
        "Removed_duplicates_percent"
    ])

    for E in ("GG", "RC"):
        for G in ("Asc", "FA", "Gra"):

            N = f"{E}_{G}"

            nt = count_fasta(TRANSCRIPTS / f"{N}_final.mrna")
            npred = count_fasta(
                PROTEINS / N / f"{N}_final.mrna.transdecoder.pep"
            )

            lengths = protein_lengths(OUT / f"{N}.unique.pep")
            nu = len(lengths)

            writer.writerow([
                N, nt, npred, nu,
                np.median(lengths),
                np.percentile(lengths, 99),
                max(lengths),
                npred / nt,
                nu / nt,
                100 * (npred - nu) / npred
            ])

