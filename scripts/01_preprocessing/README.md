# Read preprocessing

Raw paired-end RNA-seq reads were processed using
BBTools v39.01 (Clumpify and Repair) and fastp v0.23.2.

Clumpify was used to group sequence-similar reads,
fastp to remove adapters and low-quality sequences,
and Repair to restore paired-end read correspondence.

Clumpify and fastp were executed directly using
their respective command-line tools.

## Scripts

- `repair_reads.sh` — restores paired-end read correspondence after preprocessing.
