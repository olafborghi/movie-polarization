# Data description

This file describes the data files of the project, where they come from and what could not be shared.

## Overview

| File | Unit | Rows | Shared via |
| --- | --- | --- | --- |
| `R/01_data/raw/movie_data.csv` | movie | 15,999 | repository and OSF |
| `R/01_data/raw/review_data.csv` | review | 5,855,601 | OSF only (844 MB) |
| `python/data/cast_diversity_by_movie.csv` | movie | 12,415 | repository and OSF |
| `python/data/movies_USA_complete_meta.csv` | movie | 15,541 | repository and OSF |

The R scripts read only the first two files. They contain derived scores and public metadata. They contain no review text, no script text and no reviewer names.

`R/01_data/analysis/` is created by the first R script and holds the analysis samples after exclusions. `R/03_output/models/` holds the fitted models after the pipeline has run. Both folders are large and are not part of the repository.

## Sources

- **Movie scripts.** Subtitle transcripts of US movies released between 1930 and 2018 from the Movie Corpus (Davies, 2019). The corpus is licensed and the transcripts are not shared. All movies that could be matched to Rotten Tomatoes were released between 1945 and 2018.
- **Reviews and scores.** Critic and audience reviews, review ratings and the aggregate Tomatometer and Audience Score were collected from Rotten Tomatoes in November and December 2024. At most 2,000 audience reviews were collected per movie.
- **Other ratings.** IMDb and Metacritic scores come from an earlier project on the same set of movies.
- **Model-based ratings.** Plot complexity and cast information were obtained from GPT-4o.

## `movie_data.csv`

One row per movie. Empty fields are missing values.

| Column | Description |
| --- | --- |
| `title`, `year` | Title and release year. |
| `imdb_full` | IMDb identifier. |
| `imdb_score` | IMDb rating multiplied by 10. |
| `metacritic_score` | Metacritic score (0 to 100). |
| `imdb_meta` | `imdb_score` minus `metacritic_score`. |
| `tomatometer_score` | Rotten Tomatoes Tomatometer, the percentage of positive critic reviews. |
| `audience_score` | Rotten Tomatoes Audience Score, the percentage of positive audience ratings. |
| `RTcritic_audience_diff` | `tomatometer_score` minus `audience_score`. This is the movie-level outcome of research question 1. |
| `mean_lexical_diversity` | Lexical diversity of the script, as a standardized score from an earlier project. |
| `analytical_emotional_ratio` | Ratio of analytical to emotional language in the script, as a standardized score from an earlier project. |
| `phrase_complexity` | Syntactic complexity of phrases in the script, as a standardized score from an earlier project. |
| `language_complexity` | Linguistic complexity composite of the three measures above. |
| `movie_care_score`, `movie_fairness_score`, `movie_loyalty_score`, `movie_authority_score`, `movie_sanctity_score` | Moral score of the script for each moral foundation. This is the weighted share of words associated with the foundation per 100 words. |
| `movie_care_sentiment`, `movie_fairness_sentiment`, `movie_loyalty_sentiment`, `movie_authority_sentiment`, `movie_sanctity_sentiment` | Moral sentiment of the script for each foundation. This is the weighted sentiment of the same words per 100 words. |
| `movie_liberal_score`, `movie_liberal_sentiment` | Sum of the care and fairness values. |
| `movie_conservative_score`, `movie_conservative_sentiment` | Sum of the loyalty, authority and sanctity values. |
| `plot_complexity` | Plot complexity rated by GPT-4o (0 to 100). |
| `wiki_complexity` | Plot complexity rated by GPT-4o from the Wikipedia plot summary only. Used in the robustness analyses. |
| `rotten_id` | Rotten Tomatoes identifier of the movie. It links the movie to its reviews. Empty if the movie could not be matched. |
| `critics_vs_audience_empirical` | Mean critic rating minus mean audience rating, computed from the collected reviews on the scale from 1 to 10. |
| `H_contro` | Controversiality index of the audience ratings (Amendola et al., 2015). It is the standard deviation of the ratings divided by its maximum possible value. This is the outcome of research question 2. |
| `movie_year` | Title and year joined by an underscore. |
| `gender_diversity`, `ethnic_diversity` | Cast diversity indices based on the five main characters. A value of 10 means that the share of women, or of non-White actors, equals the share in the US population. |
| `gender_diversity_no_intersect`, `ethnic_diversity_no_intersect` | Proportion of women and proportion of non-White actors among the five main characters. |

The cast diversity columns are explained further in `python/README.md`. They are empty for movies without exactly five fully coded characters. Seven combinations of title and year occur more than once in this file, and their rows carry the same cast scores.

## `review_data.csv`

One row per review. The file contains 5,855,601 reviews after the review-level exclusions (no text after cleaning, no rating, not in English, or a critic rating that could not be converted).

| Column | Description |
| --- | --- |
| `review_id` | Identifier of the review. The numbers have gaps because excluded reviews were removed. |
| `rotten_id` | Rotten Tomatoes identifier of the movie. |
| `creation_date` | Date of the review as shown on Rotten Tomatoes, for example "Apr 20, 2011". |
| `score` | Rating as given by the reviewer. Audience ratings are stars from 0.5 to 5. Critics use various scales. |
| `source` | `audience` or `critics`. |
| `normalized_score` | Rating mapped to a scale from 1 to 10. |
| `review_care_score` to `review_sanctity_score` | Moral score of the review text for each foundation. |
| `review_care_sentiment` to `review_sanctity_sentiment` | Moral sentiment of the review text for each foundation. |
| `review_liberal_score`, `review_liberal_sentiment` | Sum of the care and fairness values. |
| `review_conservative_score`, `review_conservative_sentiment` | Sum of the loyalty, authority and sanctity values. |

The file contains 7,106 reviews of 11 movies that have no row in `movie_data.csv`.

The MD5 checksum of the file is `72fd5970af51ee5b81f8699b8addaa19`.

## `cast_diversity_by_movie.csv`

One row per movie with exactly five fully coded characters. The columns `movie` and `year` identify the movie. The other columns have the same meaning as the cast columns of `movie_data.csv`.

## `movies_USA_complete_meta.csv`

The list of movies with metadata from an earlier project (title, director, year, IMDb identifier, ratings and standardized text measures). The review collection started from this file. Most of its columns are not used in this project, and it does not cover all movies of `movie_data.csv`.

## Data that are not shared

| Data | Reason |
| --- | --- |
| Movie transcripts | Licensed corpus. |
| Review texts, reviewer names and links to critic articles | Content of Rotten Tomatoes and its users. The texts can be collected again with `python/01_collect_reviews.ipynb`. |
| Character-level cast table | Lists named actors with an inferred gender and ethnicity. |
| Raw output of the text analysis software | Contains the transcripts and review texts. |
