# R code for the statistical analyses

This folder contains the analysis scripts, the movie-level input file and the resulting tables and figures. The review-level input file is on OSF. Running the scripts in order reproduces the models, tables and figures of the manuscript and the supplementary materials.

## Requirements

- R 4.6.1 and Quarto 1.10. Other recent versions should work but were not tested.
- Pandoc, which is needed to write the Word tables. It is installed with RStudio. It can also be installed from pandoc.org or with `pandoc::pandoc_install()`.
- The R packages recorded in `renv.lock` (see below).
- 16 GB of memory. The mixed models are fitted on about 4.2 million reviews and need about 10 GB each.
- About one hour for the full run on a recent laptop.
- An internet connection for the figure font (Roboto Condensed). Without it the scripts run and use a fallback font.

### R packages

`renv.lock` records the package versions that produced the results. To install them into a library for this project, start R in this folder, run `renv::restore()` and choose to activate the project when asked. The scripts also run with packages installed in the usual way. `session_info.txt` lists the packages that the scripts load and the versions used in the last full run.

## Data

| File | Content |
| --- | --- |
| `01_data/raw/movie_data.csv` | One row per movie with ratings, script measures, complexity ratings and cast diversity scores. |
| `01_data/raw/review_data.csv` | One row per review with the rating and the moral language scores of the review text. |

`review_data.csv` is too large for the repository. Download it from the OSF project and place it in `01_data/raw/` before running the scripts. `DATA.md` in the repository root describes both files.

## Running the analyses

In a terminal, change to this folder and run the following command.

```bash
Rscript run_all.R
```

`run_all.R` renders the scripts one after the other, each in a fresh R session, and stops if a script fails. A run can be resumed from a given script, for example with `Rscript run_all.R 02a`. Single scripts can also be rendered with `quarto render 02_scripts/<script>.qmd`, as long as the scripts before them have been run.

## Scripts

| Script | Content |
| --- | --- |
| `00_preparations.qmd` | Reads the two input files, applies the exclusion criteria, builds the predictors, standardizes all variables and saves the analysis samples to `01_data/analysis/`. |
| `01a_H1_models.qmd` | Research question 1, hypothesis 1. Models of critic and audience ratings with the moral language of movie scripts. |
| `01b_H1_figures_tables.qmd` | Tables and figures for these models. |
| `02a_H2_models.qmd` | Research question 1, hypothesis 2. Models of critic and audience ratings with the moral language of the reviews. |
| `02b_H2_figures_tables.qmd` | Tables and figures for these models. |
| `03a_H3-H4_models.qmd` | Research question 2, hypotheses 3 and 4. Models of the polarization of audience ratings. |
| `03b_H3-H4_figures_tables.qmd` | Tables and figures for these models. |
| `04a_H5-H6_models.qmd` | Research question 3, hypotheses 5 and 6. Models with cast diversity. |
| `04b_H5-H6_tables.qmd` | Tables for these models. |
| `05a_RQ1_robustness_models.qmd` | Robustness of research question 1 with the plot complexity rating based on Wikipedia summaries. |
| `05b_RQ3_robustness_models.qmd` | Robustness of research question 3 with the proportion of women and of non-White actors in place of the diversity indices. |
| `06a_followup_models.qmd` | Follow-up models of ratings by reviewer type and movie complexity. |
| `_helpers.R` | Settings, fonts, plot themes and functions for saving tables and figures. Sourced by every script. |

Model names are built as follows. The letter gives the type of model. Models named `m` are the preregistered models, which use the difference between liberal and conservative moral foundations or the cast diversity scores. Models named `p` are additional models, most of which use the sum across all five foundations. Models named `r` are robustness models and models named `f` are follow-up models. The first number is the hypothesis. The second number separates groups of models within a hypothesis, for example `m1.1` for the movie-level models and `m1.2` for the review-level models of hypothesis 1. The suffix `a` marks a model without complexity covariates and `b` a model with them. `_score` and `_sentiment` refer to the two moral language measures.

## Outputs

| Location | Content |
| --- | --- |
| `03_output/tables/` | The numbered tables as `.docx` and `.csv`. |
| `03_output/figures/` | The numbered figures as `.svg` and `.png`. |
| `03_output/models/` | The fitted models as `.rds`. These files are large and are available from OSF. |
| `02_scripts/*.html` | One report per script with the model summaries. Some numbers quoted in the text, such as the sample sizes, appear only in these reports. They are available from OSF. |

`outputs_map.csv` lists every table and figure of the paper with its output file and the script that produces it. It also lists the items that are not produced by code in this folder, which are Table 1, Table S12, Figures S1, S7 and S9 and the word clouds of Figure 1.

## Notes on the models

- Outcomes and continuous predictors are standardized, so coefficients are standardized estimates.
- Reviewer type is dummy coded with audiences as the reference group. In the review-level models the coefficient of a predictor is therefore its slope among audiences, and its interaction with reviewer type is the difference between the slope among critics and the slope among audiences.
- Review-level models include random intercepts for movies and random slopes for reviewer type. Models that produce a convergence warning with the default optimizer are fitted with the `bobyqa` optimizer.
- The model of review sentiment by reviewer type (`p2.0a_sentiment`) uses uncorrelated random effects, because the model with correlated random effects is singular.

## How the code was checked

The code was written by the authors. It was then audited with the help of Claude Code (Fable 5.2 and Opus 5.5), which also helped with the documentation and with checks of reproducibility.
