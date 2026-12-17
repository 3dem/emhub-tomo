:orphan:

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

* A project with two sets of coordinates or particles picked from the same tomograms.

Steps
-----

#. **Merge the two sets** of coordinates/particles (e.g. with the ``emw-merge-sets`` job).
#. **Analyze the intersection and differences** per tomogram: particles found in both sets and
   particles found only in one of them.
#. **Remove the particles close to the edges** of the tomograms.
