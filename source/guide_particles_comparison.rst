Particles Comparison
====================

.. note::

   This guide is a work in progress.

Two sets of coordinates or particles of the same tomograms (e.g. from different picking methods or
parameters) often overlap only partially. This guide shows how to merge both sets, analyze their
intersection and differences per tomogram, and remove the particles that are too close to the
edges of the tomograms.

Before You Start
----------------

* A project with two sets of coordinates or particles picked from the same tomograms
  (``optimisation_set.star`` files, e.g. from ``emw-pytom`` and ``emw-pytme``).

Jobs Used
---------

.. list-table::
   :header-rows: 1
   :widths: 30 70
   :width: 100%

   * - Job
     - Use
   * - ``emw-coordinates-compare``
     - Compare a set with a second one (or with itself, to find duplicates) and inspect the
       distances between their coordinates.
   * - ``emw-merge-sets``
     - Merge two or more sets, with control over the overlapping particles and the ones near the edges.
   * - ``emw-subset-particles``
     - Remove duplicates and near-edge particles from a single set.

Steps
-----

#. **Analyze the intersection and differences** per tomogram with an ``emw-coordinates-compare``
   job: give it both sets and a *Maximum distance*, below which two coordinates are considered the
   same particle. Its *Coordinates Distances* view shows the particles found in both sets and the
   ones found only in one of them, and the distance can be changed in the viewer without running
   the job again. Use it to choose the distances for the next steps.
#. **Merge the two sets** with an ``emw-merge-sets`` job. With an *Overlap distance*, a particle
   close to one of an earlier set is merged only once. The *Exclude parts* table can leave parts
   out, e.g. to keep only the particles found in both sets (a consensus).
#. **Remove the particles close to the edges** of the tomograms with the *Edge distance* of the
   same ``emw-merge-sets`` job, or later with an ``emw-subset-particles`` job in mode *Remove
   duplicate / near-edge particles*.
