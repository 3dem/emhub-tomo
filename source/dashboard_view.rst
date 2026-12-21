:orphan:

Dashboard View
==============

The **Dashboard** view of a project shows the quality of its tilt series, as judged by a
tilt analysis job (*emw-tilt-analyze*): the trends of the session, a table with one row per
tilt series, and a window with the tilts of each one. From there you review the tilts,
exclude the bad ones and **Create a subset** of tilt series for the rest of the processing.
For the rest of the project page, see the :doc:`gui_overview`.


Opening the Dashboard
---------------------

The Dashboard is available in projects with at least one tilt analysis job. It opens in two
ways:

* The **Dashboard** button of the project toolbar, next to **Tree** and **Table** (or the
  **Dashboard** button of a project card). It shows the first tilt analysis job.
* The eye icon of the *TiltSeriesAnalysis* output of a tilt analysis job (here
  ``EMwrap/job103``). It switches the project to the Dashboard for that job.

.. figure:: images/dashboard_view/01_open_dashboard.jpg
   :width: 100%
   :alt: The Dashboard button and a TiltSeriesAnalysis output in the Tree view

   The **Dashboard** button (top right) and the *TiltSeriesAnalysis* output of
   ``EMwrap/job103``.

The view refreshes itself every 30 seconds, so it can follow a session while it is being
collected and processed. It stops while the browser tab is hidden and catches up when it is
shown again.

.. figure:: images/dashboard_view/02_dashboard.jpg
   :width: 100%
   :alt: The Dashboard view of a project

   The Dashboard view: *Session trends* on top and the *Tilt series* table below.

Job Selectors
.............

The top right of *Session trends* says which jobs are shown:

* The **tilt series** analyzed and the analysis job, e.g.
  ``WarpMctf/job025/tilt_series.star (EMwrap/job103)``. A project can have several tilt
  analysis jobs: pick another one to show it. Each analysis has its own selection and
  thresholds; unsaved threshold changes are dropped, after a confirmation.
* The **alignment** (e.g. ``WarpTsAlign/job028``) and the **reconstruction** (e.g.
  ``WarpCtfRec/job066``) shown with each tilt series. Only jobs derived from the analyzed tilt
  series are listed. By default the newest job is used, marked *(newest)*; you can pick a
  specific one or *None*. Picking another alignment shows its newest reconstruction.
  When the analyzed tilt series are aligned ones, the job that wrote them is the alignment:
  an alignment job (e.g. ``WarpTsAlign/job028/aligned_tilt_series.star``), or a job that does
  every stage, *Warp OTF* or the *AreTomo3* pipeline, whose own tomograms are then listed
  with the other reconstructions of its aligned tilt series. Tilts cannot be left out of
  aligned tilt series, so analyze the motion corrected ones to create subsets.
* **updated HH:MM:SS**: when the view was last refreshed.

The choices are kept in the page address, so a reload keeps them.

.. figure:: images/dashboard_view/03_job_selectors.jpg
   :width: 80%
   :alt: The job selectors of the Dashboard

   The job selectors, with the alignment one open.


Session Trends
--------------

*Session trends* plots one point per tilt series, in acquisition order, with one panel per
metric, all on the same x axis. A step in all the metrics at once points at the
instrument, a single metric drifting points at the sample. The metrics are:

* **Accumulated motion** (Å): the mean, over the tilts, of the beam-induced motion.
* **Defocus** (µm): the median defocus of the tilts.
* **CTF fit resolution** (Å): the mean resolution reached by the CTF fit; lower is better.
* **Alignment shift roughness** (Å): how irregular the alignment shifts are from one tilt to
  the next. Stage drift is smooth, so a high value suggests mis-registered tilts.

Hover a panel title for what it measures, and a point for all the values of that tilt
series. **Click a point** to open that tilt series (see `The Tilt Series Window`_). The
dotted vertical line marks the tilt series opened last.

The legend gives the status of each tilt series, by color and shape:

* **Good** (green circle), **Needs review** (amber triangle) and **Poor** (red diamond): the
  quality of its data, judged with the `Thresholds`_. The info icon of its row lists the
  reasons.
* **Processing failed** (red square): a processing stage could not process it. If it failed
  after motion correction and CTF (at alignment or reconstruction), its data is still judged
  and shown, with its quality next to the failure (e.g. *Processing failed · Good*), and it
  can still be curated.
* **Processing** (grey ring): still being processed.

The black line is the **rolling median** over 7 tilt series, so a sustained shift stands out
from a single outlier. **N metrics not measured** lists, in its tooltip, the metrics the
pipeline does not measure (emwrap writes them as zeros): they show as *n/a*, without a panel,
and are never used to flag a tilt series. In the example above, a skeleton project without
motion and CTF fit values, only *Defocus* and *Alignment shift roughness* are plotted.


