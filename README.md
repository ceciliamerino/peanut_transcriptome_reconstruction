# Comparative transcriptome reconstruction strategies in peanut under *Thecaphora frezzii* infection

This repository contains the bioinformatics workflows used to reconstruct and comparatively evaluate transcriptomes of *Arachis hypogaea* genotypes under *Thecaphora frezzii* infection.

## Study overview

Three peanut genotypes with contrasting responses to infection were analyzed:

- Granoleico (Gra)
- FAVar-2 (FA)
- Ascasubi (Asc)

Two transcriptome reconstruction strategies were compared:

- **Read-classification-based reconstruction (RC):** host-pathogen read classification, host-read recovery, and de novo assembly using Trinity and rnaSPAdes.
- **Genome-guided reconstruction (GG):** read alignment against the TifRunner v2 reference genome using GSNAP, followed by genome-guided assembly using Trinity.

Assemblies were independently curated using EvidentialGene and screened against the chromosome-level genome assembly of *Thecaphora frezzii* to remove potentially fungal-derived sequences.

Twelve RNA-seq libraries per genotype were integrated into each reconstruction strategy, resulting in six final transcriptomes.

## Transcriptome assessment

The comparative evaluation includes:

- Assembly statistics and BUSCO completeness.
- Reference-based transcriptome quality assessment.
- Coding-region and ORF prediction.
- Predicted protein characterization.
- Protein homology assessment.
- RNA-seq read back-mapping.
- Comparison of reference gene content.
- Subgenome and homoeologous gene representation.
- Taxonomic assessment.
- Evaluation of reference genome usage.

## Repository structure

| Directory | Contents |
|---|---|
| [scripts/](scripts/) | Bioinformatics analysis scripts and workflow documentation |
| [resources/](resources/) | Reference genome information |
| [docs/](docs/) | Additional workflow documentation |
| [results/](results/) | Analysis results and summary files |

## Data availability

- Raw RNA-seq data: NCBI BioProject **PRJNA1526614**.
- Transcriptome assemblies: Zenodo, DOI [10.5281/zenodo.23011243](https://doi.org/10.5281/zenodo.23011243).

## Workflow reproducibility

The repository includes scripts and documentation reflecting the analyses performed during the December 2026 manuscript revision.

Local file paths and execution environments should be configured according to the available computational infrastructure.
