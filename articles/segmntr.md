# segmntr: detecting spatio-temporal events

Abstract

A compact, self-contained run of the `segmntr` workflow on a small
bundled crop of real data: read an indicator field, threshold it, clean
it with mathematical morphology, segment the 3D connected components
(events), and characterise them (extent, duration, area, magnitude). The
crop is a regional, multi-year window of the global SPEI drought index
(~a few MB, shipped with the package), so the vignette needs no large
download. The vignette of the `spar` package covers the underlying data
structure on synthetic data.

## What this shows

`segmntr` turns a continuous space-time field into a catalogue of
**events (objects)**: it thresholds the field into active cells, cleans
the binary mask, and labels the contiguous components in space *and*
time. The method is event-agnostic — droughts, heatwaves,
extreme-rainfall spells, compound events — but here the example is
**drought**, using the global **SPEI** (Standardized
Precipitation-Evapotranspiration Index) at the 6-month scale, threshold
$`\le -1.28`$ (~ the 1-in-10 lower tail).

To keep the vignette light and reproducible, we run on a **small
regional crop** bundled with the package (a multi-year window over
south-western North America), rather than the full global cube.

``` r

d     <- readRDS('data/spei_crop.rds')
spei  <- d$cube                       # (lon, lat-desc, time)
lons  <- d$lons; lats <- d$lats; tmes <- d$tmes
thres <- d$thres                      # -1.28
rst   <- make_raster(lons, lats)      # lon/lat SpatRaster template
dim(spei); range(tmes)
## [1] 60 44 91
## [1] "2013-06-16" "2020-12-16"

spei_cols <- rev(hcl.colors(11, 'RdBu'))
tt <- which.min(apply(spei, 3, mean, na.rm=TRUE))   # the driest slice
```

A map of the driest time slice in the crop:

``` r

values(rst) <- as.vector(spei[,,tt])
base_map(rst) +
  scale_fill_gradientn(colours=spei_cols, limits=c(-2.5, 2.5),
                       na.value='white', name='SPEI') +
  ggtitle(paste('SPEI -', tmes[tt]))
```

![](segmntr_files/figure-html/mapData-1.png)

## Build a spar object and threshold

We convert the field to a `spar` object (values stored as integers, so
we pre-scale by 1000), then threshold it in place into a binary mask of
**active cells**.

Two points apply to any field. Values are truncated to integers when
they are stored, so that the field and the threshold have to be
multiplied by the same factor first. An index stored without scaling
would keep only its integer part, and a threshold of $`-1.28`$ would act
as $`-1`$. By default `spar.thres` flags the lower tail, that is, the
cells at or below the threshold. For events defined by the upper tail,
such as heatwaves or wet spells, use
`spar.thres(x, thres, lower = FALSE)`, which flags the cells at or above
the threshold.

``` r

drought <- spar(spei * 1000)
summary(drought)
## Object of class 'spar'
## Using 952292  bytes (0.9 MB)
## Dimensions: 60,44,91
## Block size: 4

spar.thres(drought, thres * 1000)
values(rst) <- as.vector(drought[,,tt])
base_map(rst) +
  scale_fill_gradientn(colours=c('grey90', 'steelblue'),
                       na.value='white', name='Active') +
  ggtitle('Thresholded mask (1 = active cell)')
```

![](segmntr_files/figure-html/threshold-1.png)

## Morphological cleaning

An opening (erode + dilate) followed by a closing (dilate + erode)
removes speckle and simplifies object shapes before labelling. We use
the default 3x3x3 diamond structuring element (`diamond`); a larger
element cleans more aggressively but can erode small events.

``` r

open(drought,  gen=diamond)    # erode + dilate, in place
close(drought, gen=diamond)    # dilate + erode, in place

values(rst) <- as.vector(drought[,,tt])
base_map(rst) +
  scale_fill_gradientn(colours=c('grey90', 'steelblue'),
                       na.value='white', name='Active') +
  ggtitle('After open + close')
```

