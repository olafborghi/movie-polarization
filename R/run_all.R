# Run the full R pipeline: render every analysis script with the Quarto CLI, one fresh R process per
# script, in the order below. The run stops at the first script that fails.
#
# Usage (from this folder, the project root):
#   Rscript run_all.R                         # all scripts
#   Rscript run_all.R 02a_H2_models.qmd       # resume from a given script (name or number, e.g. 02a)
#
# Needs R, Quarto and the packages in renv.lock. The mixed models need about 10 GB of memory;
# the full run takes about one hour. At the end, session_info.txt records the R and package versions.

scripts <- c(
  "00_preparations.qmd",
  "01a_H1_models.qmd",
  "01b_H1_figures_tables.qmd",
  "02a_H2_models.qmd",
  "02b_H2_figures_tables.qmd",
  "03a_H3-H4_models.qmd",
  "03b_H3-H4_figures_tables.qmd",
  "04a_H5-H6_models.qmd",
  "04b_H5-H6_tables.qmd",
  "05a_RQ1_robustness_models.qmd",
  "05b_RQ3_robustness_models.qmd",
  "06a_followup_models.qmd"
)

# the project root is the folder of this file (it holds movie_analysis.Rproj)
if (!file.exists("movie_analysis.Rproj")) stop("Run this file from the folder that contains movie_analysis.Rproj.")
script_dir <- file.path("02_scripts")

# optional argument: start from a given script
args <- commandArgs(trailingOnly = TRUE)
start <- 1
if (length(args) > 0) {
  start <- which(startsWith(scripts, sub("\\.qmd$", "", args[1])))
  if (length(start) != 1) stop("Unknown or ambiguous script: ", args[1])
}

stamp <- function() format(Sys.time(), "%Y-%m-%d %H:%M:%S")
t_all <- Sys.time()

for (s in scripts[start:length(scripts)]) {
  cat(sprintf("[%s] start  %s\n", stamp(), s))
  t0 <- Sys.time()
  status <- system2("quarto", c("render", shQuote(file.path(script_dir, s))))
  minutes <- as.numeric(difftime(Sys.time(), t0, units = "mins"))
  if (!identical(status, 0L) && !identical(status, 0)) {
    cat(sprintf("[%s] FAILED %s (exit status %s) after %.1f min\n", stamp(), s, status, minutes))
    cat(sprintf("Fix the error, then resume with: Rscript run_all.R %s\n", s))
    quit(save = "no", status = 1)
  }
  cat(sprintf("[%s] done   %s (%.1f min)\n", stamp(), s, minutes))
}

cat(sprintf("[%s] all scripts done (%.1f min)\n", stamp(),
            as.numeric(difftime(Sys.time(), t_all, units = "mins"))))

# R version and versions of the packages the scripts attach (no paths)
pkgs <- c("here", "tidyverse", "dplyr", "tidyr", "ggplot2", "datawizard", "lme4", "lmerTest",
          "marginaleffects", "modelsummary", "tinytable", "pandoc", "ggdist", "patchwork", "showtext",
          "sysfonts", "broom", "broom.mixed", "hrbrthemes", "corrplot", "ragg", "svglite", "xml2",
          "knitr", "rmarkdown", "Matrix")
versions <- vapply(pkgs, function(p) tryCatch(as.character(packageVersion(p)), error = function(e) "not installed"),
                   character(1))
quarto_version <- tryCatch(system2("quarto", "--version", stdout = TRUE), error = function(e) "unknown")
writeLines(c(
  paste("Run finished:", format(Sys.Date())),
  paste("R:", R.version.string),
  paste("Platform:", R.version$platform),
  paste("Quarto:", quarto_version[1]),
  "",
  "Packages:",
  sprintf("  %-16s %s", pkgs, versions)
), "session_info.txt")
cat("Wrote session_info.txt\n")
