#!/usr/bin/env python3
"""Add per-alignment query coverage to the CSV produced by script 03.

Usage: python 05_calculate_query_coverage.py longest_orfs.pep diamond_output.csv diamond_with_qcov.csv
Uses the exact peptide FASTA submitted to DIAMOND; preserves all hit rows.
Coverage is based on the inclusive query-coordinate span, not alignment length.
"""
import argparse
import csv
from pathlib import Path
from tempfile import NamedTemporaryFile


def read_lengths(path):
    lengths = {}
    name = None
    parts = []

    def save():
        if name is not None:
            seq = ''.join(parts)
            if seq.endswith('*'):
                seq = seq[:-1]
            if name in lengths or not seq:
                raise ValueError(
                    f'Duplicate identifier or empty FASTA sequence: {name}'
                )
            lengths[name] = len(seq)

    with open(path, encoding='utf-8') as handle:
        for line in handle:
            line = line.strip()
            if not line:
                continue
            if line.startswith('>'):
                save()
                fields = line[1:].split()
                if not fields:
                    raise ValueError('Empty FASTA identifier')
                name = fields[0]
                parts = []
            else:
                if name is None:
                    raise ValueError('Sequence before FASTA header')
                parts.append(''.join(line.split()))

    save()
    if not lengths:
        raise ValueError('Empty query FASTA')
    return lengths


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument('fasta')
    p.add_argument('input_csv')
    p.add_argument('output_csv')
    a = p.parse_args()
    output = Path(a.output_csv)
    if output.resolve() in {Path(a.input_csv).resolve(), Path(a.fasta).resolve()}:
        p.error('Output must differ from inputs')
    if output.exists():
        p.error('Output already exists; choose a new filename')
    lengths = read_lengths(a.fasta)
    hits = set()
    rows = 0
    temp = None
    try:
        with open(a.input_csv, newline='', encoding='utf-8-sig') as src:
            reader = csv.DictReader(src)
            fields = reader.fieldnames or []
            required = {'query', 'q_start', 'q_end'}
            extra = ['query_length', 'query_coverage_pct']
            if not required.issubset(fields) or set(extra).intersection(fields):
                raise ValueError('Expected original script 03 CSV with query, q_start, q_end and no coverage columns')
            output.parent.mkdir(parents=True, exist_ok=True)
            with NamedTemporaryFile(mode='w', newline='', encoding='utf-8', dir=output.parent, delete=False) as dst:
                temp = Path(dst.name)
                writer = csv.DictWriter(dst, fieldnames=fields + extra)
                writer.writeheader()
                for line_no, row in enumerate(reader, start=2):
                    q = row['query']
                    if q not in lengths:
                        raise ValueError(f'CSV line {line_no}: query not found in FASTA: {q}')
                    n = lengths[q]
                    start, end = int(row['q_start']), int(row['q_end'])
                    if not (1 <= start <= n and 1 <= end <= n):
                        raise ValueError(f'CSV line {line_no}: query coordinates outside FASTA length for {q}')
                    row['query_length'] = n
                    row['query_coverage_pct'] = 100.0 * (abs(end - start) + 1) / n
                    writer.writerow(row)
                    hits.add(q)
                    rows += 1
        temp.replace(output)
    finally:
        if temp is not None and temp.exists():
            temp.unlink()
    print(f'Query sequences: {len(lengths):,}')
    print(f'Queries with reported hits: {len(hits):,}')
    print(f'Queries without reported hits: {len(lengths) - len(hits):,}')
    print(f'Alignment rows: {rows:,}')
    print(f'Queries with hits (%): {100 * len(hits) / len(lengths):.2f}')
    print(f'Output: {output}')


if __name__ == '__main__':
    main()
