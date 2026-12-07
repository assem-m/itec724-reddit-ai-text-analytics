"""Independently aggregate the R-exported cleaned words using Python.

Run after analyze_reddit.R from this folder. This checks counting, not an
independent tokenizer: both languages intentionally use the same cleaned words.
"""
import collections
import csv
import gzip
import hashlib
import json
import os
from pathlib import Path

root = Path(__file__).resolve().parent
counts = collections.Counter()
with gzip.open(root / "results/cleaned_words.csv.gz", "rt", encoding="utf-8", newline="") as f:
    for row in csv.DictReader(f):
        counts[row["word"]] += 1
with (root / "results/word_frequencies.csv").open(newline="", encoding="utf-8") as f:
    r_counts = {row["word"]: int(row["n"]) for row in csv.DictReader(f)}
assert dict(counts) == r_counts, "R and Python counts differ"
source = root / os.environ.get("REDDIT_SOURCE_CSV", "data/archive_source.csv")
report = {
    "scope": "All R-exported cleaned word tokens; counting check only, shared preprocessing",
    "all_word_counts_match": True,
    "cleaned_tokens": sum(counts.values()),
    "vocabulary": len(counts),
    "source_sha256": hashlib.sha256(source.read_bytes()).hexdigest(),
    "top_five": sorted(counts.items(), key=lambda x: (-x[1], x[0]))[:5],
}
(root / "results/python_verification.json").write_text(json.dumps(report, indent=2) + "\n")
print(json.dumps(report, indent=2))
