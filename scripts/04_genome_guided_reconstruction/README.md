# Genome-guided transcriptome reconstruction

This directory documents the genome-guided (GG) transcriptome reconstruction workflow, applied independently to each *Arachis hypogaea* genotype.

## Read normalization

Preprocessed paired-end reads from each RNA-seq library were normalized using Trinity v2.15.2 with the following parameters:

- Paired reads maintained together: `--pairs_together`
- Maximum coverage: `--max_cov 50`
- Library orientation: `--SS_lib_type FR`

## Reference genome

The *Arachis hypogaea* TifRunner v2 reference genome (GCA_003086295.3) was used for genome-guided reconstruction.

Reference genome details are provided in [resources/README.md](../../resources/README.md).

## Read alignment and BAM processing

Normalized reads were aligned to TifRunner v2 using GSNAP v2017-02-15 with novel splice site detection enabled (`-N 1`).

Alignment files were converted to coordinate-sorted BAM files using SAMtools.

For each genotype, BAM files corresponding to all 12 RNA-seq libraries were merged.

## Genome-guided assembly

Merged BAM files were used for genome-guided transcriptome reconstruction with Trinity v2.15.2.

Assembly parameters included:

- Maximum intron length: `--genome_guided_max_intron 15000`
- Library orientation: `--SS_lib_type RF`
- Internal read normalization disabled: `--no_normalize_reads`

## Transcriptome curation

Genome-guided transcriptome assemblies were independently curated using EvidentialGene v2022.04.05 (`tr2aacds4_22a.pl`, `-species=fabales`).

## Scripts

- `gmap_build_tifrunner.sh` — builds the TifRunner v2 reference index.
- `trinity_normalization.sh` — performs in silico read normalization.
- `gsnap_align.sh` — aligns normalized reads and generates coordinate-sorted BAM files.
- `merge_bams_by_cultivar.sh` — merges BAM files by genotype.
- `trinity_genome_guided.sh` — performs genome-guided transcriptome assembly.
- `evidentialgene_curation.sh` — performs transcriptome curation.
