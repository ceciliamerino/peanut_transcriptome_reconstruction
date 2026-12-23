# Read classification and host-read recovery

This directory contains scripts for reference-based classification and recovery of host-derived RNA-seq reads using BBTools.

## Step 1. Reference-based read classification (BBSplit)

Preprocessed paired-end RNA-seq reads were classified by simultaneous mapping against four *Arachis hypogaea* reference genome assemblies and the chromosome-level genome assembly of *Thecaphora frezzii* (GCA_054907475.1).

Reads assigned to any of the four peanut reference genomes were retained as host-derived reads.

Reference genome information is provided in [resources/README.md](../../resources/README.md).

## Step 2. Reference-guided host-read recovery (BBMap)

Reads assigned to the *T. frezzii* bin, together with reads remaining unassigned after BBSplit classification, were independently remapped against each of the four *Arachis hypogaea* reference genome assemblies using BBMap.

Read pairs were retained when at least one mate aligned to the corresponding reference genome. Read identifiers from the four mapping outputs were merged and deduplicated before extracting the recovered read pairs, ensuring that each pair was retained only once.

For each genotype, reads initially retained by BBSplit and those subsequently recovered by BBMap were combined across all inoculated and non-inoculated libraries for downstream de novo transcriptome reconstruction.

## Scripts

- `bbsplit_index.sh` — builds the BBSplit reference database.
- `bbsplit_classification.sh` — performs simultaneous host–pathogen read classification.
- `bbmap_host_read_recovery.sh` — performs secondary host-read recovery.
