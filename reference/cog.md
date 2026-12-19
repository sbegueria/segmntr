# Value-weighted centre of gravity of a single-layer SpatRaster. Replacement for SDMTools::COGravity (spatial part): weights are \|value\|.

Value-weighted centre of gravity of a single-layer SpatRaster.
Replacement for SDMTools::COGravity (spatial part): weights are
\|value\|.

## Usage

``` r
cog(r)
```

## Arguments

- r:

  A single-layer `SpatRaster`.

## Value

Named numeric `c(cog_x, cog_x.sd, cog_y, cog_y.sd)`.
