#!/usr/bin/env python3
"""Derive normalized A/B ratios and the PlusPF classification/gene overlap.

This script implements the calculations documented in the revised Methods
and December analysis log; it is not an archived copy of the original commands.
Run after scripts 17, 20 and 25.
"""
import argparse
import csv
import gzip
from pathlib import Path


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--project", required=True, type=Path)
    args = parser.parse_args()
    project = args.project
    output = project / "revision_cecilia"
    output.mkdir(parents=True, exist_ok=True)

    # Denominators: annotated genes on chromosomes 01–10 and 11–20.
    with (output / "subgenomas_A_B.tsv").open() as src, \
            (output / "subgenome_ratios.tsv").open("w", newline="") as dst:
        reader = csv.DictReader(src, delimiter="\t")
        writer = csv.writer(dst, delimiter="\t")
        writer.writerow(["Dataset", "A", "B", "Scaffolds", "A_over_B",
                         "A_fraction", "B_fraction", "Normalized_A_over_B"])
        for row in reader:
            a, b = int(row["subgenoma_A"]), int(row["subgenoma_B"])
            af, bf = a / 31478, b / 34877
            writer.writerow([row["conjunto"], a, b, row["scaffolds"],
                             a / b if b else "NA", af, bf,
                             af / bf if bf else "NA"])

    # A transcript is represented in the annotation if it appears in the
    # transcript-to-gene table (at least one gene satisfying the overlap rule).
    with (output / "kraken_pluspf_gene_overlap.tsv").open("w", newline="") as dst:
        writer = csv.writer(dst, delimiter="\t")
        writer.writerow(["Dataset", "Classified_transcripts",
                         "Classified_with_gene_overlap", "Percent_with_gene_overlap"])
        for strategy in ("GG", "RC"):
            for genotype in ("Asc", "FA", "Gra"):
                dataset = f"{strategy}_{genotype}"
                mapped = project / "mapeo_genes" / f"{dataset}.transcripto_gen.tsv"
                with mapped.open() as handle:
                    gene_ids = {line.split("\t")[0] for line in handle if line.strip()}
                classified = set()
                path = project / "kraken2" / "pluspf_20261022" / f"{dataset}.out.txt.gz"
                with gzip.open(path, "rt") as handle:
                    for line in handle:
                        fields = line.rstrip("\n").split("\t")
                        if fields[0] == "C":
                            classified.add(fields[1])
                overlap = len(classified & gene_ids)
                writer.writerow([dataset, len(classified), overlap,
                                 100 * overlap / len(classified) if classified else "NA"])


if __name__ == "__main__":
    main()
