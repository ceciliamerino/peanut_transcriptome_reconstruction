# Protein analysis

This directory documents the characterization of predicted proteins and protein homology support across the six final peanut transcriptomes.

## Predicted protein length distribution

Protein sequences predicted by TransDecoder were deduplicated by sequence identity using SeqKit v2.10.1 (`rmdup -s`).

The following metrics were calculated independently for each genotype and reconstruction strategy:

- Number of unique predicted protein sequences.
- Median protein length.
- 99th percentile (P99).
- Maximum protein length.

Terminal stop codon symbols were excluded from protein length calculations. No additional protein length threshold was applied.

Use `02_protein_length_summary.py` to generate the original, uncorrected summary required as input to `02_protein_length_summary_no_terminal_stop.py`. The latter generates the terminal-stop-corrected statistics reported in the revised manuscript.

Deduplication was performed exclusively for protein sequence characterization and did not modify the nucleotide transcriptomes.

## DIAMOND BLASTp alignment statistics

Homology support was characterized using the DIAMOND BLASTp results generated during candidate ORF analysis.

The following metrics were evaluated:

- Proportion of candidate ORFs with a reported hit.
- Bit score.
- Alignment length.
- Percentage identity.
- Query coverage.

Query coverage was calculated using inclusive query alignment coordinates, excluding the terminal stop codon symbol from the query length when present. The corrected calculation is implemented in `05_calculate_query_coverage.py`.

Alignment distributions were summarized using medians and first and third quartiles.

## Correlation analysis

Spearman's rank correlation coefficients were calculated between bit score and:

- Alignment length.
- Percentage identity.
- Query coverage.

All analyses were performed independently for each genotype and reconstruction strategy using custom Python scripts.

These metrics characterize the homology evidence associated with candidate coding regions and do not constitute an independent validation of transcriptome reconstruction quality.
