# Helpers of the report tests (test-report-*.R).

# Skip a test that knits a report when what it needs is missing.
skip_if_no_knit <- function() {
  testthat::skip_on_cran()
  testthat::skip_if_not_installed("knitr")
  testthat::skip_if_not_installed("rmarkdown")
  testthat::skip_if_not_installed("ggplot2")
  testthat::skip_if_not_installed("tinytable")
}

# Names of the functions called in an R script or in the R chunks of a
# Quarto file.
template_calls <- function(file) {
  lines <- readLines(file, warn = FALSE, encoding = "UTF-8")
  if (grepl("\\.qmd$", file)) {
    inside <- cumsum(grepl("^```", lines)) %% 2 == 1
    lines <- lines[inside & !grepl("^```|^#\\|", lines)]
  }
  data <- utils::getParseData(parse(text = lines, keep.source = TRUE))
  unique(data$text[data$token == "SYMBOL_FUNCTION_CALL"])
}

# Knit `report` ("readiness" or "results") of `lang` on hces_example in a
# temporary folder, as Quarto would (no echo, errors stop the knit), after
# appending `append` (lines of R) to _inputs.R and removing the files
# named in `remove`. Returns the Markdown as one string, the exhibit
# registry (`tables`, `figures`), the folder and the environment of the
# knit.
knit_report <- function(lang, report, append = NULL, remove = NULL,
                        envir = parent.frame()) {
  dir <- withr::local_tempdir(.local_envir = envir)
  use_report_template(dir, lang)
  if (!is.null(append)) {
    cat(append, file = file.path(dir, "_inputs.R"), sep = "\n", append = TRUE)
  }
  unlink(file.path(dir, remove))
  withr::local_dir(dir)
  withr::local_options(knitr.kable.NA = NULL)
  old <- knitr::opts_chunk$get()
  withr::defer(knitr::opts_chunk$restore(old))
  knitr::opts_chunk$set(echo = FALSE, error = FALSE, warning = FALSE,
                        fig.path = file.path(dir, "figure", ""))
  env <- new.env(parent = globalenv())
  qmd <- paste0(report, ".qmd")
  env$params <- rmarkdown::yaml_front_matter(qmd)$params
  md <- paste0(report, ".md")
  knitr::knit(qmd, md, quiet = TRUE, envir = env)
  list(md = paste(readLines(md, encoding = "UTF-8"), collapse = "\n"),
       tables = env$tables, figures = env$figures, dir = dir, env = env)
}

# Text of a Markdown string without its HTML comments.
strip_comments <- function(md) {
  gsub("<!--.*?-->", "", md)
}

# Names of the packages a script, or the R chunks of a Quarto file, call as
# `pkg::fun`.
template_packages <- function(file) {
  lines <- readLines(file, warn = FALSE, encoding = "UTF-8")
  if (grepl("\\.qmd$", file)) {
    inside <- cumsum(grepl("^```", lines)) %% 2 == 1
    lines <- lines[inside & !grepl("^```|^#\\|", lines)]
  }
  data <- utils::getParseData(parse(text = lines, keep.source = TRUE))
  unique(data$text[data$token == "SYMBOL_PACKAGE"])
}

# Packages a file of inst/report may call without a declaration: the ones
# shipped with R, and the package itself.
base_packages <- c("base", "compiler", "datasets", "graphics", "grDevices",
                   "grid", "methods", "parallel", "splines", "stats",
                   "stats4", "tcltk", "tools", "utils", "hcesfort")

# Packages the DESCRIPTION declares, read from the tree under test (a check
# and `devtools::test()` both leave `DESCRIPTION` two folders above the
# tests) and, failing that, from the installed package.
declared_packages <- function() {
  file <- testthat::test_path("..", "..", "DESCRIPTION")
  fields <- NULL
  if (file.exists(file)) {
    d <- read.dcf(file)[1, ]
    fields <- unname(d[c("Depends", "Imports", "LinkingTo", "Suggests")])
  } else {
    d <- utils::packageDescription("hcesfort")
    if (is.list(d)) {
      fields <- unlist(d[c("Depends", "Imports", "LinkingTo", "Suggests")])
    }
  }
  fields <- fields[!is.na(fields)]
  out <- trimws(sub("\\(.*", "", unlist(strsplit(paste(fields,
                                                        collapse = ","), ","))))
  out[nzchar(out)]
}
