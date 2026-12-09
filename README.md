# Moral language, plot complexity and disagreement about movies

This repository contains the code and the shareable data for a preregistered study of disagreement about movies. The study relates the moral language of about 10,000 movie scripts and about 6 million Rotten Tomatoes reviews to two outcomes. The first is the difference between the ratings of professional critics and general audiences. The second is the polarization of ratings within the general audience. Plot complexity and linguistic complexity serve as non-political points of comparison.

## Contents

| Path | Content |
| --- | --- |
| `R/` | Statistical analyses with scripts, input data, tables and figures. See `R/README.md`. |
| `python/` | Data collection and preparation with notebooks, scripts and small data files. See `python/README.md`. |
| `DATA.md` | Description of all data files and their columns, and of the data that cannot be shared. |

## Reproducing the results

1. Download `review_data.csv` from the OSF project and place it in `R/01_data/raw/`. The file is too large for this repository.
2. Install R, Quarto, Pandoc and the R packages recorded in `R/renv.lock`.
3. Run `Rscript run_all.R` from the `R` folder.

The run takes about one hour on a recent laptop and needs 16 GB of memory. It writes the tables to `R/03_output/tables/` and the figures to `R/03_output/figures/`. `R/outputs_map.csv` links each table and figure of the paper to its output file and script. The fitted models and the report written by each script are large and are available from the OSF project.

The analyses start from two data files with derived scores. The notebooks in `python/` document how these files were produced. They cannot be re-run from this repository alone, because some of their inputs cannot be shared.

## What is not included

- **Movie transcripts.** They come from a licensed corpus and cannot be redistributed.
- **Review texts and reviewer names.** Only ratings, dates and scores derived from the texts are shared.
- **Character-level cast information.** It lists named actors with an inferred gender and ethnicity. Only scores per movie are shared.
- **Steps without code.** The moral language scores were computed in the LIWC-22 desktop application, and a few preparation steps have no script. `python/README.md` lists them.
- **Items of the paper without analysis code.** These are Table 1, Table S12, Figures S1, S7 and S9 and the word clouds of Figure 1.

## References

- Amendola, L., Marra, V., & Quartin, M. (2015). The evolving perception of controversial movies. Palgrave Communications, 1, 15038.
- Davies, M. (2019). The Movie Corpus. https://www.english-corpora.org/movies/
- Hopp, F. R., Fisher, J. T., Cornell, D., Huskey, R., & Weber, R. (2021). The extended Moral Foundations Dictionary (eMFD). Behavior Research Methods, 53, 232-246.

## How the code was checked

The code was written by the authors. It was then audited with the help of Claude Code (Fable 5.2 and Opus 5.5), which also helped with the documentation and with checks of reproducibility.
