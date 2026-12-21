# The vocabulary of the code, in the reader's report (docs/k2-another-optic.md,
# level 1). A term or a label that carries `code()`, a `$` of an internal
# object or an HTML tag lands in the page exactly as written: the renderer
# prints it, it does not interpret it. This test reads the CSVs and never
# knits, so it costs milliseconds and covers the branches that the published
# example cannot reach.
#
# Scope: the scripts that `results.qmd` sources and the readiness report does
# not. The readiness report speaks to the analyst and may name the machinery
# ("fill these values with `fill_composition()`", "energy_action = exclude");
# the results report speaks to the reader and may not.

# The scripts only the results report sources, and the text they contain.
# A code counts as reader-facing when the template names it with quotes:
# `term("no_energy", "sentence")`. A code built with `paste0()` is out of
# reach of this test, and that is deliberate: those belong to the readiness
# report today (see the comment above).
results_text <- function(root) {
  qmd <- file.path(root, "en", "results.qmd")
  lines <- readLines(qmd, warn = FALSE)
  sourced <- grep('source\\("', lines, value = TRUE)
  files <- sub('.*source\\("([^"]+)".*', "\\1", sourced)
  shared <- c("_inputs.R", "_chain.R", "_tables.R", "_figures.R", "_exhibits.R")
  own <- setdiff(files, shared)
  # The report itself prints terms inline, so it is part of its vocabulary.
  text <- paste(c(lines, unlist(lapply(file.path(root, own), readLines))),
                collapse = "\n")
  list(files = own, text = text)
}

# What a reader would see as code if the renderer printed it.
vocabulary_rules <- c(
  backtick = "`",
  call = "[A-Za-z_][A-Za-z0-9_.]*\\(\\)",
  internal = "[A-Za-z0-9_.]\\$",
  tag = "</?[A-Za-z][A-Za-z0-9]*[ />]"
)

test_that("the results report prints no code, in either language", {
  root <- system.file("report", package = "hcesfort")
  scope <- results_text(root)
  # Anti-vacuity: the scope is the four scripts, and it is not empty.
  expect_true(all(c("_results.R", "_coverage.R", "_scenarios.R", "_upper.R")
                  %in% scope$files))
  expect_match(scope$text, "no_energy", fixed = TRUE)

  leaks <- character(0)
  checked <- list()
  for (lang in c("en", "es")) {
    for (file in c("terms.csv", "labels.csv")) {
      x <- read_labels(file.path(root, lang, file))
      cells <- data.frame(code = x$code, text = x$label,
                          stringsAsFactors = FALSE)
      if ("short_label" %in% names(x) && any(!is.na(x$short_label))) {
        cells <- rbind(cells, data.frame(code = x$code,
                                         text = x$short_label))
      }
      reader <- vapply(cells$code, function(k) {
        grepl(paste0('"', k, '"'), scope$text, fixed = TRUE)
      }, logical(1))
      cells <- cells[reader & !is.na(cells$text), , drop = FALSE]
      checked[[paste(lang, file)]] <- unique(cells$code)
      for (i in seq_len(nrow(cells))) {
        for (rule in names(vocabulary_rules)) {
          if (grepl(vocabulary_rules[[rule]], cells$text[[i]])) {
            leaks <- c(leaks, paste0(lang, "/", file, " ", cells$code[[i]],
                                     ": ", rule))
          }
        }
      }
    }
  }
  expect_identical(leaks, character(0))
  # The two languages hold the same vocabulary: a code in one and not the
  # other is a missing translation, not a leak.
  expect_identical(
    sort(checked[["es terms.csv"]]), sort(checked[["en terms.csv"]])
  )
  expect_identical(
    sort(checked[["es labels.csv"]]), sort(checked[["en labels.csv"]])
  )
})

# The rule, on strings it must catch and strings it must leave alone: a lint
# that matches nothing passes for the wrong reason.
test_that("the vocabulary rules tell prose from code", {
  hits <- c("`choices$energy` is empty.",
            "fill these values with `fill_composition()` before reading.",
            "the value of choices$energy",
            "a <br> tag")
  clean <- c("Coverage of the vehicles, % (95% CI)",
             "n = 1,895 households",
             "The {n} households outside the plausible range.",
             "Method: Iron: probability approach, iron bioavailability 10%.")
  for (s in hits) {
    expect_true(any(vapply(vocabulary_rules, function(p) grepl(p, s),
                           logical(1))), info = s)
  }
  for (s in clean) {
    expect_false(any(vapply(vocabulary_rules, function(p) grepl(p, s),
                            logical(1))), info = s)
  }
})
