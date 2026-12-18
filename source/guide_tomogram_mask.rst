:orphan:

Create Tomogram Masks
=====================

Drawing a mask by hand for every tomogram of a dataset is slow. This guide shows how to draw masks
manually only for a few representative tomograms, use them to train a segmentation model, and then
apply the model to infer the masks for the rest of the tomograms. The masks can then be used, for
example, to keep only the particles picked inside (or outside) a cellular compartment such as the
nucleus.

The screenshots come from a project of *Chlamydomonas* lamellae with 172 tomograms, where a model of
the nuclear region was trained on the masks of 26 tomograms.

Before You Start
----------------

* A project with reconstructed tomograms (e.g. from the :doc:`warp_apof_tutorial`).
* The ``MASKSEG`` launcher, an environment with nnU-Net v2 and PyTorch (see :ref:`supported-programs`
  and ``emwrap/maskseg/README.md`` for how to create it). It is not needed to only draw masks.
* For the training, one or more GPUs. Each GPU trains one model (fold) at a time.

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
     - Use masks that already exist as MRC files in a folder, or the masks of another set.
   * - ``emw-subset-particles``
     - Keep the particles inside or outside the masks of their tomograms.

All of them write a *Tomograms* output (``tomograms.star``) with the mask of each tomogram (the
``emwTomoMask`` column: ``masks/<tomoName>.mrc``, on the tomogram grid, 1 inside the mask). This
output is the input of the next job, so the jobs can be chained: draw, train and predict, correct,
use.

.. figure:: images/tomogram_mask/01_mask_jobs.jpg
   :width: 30%
   :alt: The mask jobs in the Tree view

   Masks from a folder (``emw-apply-mask``, job104), a model trained and applied to all the
   tomograms (``emw-maskseg``, job105) and the predictions corrected by hand
   (``emw-mask-draw``, job106).


Steps
-----

#. **Draw masks** for a few representative tomograms: create an ``emw-maskseg`` job with mode
   *Train & Infer* and draw them in its wizard (`Drawing Masks by Hand`_). At least 5 are needed;
   more, from different sessions, give a better model.
#. **Train a model** with the drawn masks (`Training a Model`_).
#. **Infer the masks** for the remaining tomograms with the trained model. With *Train & Infer*
   this is done by the same job (`Inferring the Masks`_).
#. **Check the results** and correct the wrong masks (`Checking and Correcting the Masks`_). The
   corrected set can be used to train a new model.
#. **Use the masks** (`Using the Masks`_).


Drawing Masks by Hand
---------------------

The masks are drawn in the **Draw tomogram masks** wizard, of an ``emw-maskseg`` or an
``emw-mask-draw`` job:

#. Create the job (see :doc:`gui_overview` for how to add a job) and select its *Input
   tomograms*: the ``tomograms.star`` of a *Tomograms* output. With ``emw-mask-draw`` it can also
   be a set of coordinates or particles, to see them inside or outside the mask while drawing.
#. With ``emw-maskseg``, keep *Draw the training masks?* on (the default).
#. Click the wand icon next to the **Drawings** table to open the wizard. The table is filled by
   the wizard (one row per drawn tomogram), so it is not edited by hand.

.. figure:: images/tomogram_mask/02_maskseg_form.jpg
   :width: 55%
   :alt: The Drawings table of an emw-maskseg job and the wand icon

   The *Drawings* table of an ``emw-maskseg`` job, with the wand icon that opens the wizard.

The wizard has the tomograms of the input set on the left and the selected one in the tomogram
viewer on the right, in the **Slices** tab (see :doc:`tomogram_viewer`).

.. figure:: images/tomogram_mask/03_wizard.jpg
   :width: 100%
   :alt: The Draw tomogram masks wizard

   The *Draw tomogram masks* wizard of an ``emw-maskseg`` job: 25 tomograms used for the
   training, and the drawing of the first one (a contour on Z slice 264 and the two lamella
   borders on Y slice 528).

The left column has:

* The **list of tomograms**, with what was drawn on each one. The drawn ones have a green bar and
  a *drawn* (or *accepted*) chip. Masks predicted with low confidence by ``emw-maskseg`` have a
  *flagged* chip, with the reason in its tooltip. **Previous** and **Next** move along the list.
* The size and pixel size of the selected tomogram, and the name of its input mask, if it has one.
* The **Mode**, how the mask of the tomogram is made (see below).
* The **contours and borders** drawn on it, as chips: click one to go to its slice, or its ``x``
  to remove it. The trash icon deletes the whole drawing of the tomogram.

Drawing Tools
.............

The drawing tools are in the **Mask drawing** box, next to the sections:

