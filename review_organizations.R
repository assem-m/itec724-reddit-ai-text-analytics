# Prepare local source excerpts for checking the most frequent exact ORG labels.
library(dplyr)

spans <- read.csv("results/organization_spans.csv", na.strings = character())
raw <- read.csv(Sys.getenv("REDDIT_SOURCE_CSV", "data/archive_source.csv"),
                check.names = FALSE, fileEncoding = "UTF-8")
ranked <- spans |>
  group_by(text) |>
  summarise(mentions = n(), records = n_distinct(doc_id), .groups = "drop") |>
  arrange(desc(mentions), text)

# Also look for case variants of selected company names.
variant_names <- c("openai", "amd", "microsoft", "apple", "meta", "intel",
                   "amazon", "nvidia", "google")
candidate_labels <- c(head(ranked$text, 60),
                      ranked$text[tolower(ranked$text) %in% variant_names])

# Review distinct records so one repetitive document cannot fill the sample.
set.seed(724)
review <- spans |>
  filter(text %in% candidate_labels) |>
  distinct(text, doc_id) |>
  group_by(text) |>
  slice_sample(n = 10) |>
  ungroup() |>
  arrange(text, doc_id)
review$source <- raw$text[match(review$doc_id, raw$post_id)]
stopifnot(!anyNA(review$source))

# Show text around the first matching string in each sampled record.
for (i in seq_len(nrow(review))) {
  start <- regexpr(review$text[i], review$source[i], fixed = TRUE)[1]
  review$source[i] <- if (start > 0) {
    substr(review$source[i], max(1L, start - 65L), start + nchar(review$text[i]) + 65L)
  } else {
    substr(review$source[i], 1L, 150L)
  }
}
write.csv(ranked, "results/organization_candidate_counts.csv", row.names = FALSE)
write.csv(review, "results/organization_contexts_local.csv", row.names = FALSE)
