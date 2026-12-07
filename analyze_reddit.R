# Run from the repository root: Rscript analyze_reddit.R
# Descriptive analysis. Original source text is never overwritten.
# Process the corpus in chunks, preserve record IDs, and save audit files.
# TF-IDF means include zeros; dictionary proportions compare record types.
suppressPackageStartupMessages({
  library(dplyr); library(tidyr); library(tidytext); library(stringr)
  library(ggplot2); library(tm); library(slam)
})
options(stringsAsFactors = FALSE)
Sys.setlocale("LC_COLLATE", "C")
dir.create("results", showWarnings = FALSE)
dir.create("figures", showWarnings = FALSE)
source_path <- Sys.getenv("REDDIT_SOURCE_CSV", "data/archive_source.csv")
raw <- read.csv(source_path, check.names = FALSE, fileEncoding = "UTF-8")
stopifnot(all(c("post_id", "text", "type", "subreddit") %in% names(raw)))
duplicate <- duplicated(raw$post_id)
invalid <- is.na(raw$text) | str_trim(tolower(raw$text)) %in% c("", "[deleted]", "[removed]")
excluded <- data.frame(post_id = raw$post_id[duplicate | invalid],
                       reason = ifelse(duplicate[duplicate | invalid], "duplicate ID", "empty/deleted/removed"))
write.csv(excluded, "results/exclusions.csv", row.names = FALSE)
docs <- raw[!duplicate & !invalid, ]
stopifnot(!anyDuplicated(docs$post_id), all(docs$type %in% c("post", "comment")))
write.csv(docs[c("post_id", "type", "subreddit", "created_at")], "results/analysis_record_ids.csv", row.names = FALSE)
sw <- unique(stop_words$word)
write.csv(data.frame(word = sort(sw)), "results/stop_words.csv", row.names = FALSE)
# Name the dictionary and inspect its labels.
# Keep both labels for ambiguous entries and disclose this counting rule.
# Thus P+N counts label matches, not necessarily distinct token occurrences.
bing <- get_sentiments("bing")
ambiguous_bing <- bing |> count(word) |> filter(n > 1)
write.csv(ambiguous_bing, "results/bing_ambiguous_entries.csv", row.names = FALSE)
write.csv(bing, "results/bing_dictionary.csv", row.names = FALSE)
all_word_counts <- list(); all_pairs <- list(); all_polarity <- list(); all_coverage <- list()
token_stream <- gzfile("results/cleaned_words.csv.gz", "wt")
total_alpha <- 0L
for (start in seq.int(1L, nrow(docs), by = 5000L)) {
  end <- min(start + 4999L, nrow(docs)); k <- length(all_word_counts) + 1L
  part <- docs[start:end, c("post_id", "type", "text")]
  # A sentinel preserves a gap where a URL was removed, including in bigrams.
  part$text <- str_replace_all(part$text, "(?i)https?://[^\\s]+|www\\.[^\\s]+", " urlboundary ")
  tok <- unnest_tokens(part, word, text, token = "words", to_lower = TRUE) |>
    filter(str_detect(word, "^[a-z]+(?:'[a-z]+)?$"), word != "urlboundary")
  total_alpha <- total_alpha + nrow(tok)
  all_coverage[[k]] <- tok |> count(type, name = "tokens")
  matched <- inner_join(tok, bing, by = "word", relationship = "many-to-many")
  all_polarity[[k]] <- matched |> count(type, sentiment, name = "n")
  saveRDS(matched |> distinct(post_id), sprintf("results/matched_ids_%03d.rds", k))
  # Remove stop words with an anti-join.
  clean <- tok |> anti_join(data.frame(word = sw), by = "word")
  write.table(clean[c("post_id", "type", "word")], token_stream, sep = ",", row.names = FALSE,
              col.names = start == 1L, quote = TRUE)
  all_word_counts[[k]] <- clean |> count(post_id, word, name = "n")
  pairs <- unnest_tokens(part, bigram, text, token = "ngrams", n = 2, to_lower = TRUE) |>
    separate(bigram, into = c("word1", "word2"), sep = " ") |>
    filter(!is.na(word2), str_detect(word1, "^[a-z]+(?:'[a-z]+)?$"),
           str_detect(word2, "^[a-z]+(?:'[a-z]+)?$"),
           !word1 %in% c(sw, "urlboundary"), !word2 %in% c(sw, "urlboundary")) |>
    count(word1, word2, name = "n")
  all_pairs[[k]] <- pairs
  cat(sprintf("Processed %d/%d records\n", end, nrow(docs)))
}
close(token_stream)
counts <- bind_rows(all_word_counts)
words <- counts |> group_by(word) |> summarise(n = sum(n), documents = n(), .groups = "drop") |>
  arrange(desc(n), word)