* **Contours** (Z slices): click points around the region on a Z section, and click the first
  point to close the contour. Drag a point to move it, right-click a point to remove it. Draw a
  contour on a few Z slices (one per slice): between two contours the shape is interpolated, and
  beyond the first and last ones it is that of the nearest one, up to the borders. On a slice
  without a contour, the button goes to the slice of the contour.
* **Lamella borders** (Y / X slices): click the start and the end of the lower border, and then
  of the upper border, as straight lines on a Y or X section. Drag an end to move it, right-click
  a line to remove it. The lines of a border make a plane, so a tilted lamella can be followed;
  the mask is between the two planes.
* **Move mask** (all slices): drag on any slice to move all the contours and borders together.

The **Clean** button of the toolbar (the arrow) undoes the last change of the drawing, step by
step. The **Mask** button shows or hides the input mask and changes its color and opacity. The
region of the contours is filled in orange (red when it is subtracted), and the sections are shaded
outside the borders. The mouse wheel zooms the sections, as in the tomogram viewer.

.. figure:: images/tomogram_mask/04_contours.jpg
   :width: 60%
   :alt: A contour on a Z section

   The *Contours* tool: the contour of the nuclear region on Z slice 264 (orange points and
   fill) over the input mask (green), with the lamella borders on the Y section.

.. figure:: images/tomogram_mask/05_borders.jpg
   :width: 70%
   :alt: The lamella borders on a Y section

   The *Lamella borders* tool: the lower (blue) and upper (pink) borders on a Y section, with
   their ends.

Modes
.....

.. list-table::
   :header-rows: 1
   :widths: 20 80
   :width: 100%

   * - Mode
     - Mask of the tomogram
   * - Draw
     - The region of the contours, between the borders. The input mask is replaced.
   * - Add
     - The input mask plus the region of the contours.
   * - Subtract
     - The input mask without the region of the contours.
   * - Keep
     - The input mask, only cut to the borders.
   * - Accept
     - The input mask as it is, used for the training (``emw-maskseg`` only).
   * - No mask
     - No mask for this tomogram (with ``emw-maskseg``: not used for the training, nor predicted).

*Add*, *Subtract*, *Keep* and *Accept* need an input mask.

Saving the Drawing
..................

**OK** writes the drawings to the *Drawings* table of the job form, and **Cancel** closes the
wizard without changes. The wizard only draws: **Save** or **Launch** the job as usual. The
masks are computed when the job runs, in parallel, and written to the output ``tomograms.star``.
An ``emw-mask-draw`` job also writes ``drawn.json``, with the fraction of each tomogram in its mask.
With *Keep the masks of the tomograms not drawn?* on, the other tomograms of an ``emw-mask-draw``
job keep their input mask.


Training a Model
----------------

The ``emw-maskseg`` job trains an `nnU-Net v2 <https://github.com/MIC-DKFZ/nnUNet>`_ model on
the masks of some tomograms. The training masks come from *Draw the training masks?*:

* **Yes**: only the tomograms with a **drawn** or an **accepted** mask in the wizard are used for
  the training. The wizard counts them (*for training*). An input mask that is not accepted is not
  used.
* **No**: the masks that the input tomograms already have (e.g. the output of ``emw-mask-draw``
  or ``emw-apply-mask``). All the tomograms with a mask are used, and with *Train & Infer* the
  masks of the others are predicted.

At least 5 training tomograms are needed. The **Mode** of the job is *Train & Infer* (train, then
predict the other tomograms), *Train only* or *Infer only* (see `Inferring the Masks`_).

Each tomogram and its mask are reduced to a coarse working grid, where the network learns the mask
from the tomogram. Some tomograms are kept out of the training to check the model on tomograms it
has not seen (validation). The **Training** tab has the parameters; the defaults are the
recommended values:

.. list-table::
   :header-rows: 1
   :widths: 30 70
   :width: 100%

   * - Parameter
     - Use
   * - Working pixel size (Å)
     - The grid the network works on. *40* is enough for large compartments such as the nucleus,
       and fast; *20* gives finer edges, but is slower and needs more GPU memory.
   * - Network
     - *U-Net* (the nnU-Net default), or the larger *Residual encoder U-Net (ResEnc M)* for
       difficult cases.
   * - Epochs
     - How long to train. *250* takes about 1.5 h per model on one GPU at 40 Å/px; *50* or *100*
       for quick tests, *500* or *1000* when the validation still improves.
   * - Folds
     - *1*: one model, validated on about 15% of the tomograms (*Validation tomograms (%)*).
       *5*: cross-validation, 5 models each validated on a fifth of the tomograms. Every tomogram
       is validated once, and the prediction averages the 5 models. Use several GPUs.
   * - Split by session?
     - Keep the tomograms of a session together, all in training or all in validation, so the
       validation is on sessions the model has not seen.
   * - Mask threshold
     - Which voxels of the working grid are mask (0.5 keeps the edge where it was drawn).

