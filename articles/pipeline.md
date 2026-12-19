# The pipeline

> This article is adapted from the manuscript that describes `spar` and
> `segmntr`. The text is the authors’; only the format and the
> cross-references were changed.

## From a cube to a catalogue

> The manuscript illustrates the pipeline with a global drought index.
> The numbers of events that it reports and the figure of the catalogue
> are results of the companion study and are not reproduced here.

The framework extracts a complete event catalogue from a real, global,
multi-decadal cube in a few lines of code. As a worked example we use
the Standardized Evapotranspiration Deficit Index (SEDI) on a 0.1°
global grid, monthly from 1980 to 2023 – a cube of
$`3600 \times 1800 \times 528 \approx 3.4`$ billion cells ($`\approx`$
27 GB as a dense double array). After reading the cube into a `spar`
object, the whole pipeline is:

``` r

spar.thres(x, -1.28)          # drought = SEDI at or below -1.28 (~10th percentile)
open(x); close(x)             # despeckle, then reconnect (3D morphology)
seg <- segment(x, is.periodic = c(TRUE, FALSE, FALSE))   # longitude wraps
seg <- event_metrics(seg, ...)                            # area, volume, severity, dates
```

> The listing above is schematic, as in the manuscript. In version 0.2.0
> the values are stored as integers, so that the field and the threshold
> have to be scaled in the same way (for example `spar(x * 1000)` and
> `spar.thres(x, -1280)`), and
> [`event_metrics()`](https://sbegueria.github.io/segmntr/reference/event_metrics.md)
> takes the label cube, the index array, a raster template, the
> threshold and the coordinate vectors. The vignette `workflow` has a
> complete example that runs.

Setting the longitude axis periodic (as in the call above) lets an event
crossing the antimeridian be recovered as a single object; for a land
field like this one the choice is immaterial, since land is
ocean-separated at the antimeridian, and the companion study uses the
non-periodic default.

At 3.4 billion cells this demonstration cube is more than an order of
magnitude larger than the largest benchmark case of the article
*Performance* of the `spar` package; it was segmented with the in-core
path on a 64 GB workstation, but the streaming ingestion of the article
*Performance* of the `spar` package brings the identical segmentation
within a few gigabytes, on commodity hardware. (The *scientific*
interpretation of the resulting size distribution – whether drought
event sizes are scale-free or have a characteristic scale – is the
subject of a companion study; here the catalogue is only the
demonstration that the machinery works at real scale.)

## The same pipeline on any thresholded field

Nothing in the engine is specific to drought: it sees a field and a
threshold. Extracting heatwaves from a temperature cube, or events from
an extreme-precipitation field, is the identical pipeline with only the
input and the sign of the comparison changed –

``` r

spar.thres(temp, 30, lower = FALSE)   # heatwave = temperature at or above 30 C
open(temp); close(temp); segment(temp, is.periodic = c(TRUE, FALSE, FALSE))
```

– so the catalogue machinery applies directly across the event-detection
literature (droughts, marine and terrestrial heatwaves, extreme
precipitation, blocking), wherever events are defined by thresholding a
gridded space-time field.

> With `lower = FALSE`,
> [`spar.thres()`](https://sbegueria.github.io/spar/reference/spar.thres.html)
> flags the cells at or above the threshold. The default,
> `lower = TRUE`, flags the cells at or below it. To make the cleaning
> periodic as well as the labelling, declare the periodic dimensions
> first with `periodic(temp, c(TRUE, FALSE, FALSE))`.
