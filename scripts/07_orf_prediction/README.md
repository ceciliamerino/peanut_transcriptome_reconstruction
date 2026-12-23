# ORF prediction

This directory documents coding-sequence prediction for the six final peanut transcriptomes obtained using the read-classification-based (RC) and genome-guided (GG) reconstruction strategies.

The same workflow was applied independently to each genotype and reconstruction strategy.

## 1. Identification of candidate long ORFs

Candidate open reading frames (ORFs) were identified using TransDecoder.LongOrfs v5.7.1, with the default minimum protein length of 100 amino acids.

The resulting `longest_orfs.pep` files were used for subsequent protein homology searches.

## 2. Protein homology search

Candidate proteins were searched against the NCBI non-redundant (nr) protein database using DIAMOND v2.1.10.

The following parameters were used:

- E-value threshold: 1e-5.
- Maximum number of target sequences: 1.

Query and subject sequence lengths were additionally recorded for downstream alignment coverage analyses.

The first 12 columns of the BLAST tabular output were retained for TransDecoder.Predict.

## 3. Final ORF prediction

TransDecoder.Predict v5.7.1 was used to identify coding sequences, incorporating protein homology evidence through the `--retain_blastp_hits` option.

The `--single_best_only` option was applied to retain a single best ORF per transcript.

## Scripts

- `01_transdecoder_longorfs.sh`: identification of candidate long ORFs.
- `diamond_makedb.sh`: construction of the DIAMOND nr database.
- `02_diamond_blastp.sh`: protein homology searches.
- `03_transdecoder_predict.sh`: final coding-sequence prediction.

The scripts are adapted from the original analysis scripts using configurable file paths.

