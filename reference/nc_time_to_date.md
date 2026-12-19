# Convert a netCDF time dimension to Dates.

Parses a CF-style " since " string (months / days / hours) and returns
the dates for the dimension's values.

## Usage

``` r
nc_time_to_date(td)
```

## Arguments

- td:

  A netCDF dimension object (e.g. `nc$dim$time`).

## Value

A vector of `Date`s.
