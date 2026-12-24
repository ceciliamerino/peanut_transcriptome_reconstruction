# Workflow diagrams

This directory contains schematic representations of the two peanut transcriptome reconstruction workflows used in the revised study. Each workflow was applied independently to Granoleico (Gra), FAVar-2 (FA), and Ascasubi (Asc).

## Read-classification-based de novo reconstruction (RC)

- [PNG diagram](Pipeline_RC_based.png)
- [Editable SVG diagram](Pipeline_RC_based.svg)

The workflow includes RNA-seq preprocessing, BBSplit classification against four selected peanut reference genomes and the chromosome-level *Thecaphora frezzii* genome (GCA_054907475.1), BBMap recovery of additional host reads with deduplication of recovered read-pair identifiers, Trinity and rnaSPAdes assembly, EvidentialGene curation, and residual fungal sequence filtering.

## Genome-guided reconstruction (GG)

- [PNG diagram](Pipeline_GG.png)
- [Editable SVG diagram](Pipeline_GG.svg)

The workflow includes RNA-seq preprocessing, read normalization per library, alignment to the TifRunner v2 peanut reference genome with GSNAP, BAM sorting and merging by genotype, Trinity genome-guided assembly, EvidentialGene curation, and residual fungal sequence filtering against the chromosome-level *T. frezzii* genome.

## Assessment of reconstructed transcriptomes

The diagrams summarize quality assessment, candidate ORF identification with TransDecoder.LongOrfs, protein homology searches against NCBI nr with DIAMOND, final ORF prediction with TransDecoder.Predict, and protein characterization.

Additional comparative analyses are documented in [scripts/09_comparative_assessment](../scripts/09_comparative_assessment/README.md). Reference genome information is provided in [resources](../resources/README.md).
