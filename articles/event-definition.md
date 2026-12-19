# What an event is

> This article is adapted from the manuscript that describes `spar` and
> `segmntr`. The text is the authors’; only the format and the
> cross-references were changed.

## Events in gridded fields

Much of what we study in the Earth sciences is not the continuous field
a model or sensor produces but the discrete **events** hidden within it:
a drought, a heatwave, a spell of extreme rainfall, a marine heatwave,
an atmospheric-blocking episode. Turning a gridded space-time field into
a catalogue of such events is a recurring first step across
sub-disciplines, and it is almost always done the same way – threshold
the field to mark where the anomaly is strong enough to count, then
group the marked cells that are contiguous in space and time into
individual objects whose size, duration and intensity can be measured.
This threshold-and-cluster recipe underlies severity–area–duration
drought analyses ([Andreadis et al. 2005](#ref-andreadis2005);
[Sheffield et al. 2009](#ref-sheffield2009); [Lloyd-Hughes
2012](#ref-lloydhughes2012); [Herrera-Estrada et al.
2017](#ref-herrera2017)), the now-standard marine-heatwave definition
([Hobday et al. 2016](#ref-hobday2016)), and object-based treatments of
extreme precipitation and blocking. Once an event is an object, its
statistics – how

The operation is intrinsically **three-dimensional**. An event is a
connected region in two space dimensions *and* time, so identifying
events is a 3D connected-component problem on a lon $`\times`$ lat
$`\times`$ time cube, with two further requirements that general-purpose
image tools rarely satisfy together. First, raw threshold masks are
noisy – isolated speckle and one-step gaps – and must be regularised by
mathematical morphology (opening to despeckle, closing to reconnect)
before labelling, in three dimensions so that the cleaning couples space
and time. Second, global fields live on a **periodic** longitude axis:
an event crossing the antimeridian occupies both the first and last
longitude columns and must be recognised as one object, not two. A tool
that segments each time slice independently and links objects across
time afterwards – the detect-then-track paradigm of feature-tracking
codes such as TempestExtremes ([Ullrich and Zarzycki
2017](#ref-ullrich2017)) – solves a different problem; it excels for
fast-propagating, merging and splitting features (cyclones, atmospheric
rivers) but imposes ad hoc linking rules on the persistent,
quasi-stationary anomalies (droughts, heatwaves) that are naturally a
single contiguous object in space-time.

## The two packages

The framework separates a domain-agnostic engine from a geophysical
workflow, and the split is deliberate. `spar` is a sparse, out-of-core
three-dimensional array with a complete in-array image-analysis pipeline
– indexing, thresholding, mathematical morphology and
connected-component labelling – none of which knows anything about
geography, time or physical units. `segmntr` is the thin scientific
layer that turns the engine’s output into an *event catalogue*: it reads
data cubes from NetCDF into `spar`, attaches real coordinates and dates,
and computes per-event physical metrics (affected area, space-time
volume, severity).

**The interface between the two is the labelled-component table.**
`spar` takes a field and a threshold and returns a cube in which every
cell carries the integer id of the connected component it belongs to,
plus a table with one row per component giving its size, bounding box
and centroid *in grid coordinates*. `segmntr` consumes that table, maps
grid indices to longitude, latitude and calendar dates, weights cells by
their true area, and emits a scientific catalogue. Everything upstream
of the table is generic image analysis; everything downstream is
geophysics.

This is why connected-component labelling (`segment`) lives in `spar`,
not in `segmntr`: labelling contiguous foreground runs in a 3D binary
array is a domain-agnostic image primitive, no more geophysical than
erosion or thresholding. Keeping it in `spar` leaves the engine
self-contained – a reusable “sparse morphological image engine for large
3D arrays” – and lets `segmntr` remain purely the layer that assigns
physical meaning. A user working on a non-geophysical 3D array (a
tomography

## References

Andreadis, Konstantinos M., Elizabeth A. Clark, Andrew W. Wood, Alan F.
Hamlet, and Dennis P. Lettenmaier. 2005. “Twentieth-Century Drought in
the Conterminous United States.” *Journal of Hydrometeorology* 6 (6):
985–1001. <https://doi.org/10.1175/JHM450.1>.

Herrera-Estrada, Julio E., Yusuke Satoh, and Justin Sheffield. 2017.
“Spatiotemporal Dynamics of Global Drought.” *Geophysical Research
Letters* 44 (5): 2254–63. <https://doi.org/10.1002/2016GL071768>.

Hobday, Alistair J., Lisa V. Alexander, Sarah E. Perkins, et al. 2016.
“A Hierarchical Approach to Defining Marine Heatwaves.” *Progress in
Oceanography* 141: 227–38.
<https://doi.org/10.1016/j.pocean.2015.12.014>.

Lloyd-Hughes, Benjamin. 2012. “A Spatio-Temporal Structure-Based
Approach to Drought Characterisation.” *International Journal of
Climatology* 32 (3): 406–18. <https://doi.org/10.1002/joc.2280>.

Sheffield, Justin, Konstantinos M. Andreadis, Eric F. Wood, and Dennis
P. Lettenmaier. 2009. “Global and Continental Drought in the Second Half
of the Twentieth Century: Severity–Area–Duration Analysis and Temporal
Variability of Large-Scale Events.” *Journal of Climate* 22 (8):
1962–81. <https://doi.org/10.1175/2008JCLI2722.1>.

Ullrich, Paul A., and Colin M. Zarzycki. 2017. “TempestExtremes: A
Framework for Scale-Insensitive Pointwise Feature Tracking on
Unstructured Grids.” *Geoscientific Model Development* 10 (3): 1069–90.
<https://doi.org/10.5194/gmd-10-1069-2017>.
