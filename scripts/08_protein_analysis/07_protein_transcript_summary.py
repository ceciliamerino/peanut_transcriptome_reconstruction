#!/usr/bin/env python3
"""Summarize final transcript and protein counts for the six peanut assemblies.

Usage: python 07_protein_transcript_summary.py manifest.tsv summary.tsv
Manifest header (tab-separated): Genotype Strategy Transcriptome Predicted_proteins Unique_proteins
Paths may be absolute or relative to the manifest. Genotype: Gra, FA, Asc; Strategy: RC, GG.
All three FASTA files must come from the same final assembly. Plain or gzip FASTA supported.
"""
import argparse
import csv
import gzip
from pathlib import Path

GROUPS = [(g, s) for g in ('Gra', 'FA', 'Asc') for s in ('RC', 'GG')]
INPUT_FIELDS = ('Genotype', 'Strategy', 'Transcriptome', 'Predicted_proteins', 'Unique_proteins')
OUTPUT_FIELDS = ('Genotype', 'Strategy', 'N_transcripts', 'N_predicted_proteins',
                 'N_unique_proteins', 'N_duplicate_protein_records_removed',
                 'Predicted_proteins_per_100_transcripts', 'Unique_proteins_per_100_transcripts',
                 'Duplicate_protein_records_pct')


def fasta_records(path):
    """Yield identifier and full sequence; validate FASTA identifiers and nonempty records."""
    seen = set()
    name = None
    chunks = []
    opener = gzip.open if path.suffix.lower() == '.gz' else open
    with opener(path, 'rt', encoding='utf-8') as handle:
        for line_no, line in enumerate(handle, 1):
            line = line.strip()
            if not line:
                continue
            if line.startswith('>'):
                if name is not None:
                    if not chunks:
                        raise ValueError(f'{path}: empty sequence {name}')
                    yield name, ''.join(chunks)
                fields = line[1:].split()
                if not fields or fields[0] in seen:
                    raise ValueError(f'{path}:{line_no}: empty or duplicate FASTA identifier')
                name = fields[0]
                seen.add(name)
                chunks = []
            else:
                if name is None:
                    raise ValueError(f'{path}:{line_no}: sequence before FASTA header')
                chunks.append(''.join(line.split()))
        if name is not None:
            if not chunks:
                raise ValueError(f'{path}: empty sequence {name}')
            yield name, ''.join(chunks)


def summarize(key, paths):
    transcripts, predicted, unique = paths
    nt = sum(1 for _ in fasta_records(transcripts))
    if nt == 0:
        raise ValueError(f'{key}: empty final transcriptome')
    # Preserve the sequence exactly, including case and terminal stop symbols,
    # to match sequence-based deduplication with the original SeqKit command.
    pred = dict(fasta_records(predicted))
    uniq = dict(fasta_records(unique))
    np, nu = len(pred), len(uniq)
    if np > nt:
        raise ValueError(f'{key}: more predicted proteins than transcripts; check --single_best_only and input pairing')
    if any(pred.get(name) != seq for name, seq in uniq.items()):
        raise ValueError(f'{key}: unique FASTA contains records not identical to predicted FASTA records')
    if len(set(uniq.values())) != nu or set(pred.values()) != set(uniq.values()):
        raise ValueError(f'{key}: unique FASTA is not a complete exact-sequence deduplication of predicted proteins')
    return dict(zip(OUTPUT_FIELDS, (*key, nt, np, nu, np - nu,
                                     f'{100*np/nt:.4f}', f'{100*nu/nt:.4f}',
                                     f'{100*(np-nu)/np:.4f}' if np else 'NA')))


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument('manifest', type=Path)
    p.add_argument('output', type=Path)
    a = p.parse_args()
    entries = {}
    all_paths = set()
    with a.manifest.open(newline='', encoding='utf-8-sig') as handle:
        reader = csv.DictReader(handle, delimiter='\t')
        if reader.fieldnames is None or not set(INPUT_FIELDS).issubset(reader.fieldnames):
            p.error('Manifest must include these columns: ' + ', '.join(INPUT_FIELDS))
        for row in reader:
            key = (row['Genotype'].strip(), row['Strategy'].strip())
            if key not in GROUPS or key in entries:
                p.error(f'Unexpected or duplicated group: {key}')
            if any(not row[f] or not row[f].strip() for f in INPUT_FIELDS[2:]):
                p.error(f'Missing FASTA path for {key}')
            paths = tuple((a.manifest.parent / row[f].strip()).resolve() for f in INPUT_FIELDS[2:])
            if len(set(paths)) != 3 or any(path in all_paths for path in paths):
                p.error(f'Reused FASTA path in {key}; provide distinct files for each group and stage')
            all_paths.update(paths)
            entries[key] = paths
    if set(entries) != set(GROUPS):
        p.error(f'Missing groups: {sorted(set(GROUPS) - set(entries))}')
    if a.output.resolve() in all_paths | {a.manifest.resolve()} or a.output.exists():
        p.error('Choose a new output filename, different from all inputs')
    rows = [summarize(key, entries[key]) for key in GROUPS]
    a.output.parent.mkdir(parents=True, exist_ok=True)
    with a.output.open('x', newline='', encoding='utf-8') as handle:
        writer = csv.DictWriter(handle, fieldnames=OUTPUT_FIELDS, delimiter='\t')
        writer.writeheader()
        writer.writerows(rows)
    print(f'Output: {a.output}')
    print('Protein/transcript ratios are descriptive; unique proteins are not gene counts.')


if __name__ == '__main__':
    main()
