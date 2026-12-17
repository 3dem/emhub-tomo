Create Tomogram Masks
=====================

.. note::

   This guide is a work in progress.

Drawing a mask by hand for every tomogram of a dataset is slow. This guide shows how to draw masks
manually only for a few representative tomograms, use them to train a model, and then apply the
model to infer the masks for the rest of the tomograms. The masks can then be used, for example,
to keep only the particles picked inside (or outside) a cellular compartment.

Before You Start
----------------

* A project with reconstructed tomograms (e.g. from the :doc:`warp_apof_tutorial`).
* The ``MASKSEG`` launcher, an environment with nnU-Net v2 and PyTorch (see :ref:`supported-programs`
  and ``emwrap/maskseg/README.md`` for how to create it). It is not needed to only draw masks.

Jobs Used
---------

.. list-table::
   :header-rows: 1
   :widths: 30 70
   :width: 100%

   * - Job
     - Use
   * - ``emw-maskseg``
     - Train a model with drawn masks and predict the masks of the other tomograms.
   * - ``emw-mask-draw``
     - Draw or correct masks by hand, without training a model.
   * - ``emw-apply-mask``
     - Use masks that already exist as MRC files in a folder.
   * - ``emw-subset-particles``
     - Keep the particles inside or outside the masks of their tomograms.

Steps
-----

#. **Draw masks** for a few representative tomograms. Create an ``emw-maskseg`` job with the
   ``tomograms.star`` as input, mode *Train & Infer* and *Draw the training masks?* set to Yes, and
   open the *Draw tomogram masks* wizard to draw the contours. Only the tomograms with a drawn or
   an accepted mask are used for training, and at least 5 are needed.
#. **Train a model** with the drawn masks. The *Training* section has the working pixel size, the
   network, the number of epochs and the folds; the defaults are the recommended values. Each GPU
   trains one model (fold) at a time.
#. **Infer the masks** for the remaining tomograms with the trained model. With *Train & Infer* this
   is done by the same job. To apply a trained model to other tomograms, use another
   ``emw-maskseg`` job in mode *Infer only* with the model of the first one.
#. **Check the results** and, if needed, draw more masks and train again. The job lists the masks
   it is less confident about, to be checked first. Wrong masks can be corrected with an
   ``emw-mask-draw`` job, and the corrected set used to train a new model.
#. **Use the masks**, e.g. with ``emw-subset-particles`` in mode *Remove by tomogram mask* to keep
   the particles inside (or outside) the masks.