Tilt Series Table
-----------------

The table lists the tilt series, **150 per page**, with ``‹`` / ``›`` to change page.

* **All** / **Needs review** shows every tilt series, or only those *Needs review*, *Poor*
  or *Processing failed*. When the *Too few tilts kept* threshold is set, a third button lists
  the tilt series that would keep fewer tilts than that, with their number.
* **Worst first** sorts by status (Poor and failed first, then Needs review, Processing and
  Good), then by the CTF fit; **Newest first** by acquisition, the last one first. A click
  on a column name sorts by that column, a second click reverses the order.
* **Click a row** to open its tilt series (see `The Tilt Series Window`_).

Columns
.......

.. figure:: images/dashboard_view/08_table_rows.jpg
   :width: 100%
   :alt: Rows of the tilt series table

   Three rows of the table: two *Poor* tilt series, and one that failed at reconstruction
   but whose data is *Good*.

* **Status** and its info icon, with the reasons for the status (e.g. *Only 22 of 37 tilts
  are usable (...)*).
* **Tilts used**: *left after curation / used by the latest stage / collected*. The first
  number is green once the tilt series is marked *Reviewed*, grey if tilts were unticked but
  it is not reviewed yet, and a dash if nothing was unticked. Processing can also drop
  tilts (e.g. deselected or disabled in Warp): its tooltip lists the tilts at each stage
  and the ones dropped.
* **Accum. motion** (Å): the mean and maximum over the tilts.
* **Defocus** (µm): the median and spread over the tilts.
* **CTF fit resolution** (Å): the mean and spread, with the number of tilts off target and
  unusable.
* **Shift roughness** (Å): see `Session Trends`_.
* **Per-tilt QC** and **Stages**: see below.

Columns of metrics the pipeline does not measure show *n/a*. A tilt series still processing
shows the stage in progress instead of its metrics, and one that failed before CTF says
which stage failed.

The Per-Tilt QC Blueprint
.........................

The **Per-tilt QC** column draws one metric of each tilt (the CTF fit resolution, or the
defocus or the motion when it is not measured; the column title says which) as a small
strip, one step per tilt, ordered by tilt angle, with a dotted line at the zero tilt.
Higher is worse. The tilts are colored as in the tilt series window: **red** unusable,
**amber** off target and **grey** dropped by processing; the others are blue. It shows at a
glance where the bad tilts are: at the high tilts on one side, spread over the series, or
all of them.

The **Stages** dots are the processing stages, in order: import, motion correction, CTF
estimation, alignment and reconstruction. A filled blue dot is done, a red square failed,
a grey ring is processing and an empty circle is waiting. Hover them for the name and state
of each stage.

Selection
.........

The **Select** bar ticks or unticks, at once, all the tilt series, or all of one status
(*Good*, *Needs review*, *Poor*, *Processing failed*), with the number selected of each. The
checkbox of each row selects one tilt series. On the right, a summary such as *184 of 184
tilt series selected · 9 tilts excluded (N automatic)* and the save state.

Everything not unticked is selected. The selection (tilt series, excluded tilts and reviewed
marks) is saved in the tilt analysis job (``otf_selection.json``) shortly after each change,
so it is kept for the next visit and for the other users of the project. Users who can only
view the project cannot change it.


The Tilt Series Window
----------------------

A click on a point of *Session trends* or on a row of the table opens the window of that
tilt series. It shows its status and the reasons for it, the number of tilts used, the pixel
sizes and a **Reviewed** checkbox, with who marked it and when.

.. figure:: images/dashboard_view/04_tiltseries_dialog.jpg
   :width: 100%
   :alt: The window of a tilt series

   The window of a *Poor* tilt series, with the -24° tilt selected.

The **Per-tilt QC** tab has:

* One plot per tilt metric (CTF profile correlation, image texture, black area, match with
  the tilt before, field shift...), each tilt marked **within target** (blue), **off
  target** (amber) or **unusable** (red). The dashed lines are the thresholds: amber the
  target, red the reject limit. The boxes next to each title change them (type a value, use
  ``-`` / ``+``, or drag the dashed line), and the page is judged again at once (see
  `Thresholds`_). The caret folds a plot, and **Metrics** chooses which ones are plotted.
* **By tilt angle** / **By acquisition order** orders the plots and the tilt images.
* The **selected tilt**, on the right: its tilt image (click it for a larger view) and its
  **CTF fit**, measured (top) against simulated from the fit (bottom), with the defocus,
  astigmatism and the correlation between them. The plot below compares the measured and
  simulated rotational averages: on low-dose tilts it is the more reliable check of the fit.