![](segmntr_files/figure-html/morphology-1.png)

## Segmentation

[`segment()`](https://sbegueria.github.io/spar/reference/segment.html)
labels the 3D connected components: each contiguous run of active cells
in space and time becomes an event with a unique `id`, written back into
`drought`. It returns one row of metadata per event.

``` r

seg <- segment(drought)
nrow(seg)
## [1] 32

values(rst) <- as.vector(drought[,,tt])
base_map(rst) +
  scale_fill_viridis_c(option='turbo', na.value='white', name='Event id') +
  ggtitle('Segmented events')
```

![](segmntr_files/figure-html/segment-1.png)

## Per-event metrics

We add the inclusive extents (so `z_ext` is the duration in time steps),
the real dates and centroid coordinates, the maximum affected area
(km^2), and the **magnitude** = $`\log_{10}(\text{max area})`$. The
function
[`event_metrics()`](https://sbegueria.github.io/segmntr/reference/event_metrics.md)
computes these columns, and the volume and the severity, in one call.
The steps are written out here to show what it does.

``` r

seg$tme_min <- tmes[seg$z_min]
seg$tme_max <- tmes[seg$z_max]
seg$x_ext   <- seg$x_max - seg$x_min + 1
seg$y_ext   <- seg$y_max - seg$y_min + 1
seg$z_ext   <- seg$z_max - seg$z_min + 1          # duration (time steps)
seg$lon     <- lons[seg$x_centroid]
seg$lat     <- lats[seg$y_centroid]

# per-cell areas (km2) depend only on the grid, so compute once
acell <- as.vector(values(cell_area(rst)))
for (i in seq_len(nrow(seg))) {
  ars <- numeric(seg$z_max[i] - seg$z_min[i] + 1); j <- 0
  for (t in seg$z_min[i]:seg$z_max[i]) {
    j <- j + 1
    dd <- as.vector(drought[,,t])
    inEvent <- !is.na(dd) & dd == seg$id[i] & !is.na(as.vector(spei[,,t]))
    ars[j] <- sum(acell[inEvent])
  }
  seg$area[i] <- max(ars)
}
seg$magnitude <- log10(seg$area)
seg <- seg[order(seg$magnitude, decreasing=TRUE), ]
rownames(seg) <- NULL

head(seg[, c('id', 'size', 'z_ext', 'area', 'magnitude', 'lon', 'lat')])
##   id size z_ext      area magnitude     lon   lat
## 1 30 4985     8 2626611.0  6.419396 -109.75 35.75
## 2 15 4308    18 1319212.2  6.120315 -110.75 35.25
## 3  6 1407    13  718602.5  5.856489 -118.25 36.75
## 4 11 1242     6  615299.8  5.789087 -118.75 46.75
## 5  1  537     3  554136.6  5.743617 -119.75 39.25
## 6 17  439     6  240624.3  5.381339 -109.75 48.75
```

``` r

ggplot(seg, aes(z_ext, area, colour=magnitude)) +
  geom_point() +
  scale_colour_viridis_c(option='inferno', name='Magnitude') +
  scale_y_log10() +
  labs(x='Duration (time steps)', y='Max area (km2)',
       title='Events: area vs duration') +
  theme_bw()
```

![](segmntr_files/figure-html/magnitudePlot-1.png)

## Summary

This is the whole `segmntr` workflow:
[`spar()`](https://sbegueria.github.io/spar/reference/spar.html) -\>
[`spar.thres()`](https://sbegueria.github.io/spar/reference/spar.thres.html)
-\>
[`open()`](https://sbegueria.github.io/spar/reference/open.html)/[`close()`](https://sbegueria.github.io/spar/reference/close.html)
-\>
[`segment()`](https://sbegueria.github.io/spar/reference/segment.html)
-\> per-event metrics. The same steps run on the full global cube in the
analysis notebooks; the only difference is scale. The event catalogue
produced here feeds the single-event report in the vignette
`single_event`.
