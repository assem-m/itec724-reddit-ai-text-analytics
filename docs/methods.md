# Methods and checks

## Research questions

1. Which words characterize the discussions overall, by mean TF-IDF, and in each subreddit?
2. Which adjacent two-word phrases occur most often?
3. Which organizations are mentioned, and how often?
4. How do positive and negative dictionary matches differ between posts and comments?

## Data and analysis

The [source snapshot](../data/README.md) contained 166,425 records. Removing 836 records with unavailable text left 165,589 eligible posts and comments. The word analysis lowercased text, handled URLs, and removed stop words. It retained 3,500,264 words and kept singular and plural forms separate. Record IDs support the local joins and checks.

Counts summarize frequencies in the archive. Mean TF-IDF incorporates normalized term frequency and inverse document frequency and averages over eligible records, including zeros. Subreddit rates divide each word count by the group's cleaned word total and multiply by 1,000. The main community patterns were also checked with posts and comments ranked separately.

The phrase analysis forms adjacent pairs before excluding those containing a stop word or URL marker. The repeat-post check recomputed the leading ranking after subtracting that post's eligible pairs. R and Python agreed on all counts from the same cleaned word stream, and a separate formula check verified TF-IDF.

The `spacyr` extraction flags organization spans in the original text. Sampling distinct contexts helped review candidate names and identify generic labels. The [label decision table](../organization_name_decisions.csv) records which names were combined or excluded. Mention counts count each retained occurrence. Distinct-record counts count a post or comment once per organization.

The Bing comparison divides the number of positive or negative matches by all positive and negative matches in each group. Matches cover a small share of the words and can miss negation and sarcasm.

## Scope and AI assistance

The archive samples daily top posts and a limited set of comments from four communities. The study describes this sample. It does not estimate Reddit-wide attitudes or assess spaCy against a labeled test set.

ChatGPT helped implement the subreddit rate checks, batch organization extraction, prepare context samples, verify organization totals, and check the effect of a repetitive post. A separate Posit Assistant exploration suggested patterns in a fixed 100-record sample, which were checked in R against the source text. Sample excerpts and record identifiers are kept outside the public release.
