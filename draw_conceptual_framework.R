# Draw the conceptual framework using the same grid tools as draw_framework.R.
library(grid)

draw_conceptual_framework <- function() {
  grid.newpage()
  box_style <- gpar(fill = "#EFF5F7", col = "#245B78", lwd = 1)
  text_style <- gpar(fontsize = 9, col = "#17384A")
  box <- function(x, y, width, height, label) {
    grid.roundrect(x, y, width, height, r = unit(.06, "inches"), gp = box_style)
    grid.text(label, x, y, gp = text_style)
  }

  box(.25, .84, .43, .18, "Community\nWhich subreddit?")
  box(.75, .84, .43, .18, "Record type\nPost or comment?")
  box(.5, .52, .70, .18, "Language in sampled\nAI-related discussions")
  box(.5, .17, .89, .24, "Observable indicators\nWords and phrases, organization names,\nand dictionary-matched vocabulary")
  grid.lines(c(.25, .40), c(.75, .61), gp = gpar(col = "#245B78"))
  grid.lines(c(.75, .60), c(.75, .61), gp = gpar(col = "#245B78"))
  grid.lines(c(.5, .5), c(.43, .29), gp = gpar(col = "#245B78"))
}

pdf("figures/conceptual_framework.pdf", width = 3.2, height = 2.3, family = "Helvetica")
draw_conceptual_framework()
dev.off()

png("figures/conceptual_framework.png", width = 3.2, height = 2.3,
    units = "in", res = 240)
draw_conceptual_framework()
dev.off()
