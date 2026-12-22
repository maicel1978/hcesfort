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
# `quantity` is the one documented exception. It is a section of the verdict and
# a subsection of `results.qmd`, where exhibit R1.3 sits under heading 1, and
# `docs/handoff.md` section 0, item (c), records the decision as pending. The
# list below is not a permission slip: the second assertion fails when an
# exception stops being one, so the list can only shrink by editing it — which
# is the point of freezing a known difference instead of forgetting it.
#
# The exception is written as the section `code`, not as its label, because the
# code is the identity of a section: it is the same in both languages and it is
# the key `readiness_sections()` uses. The first version of this test compared
# labels against an exception expressed as a code, and it failed on the
# maintainer's machine with "Quantity among acquirers" as the difference. The
# comparison is now by code on both sides.

section_exceptions <- "quantity"

# The rows of the `section` family of `terms.csv` of `lang`: code and label.
section_rows <- function(lang) {
  file <- system.file("report", lang, "terms.csv", package = "hcesfort")
  d <- utils::read.csv(file, encoding = "UTF-8", stringsAsFactors = FALSE)
  d[d$type == "section", c("code", "label")]
}

# Headings of the results report of `lang`, without the `## ` marker and
# without the ordinal that orders the sections.
results_headings <- function(lang) {
  file <- system.file("report", lang, "results.qmd", package = "hcesfort")
  lines <- readLines(file, warn = FALSE, encoding = "UTF-8")
  headings <- sub("^## ", "", grep("^## ", lines, value = TRUE))
  sub("^[0-9]+\\. ", "", headings)
}

test_that("each section label is a heading of the results report (D-015)", {
  for (lang in c("en", "es")) {
    rows <- section_rows(lang)
    expect_gt(nrow(rows), 0L)

    # Everything that is not a heading must be a declared exception.
    no_heading <- rows$code[!rows$label %in% results_headings(lang)]
    expect_identical(setdiff(no_heading, section_exceptions), character(0))

    # And every declared exception must still be missing: when `quantity` gains
    # a heading, or leaves the verdict, this fails until the list is edited.
    expect_true(all(section_exceptions %in% no_heading))
  }
})
