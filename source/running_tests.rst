Running Tests
==============

**emwrap** ships integration tests that run a small real processing pipeline end-to-end (import, alignment, CTF, reconstruction, and optionally particle extraction/refinement) against a shared tilt-series dataset, and check that every job in the pipeline finishes successfully and produces the expected output files. There is also a single-particle (SPA) on-the-fly test, ``spa_betagal``, described at the end of this page.

Tests are exposed as subcommands of the ``./emh`` entry point, through the ``--test`` action:

.. code-block:: bash

   # List the available tests
   ./emh --test list

   # Show the options for a specific test
   ./emh --test apof_warp -h
   ./emh --test apof_aretomo3 -h

   # Run a test
   ./emh --test apof_warp
   ./emh --test apof_aretomo3


Test Data
---------

Both ApoF tests run against the same dataset, ``WarpApofTutorial`` (5 apoferritin tilt series from
EMPIAR-10491) -- see :doc:`test_data` for how to download it, its expected folder layout, and
the acquisition parameters used when importing it.

Both ``apof_warp`` and ``apof_aretomo3`` resolve the dataset automatically at
``$ROOT/testdata/WarpApofTutorial`` (via ``TestData.get_dataset_path('WarpApofTutorial')``) --
no further configuration is needed. If the folder does not exist on disk, the tests fail
immediately with a message explaining how to download it.


Common Options
---------------

Both ApoF tests share the same base set of options (defined in the shared ``TestApoF`` test case):

.. list-table::
   :header-rows: 1
   :widths: 20 60 20
   :width: 100%

   * - Option
     - Description
     - Default
   * - ``--project``, ``-p PATH``
     - Project folder where the test pipeline is run. When omitted, a temporary folder is created and removed automatically at the end of the test; passing a path keeps the outputs around for inspection.
     - temporary folder
   * - ``--ts NAME``
     - Restrict the run to a single tilt series (e.g. ``TS_11``) instead of all of them.
     - ``*`` (all)
   * - ``--gpus``, ``-g N``
     - Number of GPUs to request for GPU-enabled jobs.
     - ``1``
   * - ``--dry``
     - Dry run: load and validate the workflow and print which jobs would run, without actually launching them.
     - off
   * - ``-v``, ``--verbose``
     - Increase the verbosity of the underlying ``unittest`` output. Can be repeated (``-vv``).
     - off


Available Tests
-----------------

apof_warp
..........

Runs the Warp-based ApoF preprocessing pipeline (``TestApoFWarp``). It adds one extra option on top of the common ones:

.. list-table::
   :header-rows: 1
   :widths: 20 60 20
   :width: 100%

   * - Option
     - Description
     - Default
   * - ``--workflow``, ``-w {small,medium,large,full,full-continue,otf}``
     - Selects how much of the pipeline to run (see below).
     - ``small``

The ``--workflow`` choices run progressively more of the pipeline (the same jobs as the
``apof-warp-tutorial-part1`` and ``apof-warp-tutorial-part2`` workflows of the :doc:`warp_apof_tutorial`):

* ``small`` -- preprocessing only: ``emw-import-ts``, ``emw-warp-mctf`` (motion correction and CTF), ``emw-warp-tsalign`` (tilt-series alignment), and ``emw-warp-reconstruct`` (3D CTF and reconstruction).
* ``medium`` -- the ``small`` jobs plus template matching and particle export: ``emw-pytom-create_template``, ``emw-pytom``, and ``emw-warp-export_particles``.
* ``large`` -- all of part1: the ``medium`` jobs plus ``relion.initialmodel.tomo``, ``relion.refine3d.tomo``, ``emw-relion-mask_create``, and ``emw-warp-mtools_create`` (the M population).
* ``full`` -- part1 chained with the part2 M refinements (``emw-warp-mcore``, ``emw-warp-estimate_weights``, ``emw-warp-mtools_resample``).
* ``full-continue`` -- only the part2 M refinements, continuing from the last successful ``emw-warp-mtools_create`` job of an existing project (by default the current folder when ``--project`` is not given).
* ``otf`` -- runs preprocessing in on-the-fly (OTF) mode instead, using a single combined ``emw-warp-otf`` job (motion correction, CTF, alignment, and reconstruction) after ``emw-import-ts``, rather than the separate ``small``-style steps.

