# Data access

Raw Reddit text and record-level exports are not distributed in this repository.

Source: [Halston Lim, Top Reddit Posts Daily](https://huggingface.co/datasets/hblim/top_reddit_posts_daily), revision `57b6fc46defd0e2d1bc548ca6bd4e9682f274336`.

The existing project snapshot was assembled from 179 daily files and contains 166,425 records. It samples daily top posts and limited comments from r/artificial, r/LocalLLaMA, r/singularity, and r/OpenAI. Observed creation dates run from April 30 through October 26, 2025. This is not a complete Reddit history.

To rerun the analysis, supply the original combined CSV as `data/archive_source.csv`, or set `REDDIT_SOURCE_CSV` to its path. Required columns: `post_id`, `text`, `type`, `subreddit`, and `created_at`. `type` must be `post` or `comment`; `post_id` must identify each record uniquely. UTF-8 text is expected. The existing source SHA-256 is recorded in `results/python_verification.json`.

This portfolio snapshot does not include the archive download/assembly pipeline. Downloading a newer version of the source will not necessarily reproduce the saved results. Review the source dataset's terms before obtaining or reusing its content.
