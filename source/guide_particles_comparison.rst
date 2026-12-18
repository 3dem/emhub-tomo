:orphan:

Coordinates Comparison
======================

The *EMwrap Coordinates Compare* job (``emw-coordinates-compare``) measures the distances
between coordinates (or particles), tomogram by tomogram, and shows the result in its
**Coordinates Distances** view: a table with the counts of each tomogram and the tomogram
with every coordinate colored by what it is. It has two uses:

* **A set compared to itself**, to find the **duplicates**: coordinates so close to another
  one that they are the same particle (e.g. after picking with overlapping windows, merging
  sets, or a refinement that moved particles onto each other). They can then be removed with
  one click.
* **A set compared to another one**, to check what two sets have **in common** and what
  each one found **alone**: e.g. two picking programs (PyTom and pyTME), two versions of the
  same program, or the same program with different parameters. The sets can then be merged.

In both cases the coordinates **near the edges** of the tomograms can be set apart and left
out. All the distances are kept by the job, so the view recomputes the sets at any distance
without running the job again. The tomogram is shown in the :doc:`tomogram_viewer`, with the
options described there.


Before You Start
----------------

* A project with one or two sets of coordinates or particles (*TomoCoordinates* or
  *TomoParticles*, ``optimisation_set.star``) of the same tomograms. Only coordinates with the
  same tomogram name (``rlnTomoName``) are compared.
* To set apart the coordinates near the edges, the sizes of the tomograms must be known
  (``rlnTomoSizeX/Y/Z`` in the ``tomograms.star`` of the sets).


Running the Comparison
----------------------

Add an *EMwrap Coordinates Compare* job from the job menu. Its form has:

* **Input set**: the coordinates or particles to compare (set **A**).
* **Compare to itself (duplicates)?**: *Yes* to look for duplicates in the input set; *No* to
  compare it to a **Second set** (set **B**), which then appears below.
* **Maximum distance (Å)**, in the *Distances* tab: coordinates closer than this are
  neighbours (duplicates, or present in both sets). It is only the distance the view shows
  first: it can be changed there.

.. figure:: images/guide_particles_comparison/01_compare_form.jpg
   :width: 70%
   :alt: The form of an emw-coordinates-compare job

   The form of a job comparing the particles of a 3D classification to themselves, with a
   maximum distance of 50 Å.

The job is fast (seconds to minutes): it computes the distance matrix of every tomogram and
writes it to ``distances.npz``. Positions are in Å and include the refined shifts of the
particles, so sets with different pixel sizes or binnings can be compared.

The job has no output set: its result is the **Coordinates Distances** output. Click its eye
icon to open the view: the table of tomograms on the left and the tomogram of the selected
row on the right (the first one at first; click the cube icon of another row to show it).


Finding Duplicates
------------------

With **Compare to itself**, the table has a row per tomogram with its **Coordinates**, and how
many are **Near edge**, **Duplicates** and **Kept**. The title of the view sums them up for
all the tomograms.

.. figure:: images/guide_particles_comparison/05_self_job_tree.jpg
   :width: 35%
   :alt: A coordinates comparison of a set to itself in the Tree view

   ``EMwrap/job123`` compares the particles of ``Class3D/job065`` to themselves.
   ``EMwrap/job124`` below is the subset without the duplicates.

Of the coordinates within the distance of each other, one is **kept** and the others are
**duplicates**. The kept one is the one with the highest score: the first of
``rlnLCCmax``, ``rlnAutopickFigureOfMerit``, ``rlnScore``, ``rlnConfidence`` and
``rlnMaxValueProbDistribution`` found in the set (the title of the view says which one).
Without a score, the last one is kept, as Relion's *remove duplicates* does.

.. figure:: images/guide_particles_comparison/06_self_view.jpg
   :width: 100%
   :alt: The Coordinates Distances view of a set compared to itself

   The duplicates of a set at 50 Å: in ``TS_45``, 798 of the 2044 particles are duplicates
   (magenta) and 27 are near the edges (red).

In the tomogram, the **Kept** coordinates are orange, the **Duplicates** magenta and the
**Near edge** ones red. The bar above the tomogram has a group per set, with a checkbox to
show or hide it, its color (click it to change it) and its count.

Removing the Duplicates
.......................

Choose the distance in the bar above the tomogram (**Duplicates … within N Å**, see
`Choosing the Distances`_) and check the result on a few tomograms. Then click **Remove
duplicates** (or **Remove duplicates / edges** with an edge distance) at the top of the
table. It launches an *EMwrap Subset Particles* job (``emw-subset-particles``), mode *Remove
duplicate / near-edge particles*, with the distances shown: its output is the set without the
duplicates and the coordinates near the edges. The job computes the distances again with the
same rule, so its counts are those of the table.

