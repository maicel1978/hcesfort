# The rows of the `section` family of `terms.csv` are, literally, the headings
# that `results.qmd` gives those sections (D-015). The verdict table of the
# readiness report says "Section of the results report": a row that is not a
# heading there sends the reader to something that does not exist.
#
# Scope: this constrains the pair that the package ships and that
# `use_report_template()` hands over. The template is one route to a report,
# not the only one: a user who writes their own document drives
# `readiness_verdict()` by section key and titles the sections as they like,
# and nothing here reaches into that document.
#
# `quantity` was the one documented exception until 2026-12-21: the
# maintainer decided (review sheet §9, option B refined) that it takes a
# subsection heading inside Coverage — its exhibit R1.3 already sits there —
# instead of a numbered section of its own or removal from the verdict.
# Removing quantity from the verdict altogether was considered and deferred
# until after v0.1.0, as part of a separate scientific restructuring of the
# results report. The comparison below is by section `code` on both sides
# (codes are language-independent; labels are the thing under test), and it
# now reads section *and* subsection headings. The exception list is empty:
# when a label stops being a heading, the first assertion fails until the
# list is edited — which is the point of freezing a known difference
# instead of forgetting it.

section_exceptions <- character(0)

# The rows of the `section` family of `terms.csv` of `lang`: code and label.
section_rows <- function(lang) {
  file <- system.file("report", lang, "terms.csv", package = "hcesfort")
  d <- utils::read.csv(file, encoding = "UTF-8", stringsAsFactors = FALSE)
  d[d$type == "section", c("code", "label")]
}

# Headings of the results report of `lang` — sections (`## `) and
# subsections (`### `) — without the marker and without the ordinal that
# orders the sections.
results_headings <- function(lang) {
  file <- system.file("report", lang, "results.qmd", package = "hcesfort")
  lines <- readLines(file, warn = FALSE, encoding = "UTF-8")
  headings <- sub("^#{2,3} ", "", grep("^#{2,3} ", lines, value = TRUE))
  sub("^[0-9]+\\. ", "", headings)
}

test_that("each section label is a heading of the results report (D-015)", {
  for (lang in c("en", "es")) {
    rows <- section_rows(lang)
    expect_gt(nrow(rows), 0L)

    # Everything that is not a heading must be a declared exception.
    no_heading <- rows$code[!rows$label %in% results_headings(lang)]
    expect_identical(setdiff(no_heading, section_exceptions), character(0))

    # And every declared exception must still be missing: when an excepted
    # label gains a heading, or leaves the verdict, this fails until the
    # list is edited. (Empty today — `quantity` resolved, see header.)
    expect_true(all(section_exceptions %in% no_heading))
  }
})
