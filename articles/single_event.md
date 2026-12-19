# segmntr: anatomy of a single event

Abstract

The per-event report `segmntr` produces for a single drought event: its
spatio-temporal evolution, time-integrated magnitude and duration maps,
area and intensity time series, and the track of its centre of gravity.
It runs from a small bundled artifact — one event’s sub-cube and label,
extracted from the global SPEI segmentation (~a few MB) — so it needs no
large download. No `spar` object is required here: the event is already
a small dense array.

This report is for **event 7063** (magnitude 6.83, duration 24 time
steps, 1990-02-15 to 1992-01-16).

## Spatio-temporal evolution

![](single_event_files/figure-html/eventRasterStack-1.png)

## Integral maps: magnitude

![](single_event_files/figure-html/eventIntegralMagnitude-1.png)

## Integral maps: duration

![](single_event_files/figure-html/eventIntegralDuration-1.png)

## Time series: affected area

![](single_event_files/figure-html/eventTSarea-1.png)

## Time series: intensity

Area-weighted SPEI quantiles over time (median line, 25-75 and 10-90
bands):

![](single_event_files/figure-html/eventTSmagnitude-1.png)

## Centre of gravity

The value-weighted centroid of the event in each time slice traces its
migration across space:

![](single_event_files/figure-html/eventCenterOfGravity-1.png)
