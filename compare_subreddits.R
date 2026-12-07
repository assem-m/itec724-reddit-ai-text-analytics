# Run from assignment8 after analyze_reddit.R.
# Use the same cleaned word tokens as the full-corpus word ranking.
library(dplyr)
library(ggplot2)

records <- read.csv("results/analysis_record_ids.csv")
words <- read.csv(gzfile("results/cleaned_words.csv.gz"))
stopifnot(!anyDuplicated(records$post_id))

words <- words |>
  left_join(select(records, post_id, subreddit), by = "post_id")
audit <- read.csv("results/data_audit.csv")
stopifnot(!anyNA(words$subreddit),
          nrow(records) == audit$value[audit$metric == "eligible_records"],
          nrow(words) == audit$value[audit$metric == "cleaned_tokens"])

totals <- words |> count(subreddit, name = "cleaned_words")
frequencies <- words |>
  count(subreddit, word, name = "occurrences") |>
  left_join(totals, by = "subreddit") |>
  mutate(per_1000 = 1000 * occurrences / cleaned_words) |>
  arrange(subreddit, desc(occurrences), word)

top_words <- frequencies |>
  group_by(subreddit) |>
  slice_head(n = 5) |>
  ungroup()
write.csv(top_words, "results/top_words_by_subreddit.csv", row.names = FALSE)

# Check whether the community patterns hold for posts and comments separately.
by_type <- words |>
  count(subreddit, type, word, name = "occurrences") |>
  group_by(subreddit, type) |>
  mutate(per_1000 = 1000 * occurrences / sum(occurrences)) |>
  arrange(desc(occurrences), word, .by_group = TRUE) |>
  slice_head(n = 5) |>
  ungroup()
write.csv(by_type, "results/top_words_by_subreddit_and_type.csv", row.names = FALSE)

# Give each panel its own word order and use a shared rate axis.
word_labels <- paste(top_words$subreddit, top_words$word)
top_words$label <- factor(word_labels, levels = rev(word_labels))
top_words$subreddit <- paste0("r/", top_words$subreddit)
comparison <- ggplot(top_words, aes(x = per_1000, y = label)) +
  geom_col(width = 0.72, fill = "#285A7A") +
  facet_wrap(~ subreddit, scales = "free_y", ncol = 2) +
  scale_y_discrete(labels = function(labels) sub("^[^ ]+ ", "", labels)) +
  labs(x = "Occurrences per 1,000 cleaned words", y = NULL) +
  theme_minimal(base_size = 13) +
  theme(panel.grid.major.y = element_blank(),
        strip.text = element_text(face = "bold"))

ggsave("figures/subreddit_top_words.png", comparison, width = 6.6, height = 3.8, dpi = 300)
ggsave("figures/subreddit_top_words.pdf", comparison, width = 6.6, height = 3.8)
