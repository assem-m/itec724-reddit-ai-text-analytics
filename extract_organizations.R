# Run from the repository root with a spaCy Python environment configured for spacyr.
library(dplyr)
library(spacyr)

raw <- read.csv(Sys.getenv("REDDIT_SOURCE_CSV", "data/archive_source.csv"),
                check.names = FALSE, fileEncoding = "UTF-8")
eligible <- read.csv("results/analysis_record_ids.csv")
record_rows <- match(eligible$post_id, raw$post_id)
stopifnot(!anyDuplicated(raw$post_id), !anyDuplicated(eligible$post_id),
          !anyNA(record_rows), nrow(eligible) > 0)
docs <- raw[record_rows, c("post_id", "text")]

spacy_initialize(model = "en_core_web_sm")
versions <- data.frame(
  spacyr = as.character(packageVersion("spacyr")),
  spacy = reticulate::py_eval("__import__('spacy').__version__"),
  english_model = reticulate::py_eval("__import__('en_core_web_sm').__version__")
)

# As in Lab 7, use original capitalization and keep the record IDs.
# Batching keeps several thousand documents in memory at a time.
starts <- seq.int(1L, nrow(docs), by = 2000L)
parts <- vector("list", length(starts))
for (i in seq_along(starts)) {
  last <- min(starts[i] + 1999L, nrow(docs))
  batch <- docs[starts[i]:last, ]
  entities <- spacy_extract_entity(setNames(batch$text, batch$post_id))
  parts[[i]] <- entities |>
    filter(ent_type == "ORG") |>
    select(doc_id, text)
  if (i %% 5L == 0L || i == length(starts)) {
    cat(sprintf("Processed %s of %s eligible records\n", last, nrow(docs)))
  }
}
spacy_finalize()

spans <- bind_rows(parts)
stopifnot(nrow(spans) > 0, all(spans$doc_id %in% docs$post_id))
write.csv(spans, "results/organization_spans.csv", row.names = FALSE)
write.csv(cbind(versions, records_processed = nrow(docs),
                org_spans = nrow(spans), records_with_org = n_distinct(spans$doc_id)),
          "results/organization_extraction.csv", row.names = FALSE)
