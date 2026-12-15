# Contributing to hcesfort

Thank you for considering a contribution. The package is at an early stage:
please open an issue before starting work on a pull request, so the change
can be placed in the [roadmap](docs/roadmap.md).

## Ground rules

- No survey microdata in the repository, in tests, examples or vignettes.
- The core knows no survey and no country. Survey adapters, food composition
  tables and national standards live outside this repository.
- Every reference value carries a source that can be opened and checked.
- Every core function validates its input, raises classed errors, checks the
  cardinality of its joins and counts each exclusion in the audit log.

## Workflow

1. Fork and create a branch.
2. Write the test first: minimal hand-built fixtures, with the expected result
   computed by hand inside the test; assert the class of every error.
3. Keep functions to 40 lines of body and files in `R/` to 300 lines (a test
   enforces both).
4. Edit roxygen comments in `R/`; do not hand-edit generated help files in
   `man/`. Run `devtools::document()` and review both the source comments and
   generated `.Rd` diff.
5. Run `devtools::test()`, `lintr::lint_package()` and
   `devtools::check()` (0 errors, 0 warnings, 0 notes). Render the affected
   vignettes/reports when Quarto is involved; do not claim a render passed if
   it was skipped.
6. Keep `README.md` and `README.es.md` accurate with the exported API. Test
   every code example against an installed package; do not document
   placeholder functions or links to pages that have not been deployed.
7. Add or update schema/example tests when a data contract changes, and
   regenerate the documentation with `devtools::document()`.
8. Add a line to `NEWS.md` for any user-visible change.

Code follows the [tidyverse style guide](https://style.tidyverse.org).

## Use of AI tools

Developed with the help of AI tools under the author's supervision;
methodological decisions and validation are the author's.

## Code of conduct

This project is released with a [Contributor Code of Conduct](CODE_OF_CONDUCT.md).
By participating you agree to abide by its terms.
