# Print a benchmarking block: system details + total wall-clock time.

Print a benchmarking block: system details + total wall-clock time.

## Usage

``` r
benchmark_report(t_start, t_end = Sys.time())
```

## Arguments

- t_start:

  POSIXct captured at the start of the run (e.g.
  [`Sys.time()`](https://rdrr.io/r/base/Sys.time.html)).

- t_end:

  POSIXct at the end (defaults to now).

## Value

Invisibly, the
[`system_info()`](https://sbegueria.github.io/segmntr/reference/system_info.md)
list.
