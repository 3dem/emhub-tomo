:orphan:

3D Map Viewer
=============

The **3D map viewer** shows a map, such as a reference, an initial model, a refined map, a
3D class or a mask, as an iso-surface in 3D and as orthogonal slices. A map can be shown
with its mask over it, colored by its local resolution, or played through the iterations of
the Relion job that made it. Several maps on the same box, such as the classes of a 3D
classification, can be shown together. Tomograms and their coordinates have their own
viewer (see :doc:`tomogram_viewer`). For the rest of the project page, see the
:doc:`gui_overview`.


Opening the Viewer
------------------

The viewer opens from the eye icon of a map output in the Tree or Table view of the
project:

* A **Volume** output, e.g. the map of an *InitialModel*, *Refine3D*, *Class3D* or
  *Reconstruct* job.
* A **VolumeMask** output, e.g. of a mask creation job (*External* or *GeometryMask*). The
  viewer shows the map the mask was made from with the mask over it, or the mask alone when
  that map is not found.

.. figure:: images/map_viewer/01_open_viewer.jpg
   :width: 80%
   :alt: Volume and VolumeMask outputs in the Tree view

   The *VolumeMask* outputs of two mask jobs and the *Volume* outputs of two Refine3D jobs.

Maps also open inside other viewers, in the same viewer:

* A row of a **Classes3D** output (the 3D classes of a Relion job) shows the map of that
  class. Its **All** row shows the maps of all the classes (see `Several Maps`_).
* A row of a **WarpPopulation** output (a Warp/M population) shows a map of a species, next to
  its FSC curves and local resolution histogram (see `Local Resolution`_).

The viewer opens in a dialog. Its title is the job, with the type of the output and the
map file below. For a map of a Relion job with *Analyze Results*, the **Analyze Results**
button of the title bar shows the plots and results of that job, at the iteration of the map.
The expand button at the top right of the viewer lays it over the whole browser window
(**Esc** goes back).

A map has two tabs, **3D volume** (shown first) and **Slices**. Large maps are scaled down
for display: the longest side is at most 256 voxels (192 when several maps are shown
together). The voxel size of the map is in the line under the viewer.


3D Volume
---------

The **3D volume** tab shows the density as an iso-surface: the voxels above the threshold.
Drag to rotate it in any direction, right-drag (or **Shift** + drag) to move it, and use the
mouse wheel to zoom.

.. figure:: images/map_viewer/02_3d_volume.jpg
   :width: 100%
   :alt: The 3D volume tab of the map viewer

   The map of an *InitialModel* job: the iso-surface with its histogram and threshold.

The panel beside the scene sets the surface:

* **Histogram**: the values of the voxels of the map (log counts), with the threshold as a
  red line. The values enclosed by the surface are shaded. Click or drag on the histogram to
  move the threshold. When the map is scaled down, the histogram of the **scaled grid** that
  the surface is computed from is drawn over that of the **full volume**.
* **Color**: the color of the surface.
* **Threshold**: the iso-surface level, typed or set with the slider. The line below says the
  share of the voxels it encloses. The first threshold is estimated from the histogram: it
  skips the peak of the solvent and noise, and splits the rest between weak and strong
  density.
* **Hide dust**: hides the small blobs of noise around the surface. **None** shows them all;
  each step hides larger blobs (from 2 to 5000 voxels of the grid). The tooltip says how many
  blobs are hidden. It does not change the map.
* **Opacity**: of the surface, from 5% to 100%.

The toolbar above the scene has:

* **Move the volume** (arrows): while it is on, a drag moves the volume instead of rotating
  it.
* **Display** (eye): the display options (see `Display Options`_).
* **Mask**, **Maps**, **Iterations** and **Local resolution**: only when the map has them (see
  below).
* **Reset the 3D view**: back to the first view.

Display Options
...............

The **Display** (eye) panel of the 3D volume has:

* **Invert the contrast**: the surface encloses the dark density (the values below the
  threshold) instead of the bright one. The threshold moves to the other tail of the
  histogram.
* **Show box outline**: the edges of the box of the map.
* **Background**: black or white.

.. figure:: images/map_viewer/03_display_panel.jpg
   :width: 100%
   :alt: The Display panel of the 3D volume, with a white background

   The **Display** panel, with the white background.

Iterations
..........

A map of a Relion job (*InitialModel*, *Refine3D*, *Class3D*) can be shown at any iteration
of its job. The iteration select of the toolbar shows the map of another iteration (the
last one, or *Final*, at first). The **Iterations** button (chart) adds a bar under the scene:

* **Play** shows the iterations one after another, at the speed of the select (1 to 8
  iterations per second). The maps of the iterations are loaded in the background, and the
  bar says how many are loaded; playing starts once they all are.
* The slider moves to an iteration. Next to it: the iteration, its resolution and, for a
  classification or initial model, its share of the particles.
* **Resolution per iteration**: the resolution of the map at each iteration. Click a point to
  show that iteration.
* **FSC** (*Refine3D*): the FSC curve of the shown iteration, with the 0.143 criterion
  dashed. All iterations share the same axis, so their curves can be compared.

While the iterations play, the share of the voxels enclosed by the surface stays the same,
and the view is kept.