The same job can also be added from the job menu, giving the **Duplicates distance** and the
**Edge distance** in its form.


Comparing Two Sets
------------------

Without **Compare to itself**, the job compares the input set (**A**) with the **Second
set** (**B**). Use it to see how much two picking runs agree, for example:

* Two programs (PyTom vs pyTME) on the same tomograms and template.
* Two versions of a program, e.g. pyTME 0.3.3 vs 0.3.6 below.
* The same program with different parameters (template, mask, angular sampling, number of
  peaks...), or picked coordinates vs the particles kept after classification.

.. figure:: images/guide_particles_comparison/02_cross_job_tree.jpg
   :width: 70%
   :alt: A coordinates comparison of two sets in the Tree view

   ``EMwrap/job059`` compares the coordinates of two template matching jobs with different
   pyTME versions.

The table has a row per tomogram with the number of coordinates of **A** and **B**, how many
are **Near edge**, and the three parts:

* **A - B**: coordinates of A without a coordinate of B within the distance (found only by A).
* **B - A**: coordinates of B without one of A within the distance (found only by B).
* **A & B**: coordinates of A with a coordinate of B within the distance (found by both).

.. figure:: images/guide_particles_comparison/03_cross_view.jpg
   :width: 100%
   :alt: The Coordinates Distances view of two sets

   pyTME 0.3.3 (A) vs 0.3.6 (B) at 50 Å, with an edge distance of 200 Å. B - A is 0 in
   every tomogram: the particles found by 0.3.6 are a subset of those found by 0.3.3.

In the tomogram, **A - B** is orange, **B - A** blue, **A & B** green and **Near edge** red.
The coordinates of B that are in A & B are at the same places as those of A and are not drawn
again. Hide a part with its checkbox to see the others better: e.g. only *B - A* shows what
the second run found that the first one missed.

.. figure:: images/guide_particles_comparison/04_cross_sets_edge.jpg
   :width: 80%
   :alt: The sets of two compared coordinate sets over the tomogram

   The parts over the tomogram. The red band is the edge margin (200 Å): the coordinates in it
   are *Near edge* and left out of the other parts.

Merging the Sets
................

Each count of *A - B*, *B - A* and *A & B* in the table has a checkbox, all checked at first.
Uncheck the parts to leave out of some tomograms and click **Merge**: it launches an *EMwrap
Merge Sets* job (``emw-merge-sets``) with both sets and:

* The distance as its **Overlap distance**: a particle of B within it of one of A is merged
  once (the one of A).
* The unchecked parts as its **Exclude parts**. For example, leaving out *A - B* and *B - A*
  in every tomogram keeps only the particles found by both sets (a **consensus**); keeping
  everything is their **union** without duplicates.
* The edge distance as its **Edge distance**: the particles near the edges are not merged.

The same job can be added from the job menu, to merge two or more sets with these options.


Choosing the Distances
----------------------

The bar above the tomogram has an input next to the set each distance decides:

* **within … Å** next to **Duplicates** (a set compared to itself) or **A & B** (two sets):
  the distance below which two coordinates are the same particle. The job's *Maximum
  distance* at first. A good value is about the radius of the particle: smaller and true
  duplicates are missed, larger and neighbouring particles are taken for duplicates.
* **within … Å** next to **Near edge**: the coordinates closer than this to the faces of the
  tomogram box (in X, Y and Z) are set apart. It starts at the same value as the distance;
  ``0`` sets none apart. The margin is drawn over the tomogram as a translucent red band, so
  you can see what it removes. Template matching often finds false peaks along the edges of
  a tomogram, where the reconstruction is poor. Keep in mind that a thin lamella has little
  room in Z: a large edge distance can remove most of it.

Type a value and press ``Enter``: the sets are recomputed, and the tomogram, the counts of the
table and the summary in its title follow the new distances. The **Remove duplicates** and
**Merge** buttons use the distances shown. The near-edge input is shown only when the sizes of
the tomograms are known.


Jobs Used
---------

.. list-table::
   :header-rows: 1
   :widths: 30 70
   :width: 100%

   * - Job
     - Use
   * - ``emw-coordinates-compare``
     - Compare a set with itself (duplicates) or with a second set, and inspect the result in
       its *Coordinates Distances* view at any distance.
   * - ``emw-subset-particles``
     - Mode *Remove duplicate / near-edge particles*: a set without its duplicates and the
       particles near the edges (the **Remove duplicates** button).
   * - ``emw-merge-sets``
     - Merge two or more sets without their overlaps, leaving out some parts and the
       particles near the edges (the **Merge** button).
