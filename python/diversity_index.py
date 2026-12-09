#!/usr/bin/env python3
"""Cast diversity indices per movie from the character-level table.

Input
    A character-level CSV with one row per character and the columns movie ("Title, YYYY"),
    "Character Name", "Actor Name", "Character Gender", "Actor Ethnicity" and
    "Role of Character". This is the table written by 02_cast_diversity.ipynb. It is not
    part of the repository.
Output
    A CSV with one row per movie and the columns
    movie, year
    gender_diversity, ethnic_diversity    the two diversity indices
    gender_diversity_no_intersect         proportion of the five characters not coded male
    ethnic_diversity_no_intersect         proportion of the five actors not coded White

Coding
    1. The model marked uncertain answers with "(?)". The mark is removed from gender and
       ethnicity, so that "Male (?)" counts as male.
    2. An answer is missing if it is empty or a placeholder such as "Unknown" or "N/A".
       Gender is also missing if it is not male, female or other. Ethnicity is also missing
       if no group is named ("Various", "Ethnicity for ...").
    3. Characters with a missing answer in any column are dropped. A movie is kept only if
       exactly five characters remain, as preregistered.
    4. The gender category and the ethnic group are the text before the first "(". A
       character counts as diverse on gender if the category is not male, and as diverse on
       ethnicity if the group is not White. A character who is diverse on both is
       intersectional.

Index per movie and dimension
    ((D + 0.25 * I) / n) * (10 / p)
    n is the number of characters (five), D the number of characters who are diverse on the
    dimension, I the number of intersectional characters, and p the share of the group in
    the US population (0.505 for women, 1 - 0.584 for people who are not White alone). A
    value of 10 means that the cast matches the population share. The formula is described
    in docs/Indice_formulas.pdf.

Usage
    python diversity_index.py characters.csv cast_diversity_by_movie.csv
Requires pandas.
"""
import argparse
import re

import pandas as pd

COLUMNS = ["Character Name", "Actor Name", "Character Gender", "Actor Ethnicity", "Role of Character"]
CAST_SIZE = 5
# share of women, and share of people who are not White alone, in the US population
POPULATION_SHARE = {"gender": 0.505, "ethnicity": 1 - 0.584}

UNCERTAINTY_MARKER = re.compile(r"\s*\(\?\)")
PLACEHOLDERS = {"", "unknown", "uncertain", "n/a", "none", "not available", "not applicable"}
GENDER_CATEGORIES = {"male", "female", "other"}
NO_ETHNIC_GROUP = re.compile(r"^(various\b.*|ethnicity for .*)$")
MOVIE_YEAR = r"(?P<movie>.+),\s*(?P<year>\d{4})$"


def read_characters(path):
    """Read the character-level table as text, without automatic missing values."""
    return pd.read_csv(path, dtype=str, keep_default_na=False)


def code_characters(characters):
    """Clean the answers and code every character on gender and ethnicity."""
    df = characters.copy()
    for c in COLUMNS:
        df[c] = df[c].fillna("").astype(str).str.strip()
    for c in ["Character Gender", "Actor Ethnicity"]:
        df[c] = df[c].str.replace(UNCERTAINTY_MARKER, "", regex=True).str.strip()

    df["gender_category"] = df["Character Gender"].str.split("(").str[0].str.strip().str.lower()
    df["ethnic_group"] = df["Actor Ethnicity"].str.split("(").str[0].str.strip().str.lower()

    missing = pd.Series(False, index=df.index)
    for c in COLUMNS:
        missing |= df[c].str.lower().isin(PLACEHOLDERS)
    missing |= ~df["gender_category"].isin(GENDER_CATEGORIES)
    missing |= df["ethnic_group"].isin(PLACEHOLDERS) | df["ethnic_group"].str.match(NO_ETHNIC_GROUP)
    df = df[~missing].copy()

    df["gender_diverse"] = df["gender_category"] != "male"
    df["ethnic_diverse"] = df["ethnic_group"] != "white"
    return df


def diversity_index(n_diverse, n_intersectional, n, dimension):
    """Diversity index of one movie on one dimension ("gender" or "ethnicity")."""
    return round(((n_diverse + 0.25 * n_intersectional) / n) * (10 / POPULATION_SHARE[dimension]), 4)


def movie_diversity_scores(characters):
    """One row per movie with exactly five coded characters."""
    df = code_characters(characters)

    records = []
    for movie, cast in df.groupby("movie"):
        n = len(cast)
        if n != CAST_SIZE:
            continue
        n_gender = int(cast["gender_diverse"].sum())
        n_ethnic = int(cast["ethnic_diverse"].sum())
        n_both = int((cast["gender_diverse"] & cast["ethnic_diverse"]).sum())
        records.append({
            "key": movie,
            "gender_diversity": diversity_index(n_gender, n_both, n, "gender"),
            "ethnic_diversity": diversity_index(n_ethnic, n_both, n, "ethnicity"),
            "gender_diversity_no_intersect": n_gender / n,
            "ethnic_diversity_no_intersect": n_ethnic / n,
        })
    scores = pd.DataFrame.from_records(records)

    title_year = scores["key"].str.extract(MOVIE_YEAR)
    if title_year["movie"].isna().any():
        raise ValueError("movie keys must have the form 'Title, YYYY'")
    scores.insert(0, "movie", title_year["movie"])
    scores.insert(1, "year", title_year["year"].astype(int))
    return scores.drop(columns="key").reset_index(drop=True)


def main():
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("input", help="character-level CSV")
    p.add_argument("output", help="per-movie CSV to write")
    a = p.parse_args()
    scores = movie_diversity_scores(read_characters(a.input))
    scores.to_csv(a.output, index=False)
    print(f"wrote {len(scores)} movies to {a.output}")


if __name__ == "__main__":
    main()
