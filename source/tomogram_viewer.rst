:orphan:

Tomogram and Coordinates Viewer
===============================

The tomogram viewer shows a reconstructed tomogram as three orthogonal sections (**Slices**)
or as planes in a rotatable 3D scene (**3D planes**), with the coordinates picked in it
drawn on top. It is the same viewer wherever a tomogram is opened: from a table of
tomograms, of coordinates or of particles, and from the Dashboard. Maps (references,
averages, classes) open in the 3D map viewer instead. For the rest of the project page, see
the :doc:`gui_overview`.


Opening the Viewer
------------------

Tomograms are opened from the table viewer of an output:

#. Click the eye icon of a *Tomograms*, *TomoCoordinates* or *TomoParticles* output, in the
   Tree view or in the job details. It opens the table viewer, with one row per tomogram.
#. Click the tomogram (cube) icon of a row, in the **TS / Tomogram** column. The tomogram
   opens in the right pane of the table. The tilt series icon next to it opens the tilt
   series of that row instead.

.. figure:: images/tomogram_viewer/01_open_viewer.jpg
   :width: 90%
   :alt: The eye icon of a TomoCoordinates output in the Tree view

   The eye icon of the *TomoCoordinates* output of ``PyTME/job025``. The *Tomograms*
   outputs have the same icon.

When the table is a set of coordinates or particles, the coordinates of that tomogram are
drawn over it; a table of tomograms shows the tomogram alone. The pane title says which
tomogram is shown, and the line under it gives its size in voxels and its number of
particles. Click another row to show another tomogram.

.. figure:: images/tomogram_viewer/02_table_viewer.jpg
   :width: 100%
   :alt: A tomogram with its coordinates in the table viewer

   The table viewer of a *TomoCoordinates* output (template matching with PyTME), with the
   tomogram ``Position_101`` and its 286 coordinates in the right pane.

The expand button at the top right of the viewer lays it over the whole browser window, for
larger sections. Press ``Esc`` or the same button to go back.


The Slices Tab
--------------

The **Slices** tab shows the tomogram as the XYZ window of IMOD (3dmod): the **Z section**
(XY) in the middle, the **Y section** (XZ) above it and the **X section** (YZ) on its right,
all at the same scale. The cyan lines (the crosshair) mark where the other two sections cut
each one, and the line under the sections gives the current position in voxels and the pixel
size.

.. figure:: images/tomogram_viewer/03_slices.jpg
   :width: 70%
   :alt: The Slices tab with a particle selected

   The Slices tab with a particle selected (red): the readout gives its number and
   coordinates, and the zoom view (top right) shows it enlarged.

Moving Through the Slices
.........................

* **Sliders**: each section has a slider (*Z slice*, *Y slice*, *X slice*) that moves through
  the volume along its axis.
* **Click** a section, with the select tool (crosshair icon, on by default): the other two
  sections move to that point.
* **Click a particle**: it is selected (drawn in red) and the three sections move to it. The
  readout line shows *Particle N/total* and its coordinates.

Zooming
.......

The **mouse wheel** zooms the section under the pointer, with any tool. A **drag** moves the
zoomed view: with the right or middle button, with ``Shift``, or with the left button. The Y
and X sections follow the zoom of the Z section, so the three views show the same place at
the same zoom.

The sections are drawn first from thumbnails. When a zoomed view is coarser than the voxels,
the full-resolution crop of the view is loaded and drawn over it, so the detail of the
tomogram shows up after a moment.

With the select tool, the **Zoom** view (in the free corner right of the Y section) shows
the position enlarged, at full resolution, on its **Z**, **Y** or **X** section (the buttons
above it). Click in it to go to a point (or to select a particle), and drag to move its view.

The **?** button of the toolbar sums up these mouse actions.

Measuring Distances
...................

The **ruler** tool measures a distance on a section: activate it and click two points. The
length is drawn on the section and in the readout line, in Å, nm and voxels (e.g.
*741.0 Å (74.10 nm) · 74.1 voxels*). Each section keeps its own measurement while it stays
at the same slice.

.. figure:: images/tomogram_viewer/05_ruler.jpg
   :width: 70%
   :alt: A distance measured with the ruler

   A distance between two particles, measured with the ruler on the Z section.

The **Clean** button (curved arrow) undoes the last measurement, contrast inversion or
change of the slice lines; with nothing left to undo, it turns the active tool off.

Display and Filtering
.....................

The **Display** (eye) button opens the display options of the Slices:

* **Invert the contrast**.
* **Show the slice lines (crosshair)**.
* **Contrast** (0.5 to 3) and **Brightness** (0.5 to 2) of the section images, with a link to
  reset them.
* **Denoise (Gaussian low-pass)**: smooths the sections with a Gaussian filter. **Sigma** is
  its width in voxels (0.5 to 4, 1.5 by default); the resolution kept is shown next to it
  (e.g. *to about 80 Å*). The thumbnails are filtered in the browser and the full-resolution
  crops on the server, with the same filter.

