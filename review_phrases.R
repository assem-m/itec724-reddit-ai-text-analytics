suppressPackageStartupMessages({library(dplyr); library(tidytext); library(tidyr); library(stringr)})
raw <- read.csv(Sys.getenv("REDDIT_SOURCE_CSV", "data/archive_source.csv"), stringsAsFactors = FALSE)
top <- read.csv("results/top_bigrams.csv", stringsAsFactors = FALSE)
reviews <- list()
for (i in seq_len(nrow(top))) {
  # Candidate screen only. Exact counts below use the analysis tokenizer.
  x <- raw |> filter(!is.na(text), str_detect(str_to_lower(text), fixed(top$word1[i])),
                    str_detect(str_to_lower(text), fixed(top$word2[i]))) |>
    mutate(text = str_replace_all(text, "(?i)https?://[^\\s]+|www\\.[^\\s]+", " urlboundary "))
  spans <- unnest_tokens(x[c("post_id", "text")], bigram, text, token = "ngrams", n = 2) |>
    filter(bigram == top$bigram[i]) |> count(post_id, name = "mentions") |> arrange(desc(mentions), post_id)
  stopifnot(sum(spans$mentions) == top$n[i])
  reviews[[i]] <- data.frame(bigram = top$bigram[i], occurrences = sum(spans$mentions),
    records = nrow(spans), largest_record_id = spans$post_id[1],
    largest_record_count = spans$mentions[1])
}
out <- bind_rows(reviews)
write.csv(out, "results/phrase_concentration_local.csv", row.names = FALSE)
