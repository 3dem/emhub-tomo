:orphan:

3D Masks
========

A 3D mask limits a refinement or a classification to a part of the box: the particle, a
domain, or a set of domains. In EMhub-Tomo a 3D mask is a map on the same box as the
reference, with values from 0 (outside) to 1 (inside) and a soft edge between them. This
guide shows how to view a mask together with its map, how to check the mask of a job from
its form, and the two ways to create one:

* the **Relion mask creation** job (``emw-relion-mask_create``), which thresholds a map, and
  its **Mask creation wizard**, which previews the mask before the job runs;
* the **Geometry mask** job (``emw-geometry-mask``), which builds the mask from spheres,
  cylinders and boxes, and its **Geometry mask wizard**.

The viewer used in all of them is the :doc:`map_viewer`.

.. figure:: images/masks/01_mask_jobs.jpg
   :width: 70%
   :alt: Mask jobs in the project tree

   A map (*TransformVolume/job107*) with two masks made from it: a Relion mask
   (*External/job108*) and a geometry mask (*GeometryMask/job118*). Each is used by a
   *Refine3D* job.


Viewing a Mask with its Map
---------------------------

A mask alone is hard to judge: what matters is what it covers. The viewer therefore loads
the mask together with its map whenever it can find one on the same box.

**From the mask.** The eye icon of a *VolumeMask* output opens the mask over the map it was
created from:

* for a Relion mask creation job, its input volume (not for a *de novo* mask);
* for a geometry mask job, its input volume, if it has one;
* for a PyTom mask ``<name>_mask.mrc``, the template ``<name>.mrc`` next to it.

The title says *Mask ... over ...*, and the mask is shown at first, in translucent green. With
no map on the same box, the viewer shows the mask alone, as a map.

.. figure:: images/masks/02_relion_mask_viewer.jpg
   :width: 100%
   :alt: A Relion mask over its map

   The mask of *External/job108* over the map it was created from. The map threshold was
   raised and the dust hidden, so the mask (extended 15 px) is visible around the density.

.. figure:: images/masks/03_geometry_mask_viewer.jpg
   :width: 100%
   :alt: A geometry mask over its map

   The cylinder of *GeometryMask/job118* over the same map, rotated to show its shape.

**From the map.** The maps of a Relion job (*Refine3D*, *Class3D*, *InitialModel*) that used
a reference mask on the same box are loaded with that mask, and the maps of a Warp/M species
with the mask of the species. Here the mask is hidden at first: the **Mask** button of the
toolbar shows it.

In both cases the **Mask** panel of the toolbar has **Show mask**, the **color** of the mask
and its **opacity** (30% at first, so the map shows through). The line under the viewer names
the mask file. In the **Slices** tab the mask is drawn over each slice, which is the best way
to see where its edge cuts the density. See the *Mask* section of the :doc:`map_viewer`.


Checking a Mask from a Job Form
-------------------------------

The same view is available from the forms of the jobs that take a mask, before they run.
The wand button next to the **Reference mask** of a Relion *Refine3D* or *Class3D* job opens
the **Mask wizard**: the reference map with the mask over it, in the 3D volume and Slices
tabs.

.. figure:: images/masks/04_refine_reference_mask.jpg
   :width: 60%
   :alt: The reference map and mask of a Refine3D form

   The reference map and mask of a *Refine3D* form; the wand button opens the mask wizard.

.. figure:: images/masks/05_reference_mask_wizard.jpg
   :width: 90%
   :alt: The mask wizard of a Refine3D form

   The mask wizard of *Refine3D/job119*: the geometry mask of *GeometryMask/job118* over the
   reference map.

The header gives the map and mask with their dimensions and pixel size. The wizard warns
when the mask and the map have different dimensions, or when the map has no pixel size.
Without a mask, the wizard shows a sphere of the **Mask diameter** of the job (80% of the
box when it is empty) over the map, and **OK** writes the diameter back to the form; with a
mask, the sphere is not shown, as the warning in the figure says. The color, opacity and
sphere diameter are set with the **Mask** button of the toolbar.

The same wizard is used by the Warp/M jobs that create or add a species
(``mtools create_species`` and ``mtools add_species``): it shows the species mask over the
Relion map of the particles, or over the map of a species refined by M.


Relion Mask Creation
--------------------

The **Relion mask creation** job (``emw-relion-mask_create``) runs ``relion_mask_create`` on a
map. Its form, in the *Mask creation* tab, has:

