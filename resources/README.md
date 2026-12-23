
# Reference genomes

Reference genome assemblies and annotations used in the transcriptome reconstruction and comparative assessment workflows.

## Read-classification-based reconstruction

Preprocessed RNA-seq reads were classified using BBSplit against four *Arachis hypogaea* genome assemblies and the chromosome-level genome assembly of *Thecaphora frezzii*.

### *Arachis hypogaea*

| Genome assembly | Accession | Source |
|---|---|---|
| Tifrunner.gnm2.J5K5 | GCA_003086295.3 | PeanutBase / LegumeInfo |
| Shitouqi.gnm1.L4VP | GCA_003713155.1 | PeanutBase / LegumeInfo |
| Fuhuasheng.gnm1.XX5Y | GCA_004170445.1 | PeanutBase / LegumeInfo |
| BaileyII.gnm1.1JTF | GCA_028451205.1 | PeanutBase / LegumeInfo |

### *Thecaphora frezzii*

| Genome assembly | Accession | Source |
|---|---|---|
| Chromosome-level assembly (Greatens et al., 2026) | GCA_054907475.1 | NCBI |

The chromosome-level fungal genome assembly was also used to identify and remove potentially fungal-derived transcripts following EvidentialGene curation in both reconstruction workflows.

## Genome-guided reconstruction

The *Arachis hypogaea* TifRunner v2 reference genome was used for genome-guided transcriptome reconstruction.

| Genome assembly | Accession | Source |
|---|---|---|
| Tifrunner.gnm2.J5K5 | GCA_003086295.3 | PeanutBase / LegumeInfo |

## Reference-based transcriptome assessment

The TifRunner v2 reference genome and its corresponding gene annotation were used for reference-based quality assessment, reference gene representation, and subgenome representation analyses.

| Resource | Identifier |
|---|---|
| Reference genome | arahy.Tifrunner.gnm2.J5K5 |
| Gene annotation | arahy.Tifrunner.gnm2.ann1.4K0L |
