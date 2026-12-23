# Removal of residual fungal sequences

This directory documents the identification and removal of potentially fungal-derived sequences from EvidentialGene-curated peanut transcriptomes generated using both the read-classification-based (RC) and genome-guided (GG) reconstruction strategies.

## Fungal reference genome

The chromosome-level genome assembly of *Thecaphora frezzii* (ASM5490747v1; GCA_054907475.1) was used as the fungal reference.

## Transcript alignment

EvidentialGene-curated transcriptomes were aligned against the fungal reference genome using Subread v2.0.6.

## Transcript filtering

SAM alignment records were examined using a bitwise FLAG criterion to identify mapped transcripts.

Transcripts with at least one reported alignment were classified as potentially fungal-derived. Unique transcript identifiers were extracted and used to exclude the corresponding sequences from the EvidentialGene-curated FASTA files.

The resulting filtered transcript sets constitute the six final peanut transcriptomes.

## Scripts

The scripts provide a generalized implementation of the fungal filtering procedure for both reconstruction strategies.

- `subread_buildindex.sh` — builds the fungal reference genome index.
- `subread_alignment.sh` — aligns curated transcriptomes against the fungal reference genome.
- `02_extract_transcript_ids.py` — extracts unique mapped transcript identifiers and summarizes alignment quality.
- `03_filter_fasta_by_ids.py` — removes sequences corresponding to the exclusion list.