* **De novo creation**: off, to make the mask from a volume. The wizard only works for masks
  from a volume.
* **Input volume**: the map, usually a refined map or a reference, low-pass filtered or not.
* **Initial threshold**: voxels of the map above it are inside the initial mask.
* **Extend mask (px)**: grows the initial mask by this many pixels (negative values shrink
  it).
* **Soft edge width (px)**: width of the raised-cosine edge added outside the mask; 0 gives a
  binary mask.
* **Invert mask**: swaps inside and outside.
* **Lowpass (Å)**: low-pass filter applied to the map before the threshold.
* **Pixel size (Å)**: of the map; -1 uses the one in its header.

.. figure:: images/masks/06_mask_create_form.jpg
   :width: 60%
   :alt: The form of a Relion mask creation job

   The *Mask creation* tab of *External/job108*. The wand buttons open the Mask creation
   wizard.

Mask Creation Wizard
....................

Choosing the threshold, extension and soft edge by trial and error means running the job
again and again. The **Mask creation wizard** (any wand button of the form) computes a
*tentative mask* in a few seconds and shows it over the map, in the 3D volume and Slices tabs.

.. figure:: images/masks/07_mask_create_wizard.jpg
   :width: 100%
   :alt: The Mask creation wizard

   The Mask creation wizard of *External/job108*: the tentative mask (green) over the map,
   with the parameters of the job on the left.

On the left:

* **Map**: the input volume, its dimensions and pixel size.
* **Initial threshold**: the field and a slider over the range of the map values (from the
  0.1 to the 99.9 percentile). An empty threshold starts at the mean plus three standard
  deviations of the map.
* **Lowpass filter (Å)**: optional, applied before the threshold.
* **Extend (px)** (negative: shrink) and **Soft edge (px)** (0: binary mask).
* **Invert the mask**.
* **Re-calculate**: turns orange when a value changes; it computes the tentative mask again
  and shows the fraction of the box inside it (*Tentative mask: X% of the box*).

The tentative mask follows the steps of ``relion_mask_create`` on a smaller copy of the map:

1. The map is downscaled to about 100 px per side (the factor is given under the
   parameters, here 3×).
2. Without a low-pass filter, each downscaled voxel takes the **maximum** of the voxels it
   replaces, so that a thin feature above the threshold is not lost: Relion keeps any voxel
   above it. With a low-pass filter, the map is filtered as Relion does (a raised-cosine fall
   off over two Fourier shells) and the mean is used.
3. The voxels above the threshold form the initial mask, which is extended (or shrunk) by the
   given number of pixels.
4. The soft edge is a raised cosine, from 1 at the mask to 0 at the soft-edge width.
5. The mask is inverted if asked.

The result is close to the mask the job creates, with approximate edges because of the
downscaling. The 3D volume tab shows the map at the mask threshold with the dust hidden; the
Slices tab is the best place to see how far the mask goes around the density.

.. figure:: images/masks/08_mask_create_slices_extend15.jpg
   :width: 80%
   :alt: Tentative mask extended by 15 px

   Threshold 0.004, low-pass 30 Å, extended by 15 px: a generous mask, 22.7% of the box.

.. figure:: images/masks/09_mask_create_slices_extend4.jpg
   :width: 80%
   :alt: Tentative mask extended by 4 px

   The same map with the mask extended by only 4 px: it follows the density closely (9.2%
   of the box) and cuts into the weaker parts.

The wizard warns when the mask is empty (lower the threshold) or fills the whole box (raise
the threshold). **OK** writes the values back to the form; **Cancel** leaves the form as it
was. Save or launch the job to create the mask with ``relion_mask_create``.


Geometry Masks
--------------

The **Geometry mask** job (``emw-geometry-mask``, *EMwrap Geometry Mask*) builds a mask from
simple shapes instead of a map: a sphere around the particle, a cylinder around a membrane
protein or a filament, a box around a domain, or a union of several of them. It writes
``mask.mrc`` (a *VolumeMask* output) in its ``GeometryMask/jobNNN`` folder.

Job Parameters
..............

* **Input volume (optional)**: a map that sets the box size and pixel size of the mask. It is
  also shown under the mask in the wizard and in the viewer.
* **Box size (px)**: X, Y, Z, used only without an input volume.
* **Pixel size (Å)**: empty takes the one of the input volume (or 1).
* **Soft edge (px)**: width of the raised-cosine edge outside the shapes, as
  ``--width_soft_edge`` of Relion; 0 gives a binary mask.
