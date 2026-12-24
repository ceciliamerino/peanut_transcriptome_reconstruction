#!/usr/bin/env python3

# Extract unique mapped transcript identifiers from SAM files
# and summarize alignment quality.

import sys
import re

sam, prefix = sys.argv[1], sys.argv[2]

best = {}
n_records = 0

with open(sam) as f:
    for line in f:

        if line.startswith("@"):
            continue

        fields = line.rstrip("\n").split("\t")

        if len(fields) < 6:
            continue

        flag = int(fields[1])

        # Exclude unmapped alignment records.
        if flag & 4:
            continue

        n_records += 1

        tid = fields[0]
        mapq = int(fields[4])
        cigar = fields[5]

        aligned_length = sum(
            int(x) for x in re.findall(r"(\d+)[M=X]", cigar)
        )

        if tid not in best or (mapq, aligned_length) > best[tid]:
            best[tid] = (mapq, aligned_length)

# Export unique mapped transcript identifiers.

with open(prefix + ".ids.txt", "w") as out:
    for tid in sorted(best):
        out.write(tid + "\n")

# Export alignment quality statistics.

with open(prefix + ".calidad.tsv", "w") as out:
    out.write("transcripto\tmapq\tlongitud_alineada\n")

    for tid, (mapq, length) in sorted(best.items()):
        out.write(f"{tid}\t{mapq}\t{length}\n")

print(
    f"{prefix}\tmapped_records={n_records}"
    f"\tunique_transcripts={len(best)}"
)

