# Shared settings and helper functions for the analysis scripts.
# Every script sources this file after loading its packages:
#   source(here::here("02_scripts", "_helpers.R"))


# Session settings ---------------------------------------------------------------

Sys.setenv(LANG = "en")                        # error messages in English
invisible(Sys.setlocale("LC_TIME", "C"))       # English month names when review dates are parsed
options(digits = 3, width = 90, scipen = 999)  # printing; no scientific notation


# Fonts --------------------------------------------------------------------------

# Figures use Roboto Condensed from Google Fonts, rendered with showtext. If the
# font cannot be downloaded (no network), Liberation Sans, which ships with the
# sysfonts package, is registered under the same name, so that the code runs
# unchanged and only the typeface of the figures differs.
setup_fonts <- function() {
  ok <- tryCatch({
    sysfonts::font_add_google(name = "Roboto Condensed", family = "Roboto Condensed")
    TRUE
  }, error = function(e) FALSE)
  if (!ok) {
    lib_font <- function(f) system.file("fonts", f, package = "sysfonts")
    sysfonts::font_add("Roboto Condensed",
                       regular    = lib_font("LiberationSans-Regular.ttf"),
                       bold       = lib_font("LiberationSans-Bold.ttf"),
                       italic     = lib_font("LiberationSans-Italic.ttf"),
                       bolditalic = lib_font("LiberationSans-BoldItalic.ttf"))
    message("Roboto Condensed could not be downloaded; figures use Liberation Sans instead.")
  }
  showtext::showtext_auto()
  showtext::showtext_opts(dpi = 300)
  invisible(ok)
}


# Colours ------------------------------------------------------------------------

col_cr_dark    <- "#023e8a"   # critics
col_cr_light   <- "#6FAADB"
col_au_dark    <- "#dc2f02"   # audiences
col_au_light   <- "#FF8C42"
col_diff_dark  <- "#c9184a"   # critic-audience difference
col_diff_light <- "#D64570"


# Themes -------------------------------------------------------------------------

DEFAULT_FONT <- "Roboto Condensed"
BASE_WIDTH   <- 8
BASE_HEIGHT  <- 6

# From ggplot2 4.0 on, geom_text() and annotate() take the theme's base font family.
# Earlier versions used the device default. This theme element keeps that
# behaviour, so that annotations in the figures do not depend on the ggplot2 version.
geom_font_reset <- function() {
  if (utils::packageVersion("ggplot2") >= "4.0.0") {
    ggplot2::theme(geom = ggplot2::element_geom(family = ""))
  } else {
    ggplot2::theme()
  }
}

# Scale factor for text sizes, based on the plot dimensions
calculate_scale <- function(scale = 1, width = NULL, height = NULL) {
  if (!is.null(width) && !is.null(height)) {
    if (width <= 0 || height <= 0) {
      warning("Width and height must be positive. Using default scale.")
      return(scale)
    }
    auto_scale <- sqrt((width / BASE_WIDTH) * (height / BASE_HEIGHT))
    return(scale * auto_scale)
  }
  return(scale)
}

# Clean minimal theme (figures of RQ1 and the follow-up analyses)
theme_clean <- function(scale = 1, width = NULL, height = NULL) {
  final_scale <- calculate_scale(scale, width, height)

  ggplot2::theme_minimal(base_family = DEFAULT_FONT) +
    ggplot2::theme(
      # grid and panel
      panel.grid.minor = ggplot2::element_blank(),
      panel.grid.major = ggplot2::element_blank(),
      panel.background = ggplot2::element_blank(),
      panel.border = ggplot2::element_blank(),
      panel.spacing.y = ggplot2::unit(10, "pt"),
      # facet strips
      strip.text = ggplot2::element_text(face = "bold", size = 13 * final_scale, hjust = 0.5,
                                         margin = ggplot2::margin(t = 5, b = 5)),
      strip.background = ggplot2::element_rect(fill = "grey98", color = "#737373", linewidth = 0.5),
      # titles
      plot.title = ggplot2::element_text(face = "bold", size = 16 * final_scale, hjust = 0,
                                         margin = ggplot2::margin(b = 5)),
      plot.subtitle = ggplot2::element_text(size = 13 * final_scale, hjust = 0,
                                            margin = ggplot2::margin(b = 10)),
      plot.caption = ggplot2::element_text(size = 10 * final_scale, hjust = 1, color = "grey50"),
      # axes
      axis.title.x = ggplot2::element_text(hjust = 0.5, size = 14 * final_scale, margin = ggplot2::margin(t = 2)),
      axis.title.y = ggplot2::element_text(hjust = 0.5, size = 14 * final_scale, margin = ggplot2::margin(r = 2)),
      axis.text.x = ggplot2::element_text(size = 14 * final_scale, color = "grey20"),
      axis.text.y = ggplot2::element_text(size = 14 * final_scale, color = "grey20"),
      axis.line = ggplot2::element_line(color = "#737373", linewidth = 0.5),
      axis.ticks = ggplot2::element_line(color = "#737373", linewidth = 0.3),
      # legend
      legend.text = ggplot2::element_text(size = 12 * final_scale),
      legend.title = ggplot2::element_text(size = 14 * final_scale, face = "bold"),
      legend.position = "bottom",
      legend.box.margin = ggplot2::margin(t = 8 * final_scale),
      legend.margin = ggplot2::margin(0, 0, 0, 0),
      legend.background = ggplot2::element_blank(),
      legend.key = ggplot2::element_blank(),
      # margins and background
      plot.margin = ggplot2::unit(rep(5 * final_scale, 4), "pt"),
      plot.background = ggplot2::element_blank()
    ) +
    geom_font_reset()
}

