# Gather basic system / session details for benchmarking.

CPU model and RAM come from the `benchmarkme` package when it is
installed (cross-platform); otherwise OS-specific fallbacks are used
(sysctl on macOS, /proc/meminfo on Linux). Core counts come from
[`parallel::detectCores()`](https://rdrr.io/r/parallel/detectCores.html).

## Usage

``` r
system_info()
```

## Value

A named list: os, cpu, cores, ram, r.
