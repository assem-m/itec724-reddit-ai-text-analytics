# Apply the exact labels reviewed in organization_name_decisions.csv.
library(dplyr)

spans <- read.csv("results/organization_spans.csv", na.strings = character())
decisions <- read.csv("organization_name_decisions.csv")
stopifnot(!anyDuplicated(decisions$text),
          all(decisions$text %in% spans$text),
          all(decisions$decision %in% c("keep", "exclude")))

kept <- decisions |> filter(decision == "keep") |> select(text, organization)
stopifnot(all(nzchar(kept$organization)))
ranking <- spans |>
  inner_join(kept, by = "text") |>
  group_by(organization) |>
  summarise(mentions = n(), records = n_distinct(doc_id), .groups = "drop") |>
  arrange(desc(mentions), organization)

stopifnot(nrow(ranking) > 0, all(ranking$records <= ranking$mentions))
write.csv(ranking, "results/organizations_reviewed.csv", row.names = FALSE)