Examples:

.. code-block:: bash

   # Run the default (small) workflow with a temporary project folder
   ./emh --test apof_warp

   # Run the medium workflow, keeping outputs, using 2 GPUs
   ./emh --test apof_warp --workflow medium --project /tmp/apof_warp_run --gpus 2

   # Only check that the workflow and test data are set up correctly
   ./emh --test apof_warp --dry


apof_aretomo3
..............

Runs the AreTomo3-based ApoF preprocessing pipeline (``TestAretomo3ApoF``), always starting with ``emw-import-ts``. It adds one extra option on top of the common ones:

.. list-table::
   :header-rows: 1
   :widths: 20 60 20
   :width: 100%

   * - Option
     - Description
     - Default
   * - ``--workflow``, ``-w {pipeline,modular,full}``
     - Selects which AreTomo3 jobs to run (see below).
     - ``pipeline``

* ``pipeline`` -- ``emw-aretomo3``, which performs tilt-series alignment and reconstruction in a single job.
* ``modular`` -- the same steps as separate jobs: ``emw-warp-mctf`` (motion correction and CTF), ``emw-aretomo3-align`` (tilt-series alignment), and ``emw-aretomo3-reconstruct`` (reconstruction).
* ``full`` -- both: the ``pipeline`` job and the ``modular`` jobs.

.. code-block:: bash

   # Run the default (pipeline) workflow with a temporary project folder
   ./emh --test apof_aretomo3

   # Run the modular workflow, keeping outputs
   ./emh --test apof_aretomo3 --workflow modular --project /tmp/apof_aretomo3_modular

   # Run a single tilt series, keeping outputs, with verbose unittest output
   ./emh --test apof_aretomo3 --ts TS_11 --project /tmp/apof_aretomo3_run -v


spa_betagal
............

Runs the single-particle (SPA) on-the-fly pipeline (``TestSpaBetagal``, from the internal ``spa-otf`` workflow) on the
beta-galactosidase movies of the RELION 3.0 tutorial. Unlike the ApoF tests, this dataset is not downloaded with
``./emh --test data``: it is read from ``$EMHUB_TESTDATA/relion30_tutorial`` (with the movies and ``gain.mrc``
in its ``Movies`` folder), or from the folder given with ``--data``. It needs the ``MOTIONCOR3``, ``CTFFIND``,
``CRYOLO`` and ``RELION`` launchers (see :doc:`supported_programs`).

It accepts ``--project``, ``--gpus``, ``--dry`` and ``-v`` as described in `Common Options`_ (but not ``--ts``), plus:

.. list-table::
   :header-rows: 1
   :widths: 20 60 20
   :width: 100%

   * - Option
     - Description
     - Default
   * - ``--data PATH``
     - Folder with the RELION 3.0 tutorial data.
     - ``$EMHUB_TESTDATA/relion30_tutorial``
   * - ``--movies PATTERN``
     - Pattern of the movies to use, inside the ``Movies`` folder (e.g. ``'*_0002[1-4]_*.tiff'`` for a few of them).
     - ``*.tiff``
   * - ``--mode {preprocessing,2d}``
     - ``preprocessing`` imports the movies and runs ``emw-preprocessing`` (MotionCor3, ctffind, crYOLO and extraction); ``2d`` also runs Relion 2D classification in batches (``emw-rln2d``).
     - ``preprocessing``

.. code-block:: bash

   # Preprocess only 4 movies, keeping outputs
   ./emh --test spa_betagal --movies '*_0002[1-4]_*.tiff' --project /tmp/spa_betagal_run

   # Preprocessing followed by 2D classification
   ./emh --test spa_betagal --mode 2d --project /tmp/spa_betagal_2d
