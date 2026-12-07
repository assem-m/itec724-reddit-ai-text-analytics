# How Discussions About AI Differ Across Four Subreddits

ITEC 724 final project by Assem Mendygaziyeva. This project compares language in 165,589 archived posts and comments from r/artificial, r/LocalLLaMA, r/singularity, and r/OpenAI.

## What the analysis found

- The cleaned word *ai* ranked first in three communities. In r/LocalLLaMA, *model* and *models* led at 16.0 and 13.8 occurrences per 1,000 cleaned words. The pooled ranking hides that difference.
- The five leading pooled words were *ai*, *model*, *models*, *people*, and *time*. With average TF-IDF, *gpt* took the place of *time*.
- *llama cpp* appeared 4,178 times across 2,876 records. One post accounted for all 3,692 occurrences of *zop zop*. Removing it preserved the order of the other four leading phrases.
- Among eight company names retained after context review, OpenAI led with 2,168 mentions across 1,813 records, followed by AMD with 1,171 mentions across 880 records.
- Positive words made up 64.2% of Bing dictionary matches in posts and 63.1% in comments. The denominator is all positive and negative dictionary matches for each group.

![Five leading cleaned words per subreddit, with rates per 1,000 cleaned words](figures/subreddit_top_words.png)

## Repository contents

- [Methods and checks](docs/methods.md) explains the research design, verification, limitations, and AI use.
- [Data source and required schema](data/README.md) identifies the archived source and how to supply it locally.
- [Results](results/) contains aggregate tables, including [the subreddit comparison](results/top_words_by_subreddit.csv), [phrase sensitivity check](results/bigrams_without_repeated_post.csv), and [screened organization counts](results/organizations_reviewed.csv).
- [Figures](figures/) contains the paper charts, conceptual framework, and analysis workflow.
- The R and Python scripts at the repository root cover cleaning, counting, visualization, and verification.

## Reproduce

Run commands from the repository root. To regenerate the pooled charts and diagrams from saved outputs:

```sh
Rscript plot_results.R
Rscript draw_framework.R
Rscript draw_conceptual_framework.R
```

For a full rerun, supply the original snapshot as described in [the data instructions](data/README.md). The R packages used include `dplyr`, `tidyr`, `tidytext`, `stringr`, `ggplot2`, `tm`, `slam`, `scales`, `spacyr`, and `reticulate`. Configure `spacyr` with a Python environment that has spaCy and the `en_core_web_sm` model. The extraction run used English model version 3.8.0.

```sh
Rscript analyze_reddit.R
python3 verify_words.py
Rscript compare_subreddits.R
Rscript review_phrases.R
Rscript check_phrase_repetition.R
Rscript extract_organizations.R
Rscript review_organizations.R
Rscript summarize_organizations.R
```

The project uses a fixed sample of daily top posts and a limited set of comments. The public release includes code, aggregate results, and figures. Source text and record-level outputs remain local.
