
# De novo transcriptome reconstruction

This directory documents the read-classification-based (RC) de novo transcriptome reconstruction workflow, applied independently to each *Arachis hypogaea* genotype.

## Host-read combination

Host-associated reads initially retained by BBSplit were combined with additional reads recovered and deduplicated through BBMap across all 12 RNA-seq libraries per genotype.

## Trinity normalization and assembly

Combined paired-end reads were normalized using Trinity v2.15.2 with the following parameters:

- Maximum coverage: 200
- Minimum coverage: 1
- Paired reads maintained together
- Library orientation: RF

Normalized reads were assembled using Trinity v2.15.1 with internal normalization disabled (`--no_normalize_reads`) and library orientation set to RF.

## ORNA normalization

Before rnaSPAdes assembly, combined paired-end reads were independently normalized using ORNA v2.0 with the following parameters:

- Base parameter: 1.7
- k-mer size: 21

## rnaSPAdes assembly

ORNA-normalized paired-end reads were assembled using rnaSPAdes v3.15.5 with reverse-stranded library orientation (`--ss rf`).

## Assembly combination and curation

For each genotype, the Trinity and rnaSPAdes transcript sets were concatenated. Transcript identifiers were checked for uniqueness before curation using EvidentialGene v2022.04.05 (`tr2aacds4_22a.pl`, `-species=fabales`).

## Scripts

- `combine_host_reads.sh` — combines host-associated reads retained by BBSplit and recovered by BBMap.
- `trinity_normalization.sh` — performs in silico read normalization before Trinity assembly.
- `trinity_assembly.sh` — performs Trinity de novo assembly.
- `orna_normalization.sh` — normalizes reads before rnaSPAdes assembly.
- `rnaspades_assembly.sh` — performs rnaSPAdes assembly.
- `evidentialgene_curation.sh` — performs transcriptome curation.
- `concatenate_and_curate.sh` — concatenates the assemblies and initiates EvidentialGene curation.