.. figure:: images/tomogram_mask/06_training_params.jpg
   :width: 55%
   :alt: The Training tab of an emw-maskseg job

   The *Training* tab: 5 folds of 250 epochs at 40 Å/px.

The *Compute* tab sets the GPUs and the threads, and the queue (see :doc:`queues`). With 5 folds
on 5 GPUs, the 5 models train at the same time.

Checking the Training
.....................

The **Analyze Results** row of the job card opens the results of the training, also while the job
runs. The table has a row for the whole training (*Overall*), the *Training set* (the training and
validation tomograms of each fold), the *Predictions* and one row per fold, with its epochs,
losses, pseudo Dice and number of training / validation tomograms. Select a row to see its plots.

The *Overall* plots are the training and validation losses and the pseudo Dice of each fold per
epoch, and the **validation Dice** of each tomogram: the overlap of its predicted and its given
mask, predicted by the fold that did not train on it (1 is identical, above 0.9 is good). The same
values, and the boundary error in Å, are in the ``report.json`` of the job.

.. figure:: images/tomogram_mask/07_training_results.jpg
   :width: 100%
   :alt: The Analyze Results view of an emw-maskseg job

   The training of 5 folds: losses per epoch and a mean validation Dice of 0.902 (21 of the 25
   validated tomograms at 0.9 or above).


Inferring the Masks
-------------------

With *Train & Infer*, the job predicts the masks of all the tomograms that were not used for the
training, after the training. To apply a trained model to other tomograms (e.g. a new session),
create another ``emw-maskseg`` job in mode **Infer only**, with the new tomograms as input and the
*TomoMaskModel* output (``model.json``) of the first job as *Model*. With *Only tomograms without a
mask?* on (the default), only the tomograms without a mask are predicted.

The **Inference** tab has:

* **Probability threshold**: the mask is where the predicted probability is at least this value
  (0.5).
* **Clean up the masks?**: keep only the main regions of each mask and fill their holes.
* *Check masks above uncertain ratio* and *Check masks above folds disagreement* (expert): the
  limits to flag a predicted mask to be checked.

The job writes the outputs *Tomograms* (the drawn, accepted and predicted masks) and
*TomoMaskModel*, and, for the predictions, ``previews/<tomoName>.png`` (the central slices with
the mask outline), ``confidence.json`` (the confidence of each mask) and ``flagged.txt`` (the
masks to check).


Checking and Correcting the Masks
---------------------------------

The **Predictions** row of *Analyze Results* plots the confidence of the predicted masks: the
fraction of uncertain voxels (probability 0.2 to 0.8) and, with several folds, how much the folds
disagree. The masks above the limits are flagged in red, *To check*.

.. figure:: images/tomogram_mask/08_predictions.jpg
   :width: 80%
   :alt: The confidence of the predicted masks

   The confidence of 147 predicted masks, 9 of them to check (red), and the part of each
   tomogram in its mask.

To look at a mask, open the *Tomograms* output of the job in the table viewer and the tomogram
in the tomogram viewer: its mask is drawn over the sections, and the **Mask** button of the
toolbar shows or hides it (see :doc:`tomogram_viewer`).

.. figure:: images/tomogram_mask/09_predicted_mask.jpg
   :width: 45%
   :alt: A predicted mask in the tomogram viewer

   A predicted mask of the nuclear region (green) in the tomogram viewer.

Some wrong masks are predicted with confidence, so check the previews of all of them, not only the
flagged ones. To correct them, create an ``emw-mask-draw`` job with the *Tomograms* output of
``emw-maskseg`` as input. Its wizard shows the predicted masks as input masks, and the flagged
ones with a *flagged* chip. Redraw them (*Draw*), or fix them with *Add*, *Subtract* or *Keep*.

.. figure:: images/tomogram_mask/10_correct_flagged.jpg
   :width: 100%
   :alt: A flagged prediction corrected in the emw-mask-draw wizard

   A flagged prediction (green, the input mask) replaced by a drawn contour (orange) in an
   ``emw-mask-draw`` job.

To improve the model, train a new ``emw-maskseg`` job on the corrected masks: with the
``emw-mask-draw`` output as input, either accept the corrected masks in its wizard, or turn *Draw
the training masks?* off to use all the masks of the input (with *Keep the masks of the tomograms
not drawn?* off in ``emw-mask-draw``, only the corrected ones have a mask).


Using the Masks
---------------

The ``tomograms.star`` with the masks is used by:

* ``emw-subset-particles``, mode *Remove by tomogram mask*: keep the particles inside (or outside)
  the mask of their tomogram, e.g. the particles picked in the nucleus.
* ``emw-pytom`` and ``emw-pytme`` (*Apply mask?*): template matching only inside the masks.
* ``emw-apply-mask``: the masks of another set, e.g. to invert them or to leave out some.
* The tomogram viewer, with its **Mask** button.