.. figure:: images/map_viewer/04_iterations.jpg
   :width: 100%
   :alt: The iterations bar of a Refine3D map, with the resolution and FSC charts

   The final map of a *Refine3D* job with the **Iterations** bar, and the dust hidden
   (100 voxels).


Slices
------

The **Slices** tab shows three orthogonal sections of the map through the same point: the
Y section on top, the Z and X sections below. The slider of each section moves it along its
axis. The mouse wheel zooms a section and a drag moves the zoomed view.

.. figure:: images/map_viewer/05_slices.jpg
   :width: 65%
   :alt: The Slices tab of the map viewer with its Display panel

   The **Slices** of a map with the **Display** panel open.

Its toolbar has:

* **Ruler**: click two points of a section to measure their distance (in Å when the voxel
  size is known).
* **Display** (eye): **Invert the contrast**, and the **Contrast** and **Brightness** of the
  sections, with a reset link once they are changed.
* The iteration select of a Relion map: the iteration shown in the slices, which can differ
  from that of the 3D volume.
* **Maps**, **Mask** and **Local resolution**: when the map has them, as in the 3D volume.
* **Clean**: undoes the last measurement or contrast change.
* **Help** (?): how to zoom and move the view.


Mask
----

A mask is drawn over the map, in the 3D volume and in the slices, when:

* The viewer is opened from a **VolumeMask** output: the mask over the map it was created
  from (the input volume of a Relion mask job or of *emw-geometry-mask*, or the template
  next to a PyTom mask). The mask is shown at first, and the title says
  *Mask ... over ...*.
* The map is from a Relion job (*Refine3D*, *Class3D*, *InitialModel*) that used a reference
  mask on the same box. The mask is hidden at first.
* The map is from a Warp/M species with a mask.

The **Mask** button of the toolbar opens its panel: **Show mask**, its color (green at first)
and its **Opacity** (30% at first, so the map shows through). The name of the mask file is in
the line under the viewer.

.. figure:: images/map_viewer/06_mask_3d.jpg
   :width: 100%
   :alt: A mask over its map in the 3D volume tab

   The *VolumeMask* of a mask creation job over the half map it was created from, with the
   **Mask** panel open.

.. figure:: images/map_viewer/07_mask_slices.jpg
   :width: 60%
   :alt: The same mask over the slices of its map

   The same mask over the slices of the map.

To create a mask and check it before the job runs, see :doc:`guide_3d_masks`.


Local Resolution
----------------

The maps of a Warp/M population (the *WarpPopulation* output of a *WarpMCore* job) have the
local resolution map of their species (``*_localres.mrc``). The population viewer has a row
for each map of each species; selecting one shows the map next to the FSC curves and the
local resolution histogram of the species. The expand button of a cell enlarges it.

.. figure:: images/map_viewer/08_population.jpg
   :width: 100%
   :alt: The viewer of a Warp/M population

   A *WarpPopulation* output: the maps of the species, with its FSC and local resolution
   histogram.

The **Local resolution** button (rainbow) colors the map by its local resolution. The first
click loads the resolution map, turns the coloring on and opens the panel:

* **Local resolution** turns the coloring on or off. The name of the resolution map is next
  to it.
* The slider sets the **maximum of the color scale**, between the lowest and highest
  resolutions of the map (its values outside the mask are left out). The chosen value is over
  the slider. At first it is the value below the worst 5% of the map, so that the poor values
  at the edge of the mask do not squash the colors of the others.

The color key over the scene shows the scale: from blue (the best resolution) through cyan,
green and yellow to red (the maximum). Parts of the surface worse than the maximum, or with no
value, are gray. The scale does not change with the threshold.

.. figure:: images/map_viewer/09_local_resolution.jpg
   :width: 100%
   :alt: A map colored by its local resolution

   A map of an ApoF species colored by its local resolution, with the maximum of the scale at
   1.9 Å.

The **Slices** tab has the same button: the sections are colored with the same scale, with
the color key in the free corner.

.. figure:: images/map_viewer/10_local_resolution_slices.jpg
   :width: 60%
   :alt: The slices colored by the local resolution

   The slices of the same map, colored by the local resolution.


Several Maps
------------

Several maps on the same box can be shown together. For instance, the **All** row of the
*Classes3D* output of a 3D classification shows the maps of all its classes, each in the color
of its row.

The side panel then lists the **Maps** instead of the histogram. Each row has:

* A checkbox to show or hide the map.
* Its color swatch (click it to change the color) and name (the full file name is in the
  tooltip).
* Its opacity slider.
* Its threshold slider, with the share of the voxels it encloses. Each map starts at the
  threshold estimated from its own histogram.

The **Maps** button (layers) of the toolbar chooses how they are drawn:

* **Overlay**: the maps over each other.
* **Tile**: each shown map in its own cell, at most 12, with its name. All the cells share
  the same camera, so they turn and zoom together. The classes of a 3D classification open
  tiled.

.. figure:: images/map_viewer/11_maps_tile.jpg
   :width: 100%
   :alt: The classes of a 3D classification tiled, with the Maps panel

   The 3D classes with particles, tiled, with the **Maps** panel and the list of maps. The
   empty classes are hidden.

In the **Slices** tab, the **Maps** button chooses the map whose sections are shown, one at a
time.