.. figure:: images/tomogram_viewer/04_display_denoise.jpg
   :width: 70%
   :alt: The Display panel with the denoise filter on

   The Display panel, with the Gaussian low-pass filter on (sigma 1.5 voxels).

The inverted contrast and the denoise filter apply to both tabs. Some uses of the viewer
also show a **Slab** slider, which averages up to 30 slices around the shown one: less
noise, but it mixes what is above and below.


The 3D Planes Tab
-----------------

The **3D planes** tab draws the tomogram as orthogonal planes in a 3D scene, with its box
outline and the particles. Drag to rotate in any direction, right-drag or ``Shift`` +
drag to move, and use the wheel to zoom. The **Move** tool (four arrows) makes a plain drag
move the volume, and the **Reset** button (circular arrows) goes back to the first view.

The panel on the right chooses the planes: at most **two** are shown at a time (the Z and Y
planes at first), each with its slider. The position is the same as in the Slices tab, so
moving a plane here moves that section there, and the other way around. With the select tool,
a click on a plane moves the position there, and a click on a particle selects it.

.. figure:: images/tomogram_viewer/06_planes_template.jpg
   :width: 100%
   :alt: The 3D planes tab with the particles drawn as the template

   The 3D planes tab with the Z and Y planes, and the particles drawn as the oriented
   template of the picking job.

Its **Display** (eye) panel has:

* **Invert the contrast**, **Show box outline** and the **Background** (black or white).
* **Show the volume (densest voxels)**: draws the densest voxels of the tomogram as a cloud
  around the planes, from a binned copy of the tomogram that is loaded the first time.
  Its options appear in the right panel: **Dark density** (draw the darkest voxels instead of
  the brightest), **Volume density** (the share of the voxels drawn, 1 to 40%), **Volume
  opacity**, and whether it is drawn **Near the shown planes** (within a **Distance** in
  voxels) or for **All the volume**.
* **Denoise (Gaussian low-pass)** of the planes, as in the Slices.

.. figure:: images/tomogram_viewer/07_planes_volume.jpg
   :width: 100%
   :alt: The 3D planes tab with the volume shown around the planes

   The volume (its densest 20% voxels) drawn within 20 voxels of the shown planes.


Coordinates
-----------

The coordinates of the tomogram are drawn in both tabs. The **Particles** button of the
toolbar (three circles, highlighted while they are shown) opens their options:

* **Show particles (N)**: shows or hides them, with the number of particles in the
  tomogram, and the **color** box next to it (orange by default; the same color in both
  tabs).
* **Show**: **Near the sections** (Slices) or **Near the shown planes** (3D planes), within
  a **Distance** of ± N voxels (10 by default, up to 50), or **All**. By default the Slices
  show only the particles near each section, so a section shows the particles cut by it,
  and the 3D planes show all of them. Each tab keeps its own choice; the distance is shared.
* **Draw as**: how the particles are drawn in the 3D planes. The Slices always show dots.

  * **Dots**: a dot at each position.
  * **Sphere**: a sphere at each position, with its **Radius** in voxels and in Å. When the
    coordinates have angles, it is **oriented**: an arrow shows the direction of the
    particle's Z axis.
  * **Template (oriented)**: the reference of the picking job (e.g. the template of a
    template matching job), as a surface at each position, rotated by the angles of each
    particle. It is offered when the template can be found: in the job that made the
    coordinates or, following their inputs back, in the picking job. **Density threshold**
    sets the surface level, as a percentage of the template's maximum.

The sphere radius starts at the template's radius when there is one (else 8 voxels).

Selecting a Particle
....................

Click a particle on any section, in the zoom view or in the 3D planes to select it: it is
drawn in red, the position moves to it, and the readout gives its number and its X, Y, Z in
voxels. Only the particles shown can be selected.

Sets of Particles
.................

Some coordinates come in sets, each with its color: for example the particles **In mask**
and **Outside mask** of a tomogram that has a selection mask, or the sets of a *Coordinates
Distances* view (such as kept, duplicates and near the edges). A bar above the tabs then
lists the sets, with a checkbox to show or hide each one, its color, its label and its count.
When the sets depend on a value (e.g. the distance of the duplicates, or to the edges), an
input next to the set changes it: press ``Enter`` to recompute the sets. See
:doc:`guide_particles_comparison` for these views: finding duplicates, comparing two sets and
leaving out the particles near the edges.

When a tomogram has a selection mask, the mask is also drawn over the sections and planes.
The **Mask** button of the toolbar shows or hides it and changes its color and opacity.

Picking and Editing
...................

The viewer opened from a table shows coordinates but does not change them. Coordinates are
picked or edited in the wizards that use the same viewer, such as the manual picking wizard
(a **Pick** tool: click to add a particle, drag one to move it, right-click or ``Delete`` to
remove it, ``↑`` / ``↓`` to move along Z) and the mask drawing wizard (see
:doc:`guide_tomogram_mask`).
