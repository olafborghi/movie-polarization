# Python code for data collection and preparation

This folder documents how the data were collected and prepared. The statistical analyses are in the `R` folder. They start from two data files, `R/01_data/raw/movie_data.csv` in this repository and `review_data.csv` on OSF.

The notebooks are shared as a record of the procedure. Most of them cannot be re-run from this folder alone, because they call external services (the OpenAI API, Rotten Tomatoes pages, Google search) and read files that cannot be shared, such as movie transcripts and review texts. All stored outputs were removed from the notebooks for the same reason.

## Notebooks

| Notebook | What it does |
| --- | --- |
| `01_collect_reviews.ipynb` | Matches each movie to its Rotten Tomatoes page, collects critic reviews and up to 2,000 audience reviews per movie, cleans the review text, detects the language of each review and applies the review-level exclusions. |
| `02_cast_diversity.ipynb` | Asks GPT-4o for the five main characters of each movie with actor, gender and ethnicity, and computes a gender and an ethnic diversity index per movie. |
| `03_plot_complexity.ipynb` | Asks GPT-4o to rate the plot complexity of each movie on a scale from 0 to 100. |
| `04_script_measures.ipynb` | Selects the script-level variables and builds the linguistic complexity composite from lexical diversity, phrase complexity and the ratio of analytical to emotional language. |
| `05_prepare_data.ipynb` | Merges the movie-level and review-level sources, maps all ratings to a scale from 1 to 10, applies the exclusion criteria and computes the controversiality index. |

Notebooks 02 and 03 read the API key from the environment variable `OPENAI_API_KEY`. All notebooks read and write files in their working directory, under the file names used when the data were collected.

## Scripts

| Script | What it does |
| --- | --- |
| `diversity_index.py` | Computes the diversity indices per movie from the character-level table. `02_cast_diversity.ipynb` calls this script. |
| `add_cast_diversity.py` | Writes the cast diversity columns into the movie table used by the R scripts. |

Each script explains its input, output and options when called with `--help`.

## Data in this folder

| File | Content |
| --- | --- |
| `data/cast_diversity_by_movie.csv` | Cast diversity scores for 12,415 movies. |
| `data/movies_USA_complete_meta.csv` | The list of movies with metadata from an earlier project. Notebook 01 starts from this file. |
| `docs/Indice_formulas.pdf` | Formulas of the controversiality index and the diversity index. |

`DATA.md` in the repository root describes all data files and their columns.

## Cast diversity scores

The diversity index compares the share of women, or of non-White actors, among the five main characters of a movie with the share of that group in the US population. A value of 10 means that the cast matches the population share. A character who is both female and non-White adds a further 0.25 to each index. `docs/Indice_formulas.pdf` gives the formula.

The scores are computed as follows.

1. GPT-4o marked uncertain answers with "(?)". These answers are counted under the category given, so that "Male (?)" counts as male.
2. Placeholder answers such as "Unknown" or "N/A" are treated as missing.
3. Only movies with exactly five fully coded characters receive a score, as preregistered. This applies to 12,415 of the 12,971 movies with cast information.

The columns `gender_diversity_no_intersect` and `ethnic_diversity_no_intersect` hold the proportion of women and of non-White actors among the five characters. They are used in the robustness analyses.

The character-level table is not shared. `data/cast_diversity_by_movie.csv` holds the scores that notebook 02 writes. `add_cast_diversity.py` writes the scores into the movie table. The movie table in `R/01_data/raw/` already contains them, so this step is only needed after the scores have been recomputed.

## Steps that have no code in this folder

- **Moral language.** Scripts and reviews were scored in the LIWC-22 desktop application with the extended Moral Foundations Dictionary (Hopp et al., 2021) loaded as a weighted dictionary. The moral score is the weighted share of moral words per 100 words. The moral sentiment is the weighted sentiment of these words per 100 words.
- **Lexical diversity and phrase complexity.** These measures come from an earlier project and were computed with the `lexicalrichness` package and with TAASSC. Notebook 04 reads them from a file that also contains the movie transcripts.
- **Plot complexity from Wikipedia summaries.** The second complexity rating used in the robustness analyses was produced with a modified prompt that received only the Wikipedia plot summary of each movie.
- **Final merge.** The two files read by the R scripts were assembled from the outputs of notebook 05 and the steps above. This last step renamed columns and added the Wikipedia-based rating. It also applied the language exclusion of the paper. All reviews classified as non-English were removed, whereas notebook 05 removes only those classified with a confidence above 0.70.
- **Word clouds in Figure 1.** The notebook that draws them reads the movie transcripts and is not included.

## Requirements

Python 3 and the packages in `requirements.txt`. The two scripts need only pandas or the standard library. From the repository root, the packages are installed as follows.

```bash
pip install -r python/requirements.txt
```

Notebook 01 also needs the spaCy model `en_core_web_sm`, the fastText language model `lid.176.bin` and the NLTK corpora `stopwords` and `wordnet`.

## How the code was checked

The code was written by the authors. It was then audited with the help of Claude Code (Fable 5.2 and Opus 5.5), which also helped with the documentation and with checks of reproducibility.