* **Shapes**: a table with one row per shape:

  .. list-table::
     :header-rows: 1
     :widths: 25 75

     * - Column
       - Meaning
     * - Shape
       - ``sphere``, ``cylinder`` or ``box``.
     * - Center X, Y, Z
       - The center in pixels, counted from the first voxel; empty is the center of the box.
     * - Rot, Tilt, Psi
       - Euler angles in degrees, ZYZ as in Relion; empty is 0. They rotate the shape around
         its center.
     * - Radius
       - Sphere and cylinder, in pixels.
     * - Height
       - Cylinder: its length along its own Z axis.
     * - Size X, Y, Z
       - Box: its sides along its own (rotated) axes.

The mask is the **union** of the shapes: 1 inside any of them, 0 outside, with the soft edge
around the whole union. The job computes the soft edge from exact distances to the shapes,
and its log lists the box, the pixel size, the soft edge, each shape, and the fraction of the
box inside the mask.

.. figure:: images/masks/10_geometry_mask_form.jpg
   :width: 60%
   :alt: The form of a geometry mask job

   The form of *GeometryMask/job118*: the input volume sets the box, and the Shapes table
   has one cylinder. The wand buttons open the Geometry mask wizard.

Geometry Mask Wizard
....................

Writing centers and angles by hand is easy to get wrong. The **Geometry mask wizard** (the
wand button of **Soft edge** or **Shapes**) shows the shapes over the map while they are
edited.

.. figure:: images/masks/11_geometry_wizard_cylinder.jpg
   :width: 100%
   :alt: The Geometry mask wizard with one cylinder

   The Geometry mask wizard of *GeometryMask/job118*: one cylinder of radius 85 px and height
   80 px, centered at (150, 150, 160), over the map.

On the left:

* **Map**: the input volume with its dimensions and pixel size, and how much the preview is
  binned (the box is downscaled to at most 128 px). Without an input volume, the box size is
  given instead and the viewer shows the mask alone.
* **Shapes (N)**: the list of shapes, each with its kind, size, center and angles. **Add
  shape** adds one at the center of the box, sized from the smallest side of the box; the
  trash button removes one. Clicking a shape selects it for editing.
* The editor of the selected shape: its kind (**sphere**, **cylinder**, **box**), **Center
  (px)** X Y Z, **Angles (°)** Rot Tilt Psi, and **Size (px)** with the sizes in Å under
  them. Changing the kind keeps the center and angles.
* **Soft edge (px)**, with its value in Å (0: binary).
* **Re-calculate**, which shows *Mask: X% of the box*.

The wizard warns when the mask is empty (the shapes are outside the box) or when there are
no shapes. **OK** writes the shapes and the soft edge back to the Shapes table of the form;
**Cancel** leaves the form as it was.

Example: Several Shapes with Position and Rotation
..................................................

The figures below start from the cylinder of *job118* and add two shapes:

1. A **cylinder** of radius 25 px and height 220 px, centered above the first one at
   (150, 150, 230), with **Rot 45** and **Tilt 90**. Tilt 90 lays the cylinder axis (its Z)
   in the XY plane, and Rot 45 turns it 45° around Z, so the rod lies diagonally across the
   top of the particle.
2. A **box** of 180 × 60 × 40 px, centered below at (150, 150, 75), with **Rot 30** and
   **Tilt 20**: a slab turned 30° around Z and tilted 20°.

After **Re-calculate**, the mask is the union of the three shapes, 10.8% of the box.

.. figure:: images/masks/12_geometry_wizard_shapes_3d.jpg
   :width: 100%
   :alt: Three shapes in the Geometry mask wizard

   The three shapes in the 3D volume tab: the diagonal rod on top, the cylinder of *job118*
   in the middle and the tilted slab below. The map opacity was lowered and its threshold
   raised to see the shapes.

.. figure:: images/masks/13_geometry_wizard_shapes_slices.jpg
   :width: 70%
   :alt: The three shapes over the slices of the map

   The same mask in the Slices tab: in the Y slice, the rod (cut across, on top), the
   central cylinder and the tilted slab; in the X slice, the slab and the rod at the sides
   of the cylinder.

To use the shapes, close the wizard with **OK** and save or launch the job. Its mask can
then be chosen as the reference mask of a *Refine3D* or *Class3D* job, and checked there
with the mask wizard as shown above.