write.csv(words, "results/word_frequencies.csv", row.names = FALSE)
write.csv(head(words, 5), "results/top_words.csv", row.names = FALSE)
write.csv(inner_join(ambiguous_bing |> select(word), words, by = "word"),
          "results/bing_ambiguous_occurrences.csv", row.names = FALSE)
terms <- sort(unique(counts$word)); doc_ids <- docs$post_id
# Assemble a sparse matrix from the same cleaned word tokens.
mat <- simple_triplet_matrix(match(counts$post_id, doc_ids), match(counts$word, terms),
                            counts$n, nrow = length(doc_ids), ncol = length(terms),
                            dimnames = list(Docs = doc_ids, Terms = terms))
dtm <- as.DocumentTermMatrix(mat, weighting = weightTf)
# Empty cleaned documents contribute zeros and remain in the N denominator.
empty_clean <- sum(row_sums(dtm) == 0)
weighted <- suppressWarnings(weightTfIdf(dtm, normalize = TRUE))
weighted_mean <- col_sums(weighted) / nrow(docs)
tfidf <- data.frame(word = names(weighted_mean), mean_tfidf = as.numeric(weighted_mean)) |>
  arrange(desc(mean_tfidf), word)
stopifnot(all(is.finite(tfidf$mean_tfidf)))
# Independent formula cross-check of tm's normalized TF and base-2 IDF.
lengths <- counts |> group_by(post_id) |> summarise(length = sum(n), .groups = "drop")
formula <- counts |> left_join(lengths, by = "post_id") |>
  left_join(select(words, word, documents), by = "word") |>
  group_by(word) |> summarise(score = sum(n / length * log2(nrow(docs) / documents)) / nrow(docs), .groups = "drop")
check <- left_join(tfidf, formula, by = "word")
stopifnot(max(abs(check$mean_tfidf - check$score)) < 1e-10)
write.csv(tfidf, "results/tfidf.csv", row.names = FALSE)
write.csv(head(tfidf, 5), "results/top_tfidf.csv", row.names = FALSE)
pairs <- bind_rows(all_pairs) |> group_by(word1, word2) |> summarise(n = sum(n), .groups = "drop") |>
  mutate(bigram = paste(word1, word2)) |> arrange(desc(n), bigram)
write.csv(pairs, "results/bigram_frequencies.csv", row.names = FALSE)
write.csv(head(pairs, 5), "results/top_bigrams.csv", row.names = FALSE)
polarity <- bind_rows(all_polarity) |> group_by(type, sentiment) |> summarise(n = sum(n), .groups = "drop") |>
  group_by(type) |> mutate(percent = 100 * n / sum(n)) |> ungroup()
coverage <- bind_rows(all_coverage) |> group_by(type) |> summarise(tokens = sum(tokens), .groups = "drop") |>
  left_join(polarity |> group_by(type) |> summarise(matches = sum(n), .groups = "drop"), by = "type") |>
  mutate(token_coverage_pct = 100 * matches / tokens)
matched_files <- list.files("results", pattern = "^matched_ids_.*rds$", full.names = TRUE)
matched_ids <- bind_rows(lapply(matched_files, readRDS)) |> distinct(post_id)
record_coverage <- docs |> mutate(matched = post_id %in% matched_ids$post_id) |>
  group_by(type) |> summarise(records = n(), matched_records = sum(matched), .groups = "drop") |>
  mutate(record_coverage_pct = 100 * matched_records / records)
coverage <- left_join(coverage, record_coverage, by = "type")
write.csv(polarity, "results/polarity_by_type.csv", row.names = FALSE)
write.csv(coverage, "results/dictionary_coverage.csv", row.names = FALSE)
write.csv(docs |> count(subreddit, type), "results/corpus_composition.csv", row.names = FALSE)
summary <- data.frame(metric = c("raw_records", "duplicate_ids", "empty_deleted_removed", "eligible_records",
                                "empty_after_word_cleaning", "alphabetic_tokens_before_stopwords", "cleaned_tokens", "vocabulary"),
                      value = c(nrow(raw), sum(duplicate), sum(invalid & !duplicate), nrow(docs),
                                empty_clean, total_alpha, sum(words$n), nrow(words)))
write.csv(summary, "results/data_audit.csv", row.names = FALSE)
saveRDS(list(audit = summary, words = head(words, 5), tfidf = head(tfidf, 5),
             bigrams = head(pairs, 5), polarity = polarity, coverage = coverage), "results/paper_results.rds")
source("plot_results.R")
capture.output(sessionInfo(), file = "results/R_session_info.txt")
cat("Analysis finished.\n"); print(summary); print(head(words, 5)); print(head(tfidf, 5)); print(head(pairs, 5)); print(polarity); print(coverage)
