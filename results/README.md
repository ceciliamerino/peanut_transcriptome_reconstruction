# Results

This directory documents the results of the comparative evaluation of peanut transcriptome reconstruction strategies.

Two reconstruction strategies were evaluated independently for three *Arachis hypogaea* genotypes (Granoleico, FAVar-2, and Ascasubi):

- Read-classification-based de novo reconstruction (RC).
- Genome-guided reconstruction (GG).

## Transcriptome assembly and quality assessment

The reconstructed transcriptomes were evaluated using:

- Assembly statistics and transcript length distributions.
- BUSCO gene completeness.
- Reference-based quality assessment using rnaQUAST.
- Coding-region predictions using GeneMarkS-T.

## Protein characterization and homology assessment

Predicted proteins and candidate coding regions were characterized using:

- Number of unique predicted protein sequences.
- Median, 99th percentile (P99), and maximum protein lengths.
- DIAMOND BLASTp homology support.
- Bit score, alignment length, percentage identity, and query coverage.
- Spearman rank correlations between alignment metrics.

## Comparative transcriptome assessment

Additional comparative analyses included:

- Host-read recovery using BBMap.
- Residual fungal sequence identification and removal.
- RNA-seq read back-mapping.
- Reference gene content and transcript alignment statistics.
- Subgenome representation and homoeologous gene pairs.
- Taxonomic classification using Kraken2.
- Assessment of reference genome usage.

## Detailed results

Detailed quantitative results are reported in the revised manuscript and its supplementary tables and figures.

## Reproducibility

The scripts used for transcriptome reconstruction, quality assessment, and downstream comparative analyses are provided in the [scripts directory](../scripts/).

Workflow diagrams are available in the [docs directory](../docs/).

## Data availability

- NCBI BioProject: PRJNA1526614.
- Transcriptome assemblies and curated transcriptomes: see the Zenodo repository identified in the [main README](../README.md).
