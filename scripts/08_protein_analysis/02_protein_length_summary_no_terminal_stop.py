#!/usr/bin/env python3
"""Summarize unique protein lengths, excluding a single terminal stop symbol.

Run from the directory containing the six genotype/strategy directories:
  python 02_protein_length_summary_no_terminal_stop.py \
    --manifest protein_manifest.tsv \
    --original protein_length_summary.tsv \
    --output protein_length_summary_no_terminal_stop.tsv

The original, uncorrected statistics are reproduced before corrected values
are written. FASTA records and internal stop symbols are not removed.
Requires NumPy.
"""

import argparse
import csv
from pathlib import Path
import numpy as np

FIELDS = ["Cultivar", "Assembly_method", "N", "Median_aa", "P99_aa", "Max_aa"]
GROUPS = {(g, s) for g in ("Gra", "FA", "Asc") for s in ("RC", "GG")}


def fasta_sequences(path):
    """Read multiline FASTA records without changing the sequences."""
    chunks = None
    with path.open(encoding="utf-8") as handle:
        for line in handle:
            if line.startswith(">"):
                if chunks is not None:
                    yield "".join(chunks)
                chunks = []
            elif line.strip():
                if chunks is None:
                    raise ValueError(f"Missing FASTA header: {path}")
                chunks.append("".join(line.split()))
        if chunks is not None:
            yield "".join(chunks)


def statistics(lengths):
    arr = np.asarray(lengths, dtype=int)
    if arr.size == 0:
        raise ValueError("Empty FASTA file")
    return {
        "N": int(arr.size),
        "Median_aa": round(float(np.median(arr)), 1),
        "P99_aa": round(float(np.percentile(arr, 99)), 1),
        "Max_aa": int(arr.max()),
    }


def summarize(path):
    raw, corrected = [], []
    terminal = internal = 0
    for seq in fasta_sequences(path):
        if not seq:
            raise ValueError(f"Empty protein sequence in {path}")
        raw.append(len(seq))
        if seq.endswith("*"):
            terminal += 1
            seq = seq[:-1]
        if not seq:
            raise ValueError(f"Zero-length protein after stop removal in {path}")
        internal += int("*" in seq)
        corrected.append(len(seq))
    return statistics(raw), statistics(corrected), terminal, internal


def load_tsv(path):
    with path.open(newline="", encoding="utf-8-sig") as handle:
        return list(csv.DictReader(handle, delimiter="\t"))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--manifest", required=True, type=Path)
    parser.add_argument("--original", required=True, type=Path,
                        help="Original protein_length_summary.tsv for validation")
    parser.add_argument("--root", type=Path, default=Path("."),
                        help="Parent directory of the six protein FASTA directories")
    parser.add_argument("--output", required=True, type=Path)
    args = parser.parse_args()

    audit_path = args.output.with_name(args.output.stem + "_validation.tsv")
    if args.output.exists() or audit_path.exists():
        parser.error("Output or validation file already exists; use a new output name.")

    entries = load_tsv(args.manifest)
    original = load_tsv(args.original)
    keys = [(r["Genotype"], r["Strategy"]) for r in entries]
    old_keys = [(r["Cultivar"], r["Assembly_method"]) for r in original]
    if len(keys) != 6 or set(keys) != GROUPS or len(old_keys) != 6 or set(old_keys) != GROUPS:
        parser.error("Expected exactly the six Gra/FA/Asc RC/GG groups in both TSV files.")
    paths = [(args.root / r["Unique_proteins"]) for r in entries]
    missing = [str(p) for p in paths if not p.is_file()]
    if missing:
        parser.error("Missing protein FASTA files:\n" + "\n".join(missing))

    previous = dict(zip(old_keys, original))
    rows, audit = [], []
    for (genotype, strategy), path in zip(keys, paths):
        raw, new, terminal, internal = summarize(path)
        expected = {k: float(previous[(genotype, strategy)][k]) for k in FIELDS[2:]}
        if raw != expected:
            raise ValueError(f"{genotype} {strategy}: original statistics do not match.\n"
                             f"Expected: {expected}\nObserved: {raw}\n"
                             "No corrected table written. Check the input FASTA.")
        row = {"Cultivar": genotype, "Assembly_method": strategy}
        rows.append({**row, **new})
        audit.append({
            **row, "N": new["N"], "Terminal_stop_records": terminal,
            "Internal_stop_records": internal, "Original_stats_match": "yes",
            **{f"Original_{k}": raw[k] for k in FIELDS[3:]},
            **{f"Corrected_{k}": new[k] for k in FIELDS[3:]},
        })
        print(f"{genotype} {strategy}: N={new['N']:,}; terminal stops={terminal:,}; "
              f"internal stops={internal:,}; median={new['Median_aa']:.1f}; "
              f"P99={new['P99_aa']:.1f}; max={new['Max_aa']}; original stats match")

    args.output.parent.mkdir(parents=True, exist_ok=True)
    for path, data, fields in [
        (args.output, rows, FIELDS),
        (audit_path, audit, list(audit[0])),
    ]:
        with path.open("x", newline="", encoding="utf-8") as handle:
            writer = csv.DictWriter(handle, fieldnames=fields, delimiter="\t",
                                    lineterminator="\n")
            writer.writeheader()
            writer.writerows(data)
    print(f"Saved: {args.output}\nValidation: {audit_path}")


if __name__ == "__main__":
    main()
