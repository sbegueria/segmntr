# Event properties

> This article is adapted from the manuscript that describes `spar` and
> `segmntr`. The text is the authors’; only the format and the
> cross-references were changed.

### From components to events: physical metrics (`segmntr)`

`segment` yields geometry in grid units;
[`segmntr::event_metrics`](https://sbegueria.github.io/segmntr/reference/event_metrics.md)
turns it into a physical catalogue. Working within each component’s
bounding box and time span – never over the whole grid, which keeps the
computation fast on large cubes – it accumulates, for every event:

- **maximum affected area** (km$`^2`$), the largest single-time-step
  area the event attains, whose base-10 logarithm defines the event’s
  *magnitude*;
- **mean affected area** across the event’s duration;
- **area-weighted space-time volume** (km$`^2`$$`\times`$ time steps),
  the area integrated over the event’s life; and
- **integrated severity**, the anomaly excess beyond the threshold
  summed over every event cell and weighted by cell area – an
  energy-like measure that combines how large, how long and how intense
  the event was.

Cell areas come from the true, latitude-dependent grid-cell areas (via
`terra`), so area, volume and severity are physically weighted rather
than counted in cells; grid indices are mapped to longitude, latitude
and calendar dates; and the event’s temporal extent gives its duration.
Severity counts only the deficit *below* threshold, so cells added by
morphological dilation that lie above the threshold contribute their
area but no excess – morphology can extend an event’s footprint without
inflating its severity. The result is a table with one row per event and
its full physical description, from which the size distributions
analysed in the companion study are drawn, and which for any other
variable – temperature, precipitation – carries exactly the same
meaning.

## Columns of the catalogue

> This section was written for the package documentation and is not part
> of the manuscript. It lists the columns that
> [`event_metrics()`](https://sbegueria.github.io/segmntr/reference/event_metrics.md)
> returns in version 0.2.0.

| Column | Meaning | Unit |
|----|----|----|
| `id`, `size` | event id and number of cells, from [`spar::segment()`](https://sbegueria.github.io/spar/reference/segment.html) | cells |
| `x_min` … `z_max` | bounding box | cell indices |
| `x_ext`, `y_ext` | extent of the bounding box | cells |
| `z_ext` | duration | time steps |
| `tme_min`, `tme_max`, `tme_centroid` | first, last and central date | dates |
| `lon`, `lat` | coordinates of the centroid cell | degrees |
| `area` | largest area reached in a single time step | km² |
| `meanarea` | mean area over the time steps of the event | km² |
| `stvol` | area summed over the time steps (space-time volume) | km² × time steps |
| `severity` | deficit below the threshold × cell area, summed over cells and time steps | index units × km² × time steps |
| `magnitude` | `log10(area)` |  |
| `m_stvol`, `m_severity` | `log10(stvol)`, `log10(severity)` |  |
| `magn` | integer part of `magnitude`, as a factor |  |
