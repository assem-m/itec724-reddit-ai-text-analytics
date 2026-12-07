# Compare the original bigram ranking with the ranking without the repeated post.
library(dplyr)
library(tidytext)
library(tidyr)
library(stringr)

raw <- read.csv(Sys.getenv("REDDIT_SOURCE_CSV", "data/archive_source.csv"), fileEncoding = "UTF-8")
eligible <- read.csv("results/analysis_record_ids.csv")
all_pairs <- read.csv("results/bigram_frequencies.csv")
stop_words_used <- read.csv("results/stop_words.csv")$word
concentration <- read.csv("results/phrase_concentration_local.csv")
repeated_id <- concentration$largest_record_id[concentration$bigram == "zop zop"]
stopifnot(length(repeated_id) == 1L, !is.na(repeated_id))
repeated_post <- raw |> filter(post_id == repeated_id) |> select(post_id, text)
stopifnot(nrow(repeated_post) == 1L, repeated_post$post_id %in% eligible$post_id)

# Use the same URL and token rules as analyze_reddit.R.
removed_pairs <- repeated_post |>
  mutate(text = str_replace_all(text, "(?i)https?://[^\\s]+|www\\.[^\\s]+",
                              " urlboundary ")) |>
  unnest_tokens(bigram, text, token = "ngrams", n = 2, to_lower = TRUE) |>
  separate(bigram, into = c("word1", "word2"), sep = " ") |>
  filter(!is.na(word2), str_detect(word1, "^[a-z]+(?:'[a-z]+)?$"),
         str_detect(word2, "^[a-z]+(?:'[a-z]+)?$"),
         !word1 %in% c(stop_words_used, "urlboundary"),
         !word2 %in% c(stop_words_used, "urlboundary")) |>
  count(word1, word2, name = "removed")

checked <- all_pairs |>
  left_join(removed_pairs, by = c("word1", "word2")) |>
  mutate(remaining = n - coalesce(removed, 0L))
stopifnot(all(checked$remaining >= 0), nrow(anti_join(removed_pairs, all_pairs,
                    by = c("word1", "word2"))) == 0,
          checked$remaining[checked$bigram == "zop zop"] == 0)

without_post <- checked |>
  filter(remaining > 0) |>
  arrange(desc(remaining), bigram) |>
  slice_head(n = 5)
write.csv(select(without_post, bigram, remaining), "results/bigrams_without_repeated_post.csv",
          row.names = FALSE)
