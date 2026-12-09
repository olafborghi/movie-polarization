#!/usr/bin/env python3
"""Write the cast diversity scores into the movie table.

Input
    --diversity   cast diversity scores per movie (default: python/data/cast_diversity_by_movie.csv)
                  columns: movie, year, gender_diversity, ethnic_diversity,
                  gender_diversity_no_intersect, ethnic_diversity_no_intersect
    --movies      movie table with at least the columns title and year
                  (default: R/01_data/raw/movie_data.csv)
Output
    --output      the movie table with the four cast diversity columns filled in
                  (default: overwrite --movies)

Movies are matched on title and year with a left merge. Every row of the movie table is
kept in its order, and rows without a match get empty fields, which R and pandas read as
missing. Existing cast diversity columns are overwritten in place, and missing ones are
appended at the end. All other columns are copied unchanged as text, and the quoting and
line endings of the input are kept, so running the script twice gives the same file.

Run from the repository root:
    python python/add_cast_diversity.py
Standard library only.
"""
import argparse
import csv
import io
import os

SCORE_COLUMNS = ["gender_diversity", "ethnic_diversity",
                 "gender_diversity_no_intersect", "ethnic_diversity_no_intersect"]
MISSING = ("", "NA")


def read_diversity(path):
    """Return {title_year: {column: value}} with missing values as empty strings."""
    with open(path, newline="", encoding="utf-8") as f:
        rows = list(csv.DictReader(f))
    table = {}
    for r in rows:
        key = r["movie"] + "_" + r["year"]
        if key in table:
            raise ValueError(f"duplicate movie and year in {path}: {key!r}")
        table[key] = {c: ("" if r[c] in MISSING else r[c]) for c in SCORE_COLUMNS}
    return table


def add_cast_diversity(movies_path, diversity_path, output_path):
    with open(movies_path, newline="", encoding="utf-8") as f:
        text = f.read()
    first_line = text.split("\n", 1)[0]
    line_end = "\r\n" if first_line.endswith("\r") else "\n"
    rows = list(csv.reader(io.StringIO(text, newline="")))
    header, body = rows[0], rows[1:]

    for c in SCORE_COLUMNS:
        if c not in header:
            header.append(c)
            for r in body:
                r.append("")
    if len(set(header)) != len(header):
        raise ValueError("duplicate column names in the movie table")
    i_title, i_year = header.index("title"), header.index("year")
    targets = [(c, header.index(c)) for c in SCORE_COLUMNS]

    diversity = read_diversity(diversity_path)
    matched = 0
    for r in body:
        d = diversity.get(r[i_title] + "_" + r[i_year])
        matched += d is not None
        for c, i in targets:
            r[i] = d[c] if d else ""

    buf = io.StringIO(newline="")
    writer = csv.writer(buf, lineterminator=line_end)
    writer.writerow(header)
    writer.writerows(body)
    with open(output_path, "w", newline="", encoding="utf-8") as f:
        f.write(buf.getvalue())
    print(f"{len(body)} movie rows, {matched} matched to the diversity file; wrote {output_path}")


def main():
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("--diversity", default=os.path.join("python", "data", "cast_diversity_by_movie.csv"))
    p.add_argument("--movies", default=os.path.join("R", "01_data", "raw", "movie_data.csv"))
    p.add_argument("--output", default=None, help="default: overwrite --movies")
    a = p.parse_args()
    add_cast_diversity(a.movies, a.diversity, a.output or a.movies)


if __name__ == "__main__":
    main()
