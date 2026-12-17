:orphan:

Create Tomogram Masks
=====================

.. note::

   This guide is a work in progress.

Drawing a mask by hand for every tomogram of a dataset is slow. This guide shows how to draw masks
manually only for a few representative tomograms, use them to train a model, and then apply the
model to infer the masks for the rest of the tomograms.

Before You Start
----------------

* A project with reconstructed tomograms (e.g. from the :doc:`warp_apof_tutorial`).

Steps
-----

#. **Draw masks** for a few representative tomograms.
#. **Train a model** with the drawn masks.
#. **Infer the masks** for the remaining tomograms with the trained model.
#. **Check the results** and, if needed, draw more masks and train again.
