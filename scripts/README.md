# Bioinformatics analysis scripts

The scripts are organized according to the transcriptome reconstruction and comparative assessment workflows.

| Directory | Description |
|---|---|
| [01_preprocessing](01_preprocessing/) | RNA-seq read preprocessing |
| [02_read_classification](02_read_classification/) | Host-pathogen read classification and host-read recovery |
| [03_de_novo_reconstruction](03_de_novo_reconstruction/) | Read-classification-based transcriptome reconstruction |
| [04_genome_guided_reconstruction](04_genome_guided_reconstruction/) | Genome-guided transcriptome reconstruction |
| [05_fungal_filtering](05_fungal_filtering/) | Removal of potentially fungal-derived sequences |
| [06_quality_assessment](06_quality_assessment/) | Transcriptome quality assessment and coding-region prediction |
| [07_orf_prediction](07_orf_prediction/) | TransDecoder ORF prediction and DIAMOND homology searches |
| [08_protein_analysis](08_protein_analysis/) | Protein characterization and homology assessment |
| [09_comparative_assessment](09_comparative_assessment/) | Read back-mapping, gene content, subgenome representation, taxonomic assessment and reference genome usage |

The workflows were updated to reflect the analyses performed during the December 2026 manuscript revision.

Each directory contains analysis-specific documentation. Input paths, software environments and computational resources should be configured before execution.
