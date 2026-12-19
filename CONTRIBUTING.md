# Contributing to segmntr

Bug reports and suggestions are welcome as GitHub issues at
<https://github.com/sbegueria/segmntr/issues>. Please include a small
reproducible example (a few lines that build a small cube and show the
problem) and the output of
[`sessionInfo()`](https://rdrr.io/r/utils/sessionInfo.html).

Pull requests are welcome for bug fixes and documentation. For a change
in behaviour or a new feature, please open an issue first to discuss it.

- Add a test in `tests/testthat/` for any change in behaviour. The
  existing tests compare the package functions with brute-force
  reference computations in `tests/testthat/helper-synthetic.R`.
- Documentation is written with roxygen2 (markdown) in the files in
  `R/`. Run `roxygen2::roxygenise()` after editing it.
- Check the package with `R CMD check` before submitting.

By contributing you agree that your contribution is licensed under
GPL-3.
