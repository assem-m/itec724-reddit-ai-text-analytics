# Regenerate the paper charts from saved results; no analysis rerun needed.
library(ggplot2)
save_figure <- function(path, plot, width, height) {
  ggsave(path, plot, width = width, height = height)
  ggsave(sub(".pdf$", ".png", path), plot, width = width, height = height, dpi = 180)
}
r <- readRDS("results/paper_results.rds")
theme_set(theme_minimal(base_size = 9) + theme(
  panel.grid.major.y = element_blank(), plot.margin = margin(3, 6, 3, 3)))
bar <- function(d, label, value, axis, color) {
  ggplot(d, aes(x = .data[[value]], y = reorder(.data[[label]], .data[[value]]))) +
    geom_col(fill = color, width = .65) + labs(x = axis, y = NULL) +
    scale_x_continuous(n.breaks = 4, labels = scales::label_number(big.mark = ","),
                       expand = expansion(mult = c(0, .07)))
}
save_figure("figures/top_words.pdf", bar(r$words, "word", "n", "Word occurrences", "#245B78"), width = 3.2, height = 1.6)
save_figure("figures/top_tfidf.pdf", bar(r$tfidf, "word", "mean_tfidf", "Mean TF-IDF (base-2 IDF)", "#36776B"), width = 3.2, height = 1.6)
save_figure("figures/top_bigrams.pdf", bar(r$bigrams, "bigram", "n", "Phrase occurrences", "#245B78"), width = 3.2, height = 1.6)
p <- ggplot(r$polarity, aes(type, percent, fill = sentiment)) +
  geom_col(position = position_dodge(.75), width = .65) +
  geom_text(aes(label = sprintf("%.1f%%", percent)), position = position_dodge(.75), vjust = -.4, size = 2.7) +
  scale_fill_manual(values = c(negative = "#AE5843", positive = "#36776B")) +
  scale_y_continuous(limits = c(0, 100)) +
  labs(x = NULL, y = "Share of matches (%)", fill = NULL) +
  theme(legend.position = "bottom", legend.margin = margin(0, 0, 0, 0))
save_figure("figures/polarity.pdf", p, width = 3.2, height = 1.8)