# Base theme (figures of RQ2)
base_theme <- function() {
  ggplot2::theme_minimal(base_family = DEFAULT_FONT) +
    ggplot2::theme(
      # no grid lines
      panel.grid.minor = ggplot2::element_blank(),
      panel.grid.major = ggplot2::element_blank(),
      # facet strips
      strip.text = ggplot2::element_text(family = DEFAULT_FONT, face = "bold", size = ggplot2::rel(0.75),
                                         hjust = 0, margin = ggplot2::margin(b = 5, t = 5)),
      strip.background = ggplot2::element_rect(fill = "grey90", color = NA),
      # title
      plot.title = ggplot2::element_text(family = DEFAULT_FONT, face = "bold", size = 16, hjust = 0,
                                         margin = ggplot2::margin(b = 5)),
      # axes
      axis.title.x = ggplot2::element_text(hjust = 0.5, size = 16, margin = ggplot2::margin(t = 2)),
      axis.title.y = ggplot2::element_text(hjust = 0.5, size = 16, margin = ggplot2::margin(r = 2)),
      axis.text.x = ggplot2::element_text(size = 16, color = "grey20"),
      axis.text.y = ggplot2::element_text(size = 16, color = "grey20"),
      axis.line = ggplot2::element_line(color = "grey20", linewidth = 0.5),
      axis.ticks = ggplot2::element_line(color = "grey20", linewidth = 0.5),
      axis.ticks.length = ggplot2::unit(4, "pt"),
      # legend
      legend.text = ggplot2::element_text(size = 16),
      legend.title = ggplot2::element_text(size = 16, face = "bold"),
      legend.key = ggplot2::element_blank(),
      legend.margin = ggplot2::margin(t = 2),
      # backgrounds
      panel.background = ggplot2::element_blank(),
      plot.background = ggplot2::element_blank(),
      panel.border = ggplot2::element_blank(),
      # margins
      plot.margin = ggplot2::unit(c(10, 10, 10, 10), "pt")
    ) +
    geom_font_reset()
}


# Output helpers -----------------------------------------------------------------

# PNG version of a figure, rendered with ragg on a white background.
# px_width / px_height give the size in pixels (default 192 px per inch).
save_png <- function(plot, file, width, height, px_width = 192 * width,
                     px_height = round(px_width * height / width)) {
  dpi <- max(px_width / width, px_height / height) + 1e-4
  showtext::showtext_opts(dpi = dpi)
  on.exit(showtext::showtext_opts(dpi = 300), add = TRUE)
  ggplot2::ggsave(filename = file, plot = plot, width = width, height = height, dpi = dpi,
                  device = ragg::agg_png, bg = "white")
  invisible(file)
}

# Save a figure as SVG and as PNG. `file` is the path without extension.
save_figure <- function(plot, file, width, height, px_width = 192 * width) {
  ggplot2::ggsave(filename = paste0(file, ".svg"), plot = plot, width = width, height = height, dpi = 300)
  save_png(plot, paste0(file, ".png"), width = width, height = height, px_width = px_width)
  invisible(file)
}

# Save a table as .docx and as .csv. The csv is read back from the docx,
# so that both files hold the same cell text.
save_table <- function(tab, file) {
  if (!pandoc::pandoc_available()) {
    stop("Pandoc was not found. It is needed to write the Word tables. ",
         "Install it from https://pandoc.org or with pandoc::pandoc_install().")
  }
  tinytable::save_tt(tab, file, overwrite = TRUE)
  html <- tempfile(fileext = ".html")
  pandoc::pandoc_convert(file = file, from = "docx", to = "html", output = html)
  doc <- xml2::read_html(html, encoding = "UTF-8")
  rows <- xml2::xml_find_all(xml2::xml_find_first(doc, "//table"), ".//tr")
  cells <- lapply(rows, function(r) trimws(xml2::xml_text(xml2::xml_find_all(r, "./th|./td"))))
  n_col <- max(lengths(cells))
  cells <- do.call(rbind, lapply(cells, function(x) c(x, rep("", n_col - length(x)))))
  utils::write.table(cells, sub("\\.docx$", ".csv", file), sep = ",", row.names = FALSE,
                     col.names = FALSE, qmethod = "double", fileEncoding = "UTF-8")
  unlink(html)
  invisible(tab)
}