* The **Tilt images** strip, with the border of each image colored by its QC.

Click a plot point or an image to select that tilt in both. With the keyboard, ``←`` /
``→`` select the previous or next tilt, ``Enter`` opens or closes the larger view and
``Space`` ticks or unticks the selected tilt.

The **Alignment & tomogram** tab shows the aligned tilt series (in the tilt-series viewer)
next to the tomogram, from the jobs chosen in the `Job Selectors`_. The **Metadata** tab
shows the tilt series STAR file. Both load the first time they are opened.

.. note::

   In a project copied without its binary files, the tilt images, CTF fits and QC plots
   still show (they come from small jpeg and text files), but the **Alignment & tomogram**
   tab reports that the images are not found.


Excluding Tilts and Tilt Series
-------------------------------

By default, all the tilt series and all their tilts are selected. The analysis marks the
**off target** (warn) and **unusable** (bad) tilts, but does not exclude them by itself: the
curation is yours, by hand or with **Propose exclusions**.

* **A tilt**: untick its image in the tilt series window (or press ``Space``). Unticked
  tilts are left out of the subset. Tilts dropped at motion correction cannot be ticked.
* **The tilts of a tilt series by QC**: the **Keep** menu of the window keeps *All tilts*,
  the *Within target + off target* ones (leaves out the unusable tilts) or the *Within
  target only*; it shows *Custom* after changes by hand, and the number of tilts kept.
* **A whole tilt series**: untick its row in the table, or all the tilt series of a status
  in the *Select* bar.

Changing the tilts of a tilt series marks it as **Reviewed**; the checkbox in its window
also sets or clears the mark by hand.

Thresholds
..........

**Thresholds** opens the thresholds used to judge the tilts and the tilt series, in three
groups:

* **Tilts: motion and CTF**: accumulated and early motion, CTF fit resolution (with a target
  that grows with the tilt angle), CTF profile correlation and figure of merit, astigmatism
  and defocus.
* **Tilts: image content**, measured on the tilt images: blank, blacked out, a different
  field from the tilt before, or shifted from the first tilt; and whether to also leave out
  the tilts acquired after one that lost the field.
* **Tilt series**: the share of dropped or unusable tilts, or of tilts with high early
  motion, above which a tilt series *Needs review*; the share of usable tilts below which it
  is *Poor*; and the optional *Too few tilts kept* limit.

A tilt past a **target** (amber) is off target; past a **reject limit** (red) it is unusable.
An empty box turns a threshold off. The checkbox of a row shows or hides its plot in the tilt
series windows. Each box is grey with the default value, yellow when changed and not saved,
and green when saved with a value other than the default.

Changes apply to the page at once, but are written to the tilt analysis job's
``tilt_qc_config.json`` only with **Save configuration file**. **Defaults** restores the
default values, **Discard changes** goes back to the saved ones, and the menu on the left
loads the thresholds of another configuration file of the project. A tilt curation job
(*emw-tilt-curation*) can load the same file.

.. figure:: images/dashboard_view/05_thresholds.jpg
   :width: 80%
   :alt: The Thresholds window

   The Thresholds window.

Propose Exclusions
..................

**Propose exclusions** applies the curation rule to the selected tilt series: it proposes
to leave out the unusable tilts, and the tilts acquired after one that lost the field
(blank, blacked out, a different field or shifted) on the same side of the tilt series. The
confirmation lists how many tilts it would untick and why, and the tilt series that would
keep too few tilts (below *Too few tilts kept*, or else the *Poor* limit). Those are not
deselected: look at them and untick them if they are not worth keeping. The tilt series
whose tilts you already curated are left alone, unless you clear that option.

With **Untick them**, the proposed tilts are unticked and marked *auto* in each tilt series
window. Tick one again to keep it: it is not proposed again.

.. figure:: images/dashboard_view/06_propose_exclusions.jpg
   :width: 50%
   :alt: The Propose exclusions confirmation

   The Propose exclusions confirmation.


Creating a Subset
-----------------

**Create subset** launches an EMwrap subset job from the motion-correction output of the
analysis (the tilt series STAR file), with the selected tilt series and without their
unticked tilts. Tilt series not motion corrected yet are left out. The selection and the
subset made from it are recorded in the tilt analysis job (``otf_selection.json``). A message
above the trends confirms the new job, and lists the selected tilt series that were left out.
The new job appears in the project, and its output can be used as the input of the next
jobs.

.. figure:: images/dashboard_view/07_create_subset.jpg
   :width: 50%
   :alt: The Create subset confirmation

   The Create subset confirmation.
