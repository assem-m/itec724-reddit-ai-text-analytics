# Vector workflow figure: prepared data feed two parallel analyses.
# Rebuild with Rscript draw_framework.R from the assignment7 folder.
library(grid)
dir.create("figures", showWarnings = FALSE)
for (ext in c("pdf", "png")) {
if (ext == "pdf") {
  pdf("figures/framework.pdf", width = 3.2, height = 2.65, family = "Helvetica")
} else {
  png("figures/framework.png", width = 3.2, height = 2.65, units = "in", res = 180)
}
grid.newpage()
box_style <- gpar(fill = "#EFF5F7", col = "#245B78", lwd = 1)
text_style <- gpar(fontsize = 8.5, col = "#17384A", lineheight = 1.08)
box <- function(x, y, width, height, label) {
  grid.roundrect(x, y, width, height, r = unit(.06, "inches"), gp = box_style)
  grid.text(label, x, y, gp = text_style)
}
box(.5, .88, .82, .18, "Reddit posts, comments,\nand metadata")
box(.5, .58, .82, .17, "Clean and prepare\nthe data")
box(.245, .18, .46, .27, "RQ1-RQ3\nWords, TF-IDF, phrases,\nand organization\nmentions")
box(.755, .18, .46, .27, "RQ4\nCompare dictionary\npolarity in posts\nand comments")
arrow_style <- gpar(col = "#245B78", lwd = 1)
head <- arrow(length = unit(.065, "inches"), type = "closed")
# Input records feed preparation.
grid.lines(x = c(.5, .5), y = c(.79, .68), arrow = head, gp = arrow_style)
# Each analysis receives its own direct arrow from preparation.
grid.lines(x = c(.245, .245), y = c(.495, .33), arrow = head, gp = arrow_style)
grid.lines(x = c(.755, .755), y = c(.495, .33), arrow = head, gp = arrow_style)
dev.off()
}
