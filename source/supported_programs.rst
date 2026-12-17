Supported Programs
==================

Program Launchers
-----------------

In **emwrap**, external programs can be defined by specifying "program launchers". The idea of the launcher is to create a bash script that wraps the program call and sets up the necessary environment. For example, the launcher can load cluster modules, source bash files, or set up environment variables. In that way, the code from **emwrap** just needs to call the launcher without taking care of local installation details.

Jobs implemented in **emwrap** itself are launched via ``emh --launch MODULE`` (configured as the ``EMWRAP`` launcher, typically ``${CONFIG_DIR}/emh --launch``). Submitting jobs from the Relion GUI uses the ``relion_dispatcher`` entry of the configuration (typically ``${CONFIG_DIR}/emh --submit``).

Launchers are defined in the *programs* section of the site configuration file, ``emwrap_config.json`` in the installation folder (the file the *EMWRAP_CONFIG* variable points to):

.. code-block:: json

   "programs": {
        "EMWRAP": {"launcher": "${CONFIG_DIR}/emh --launch"},
        "WARP": {"launcher": "${SITE_SCRIPTS}/warp_launcher.sh"},
        "PYTOM": {"launcher": "${SITE_SCRIPTS}/pytom_launcher.sh"},
        "PYTME": {"launcher": "${SITE_SCRIPTS}/pytme_launcher.sh"},
        "RELION": {"launcher": "${SITE_SCRIPTS}/relion_launcher.sh"},
        "MOTIONCOR3": {"launcher": "${SITE_SCRIPTS}/motioncor3.sh", "version": 3},
        "ARETOMO2": {"launcher": "${SITE_SCRIPTS}/aretomo2.sh"},
        "ARETOMO3": {"launcher": "${SITE_SCRIPTS}/aretomo3.sh"},
        "IMOD": {"launcher": "${SITE_SCRIPTS}/imod_launcher.sh"},
        "CTFFIND": {"launcher": "${SITE_SCRIPTS}/ctffind5.sh", "version": 5},
        "CRYOLO": {
            "launcher": "${SITE_SCRIPTS}/cryolo_launcher.sh",
            "model": "/path/to/cryolo/gmodel_phosnet_202005_nn_N63_c17.h5",
            "janni_model": "/path/to/cryolo/gmodel_janni_20190703.h5"
        },
        "DENOISET": {"launcher": "${SITE_SCRIPTS}/denoiset.sh"},
        "MISSALIGNMENT": {"launcher": "${SITE_SCRIPTS}/missalignment.sh"},
        "MASKSEG": {"launcher": "${SITE_SCRIPTS}/maskseg.sh"},
        "RELION_WARP_CONVERT": {"launcher": "${SITE_SCRIPTS}/relion_warp_convert.sh"}
    }

``${CONFIG_DIR}`` is the folder of the site configuration file (the installation folder) and ``${SITE_SCRIPTS}`` is its
``scripts`` folder. Environment variables can be used as well. Only the programs needed by the jobs you run have to work:
``./emh --config check`` reports the launchers that are missing.

After the installation, there is a *scripts* folder with a launcher script for each of these programs, but YOU MIGHT NEED TO MODIFY them to work in your environment. ``./emh --update`` adds the launchers of new programs, both the script and its *programs* entry, without changing the existing ones. In the following sections, there are some examples of launchers.

Warp Launcher
~~~~~~~~~~~~~

A launcher receives the command to run (the program and its arguments), sets up the environment and runs it. The
launcher shipped with **emwrap** loads Warp from an SBGrid installation, pinning its version:

.. code-block:: bash

   #!/bin/bash

   . /programs/sbgrid.shrc
   export WARP_X=2.0.0dev36

   "$@"

Or, if Warp is available through environment modules:

.. code-block:: bash

   #!/bin/bash

   module load -s warp/2.0.0dev36

   "$@"

Or from a conda environment:

.. code-block:: bash

   #!/bin/bash

   source /path/to/miniforge3/etc/profile.d/conda.sh
   conda activate warp

   "$@"

Relion Launcher
~~~~~~~~~~~~~~~

The Relion launcher only needs to set up the Relion environment and run the command it receives. Native Relion jobs
(``relion.*``) are executed through ``relion_pipeliner``, which builds the ``mpirun`` command and selects the ``_mpi``
programs itself, so the launcher does not handle MPI. For example, loading Relion from SBGrid:

.. code-block:: bash

    #!/bin/bash

    . /programs/sbgrid.shrc

    export RELION_X=5.1.0-beta_cu13.0

    "$@"

All Relion jobs also have a *RELION* parameter (``launcher_relion``) in the *Launchers* group of their form, which overrides the
``RELION`` launcher of the site configuration for that job only, e.g. to try a different Relion version.

Other Launchers
~~~~~~~~~~~~~~~

The other launchers follow the same pattern: set up the environment of the program, then run the command they receive.
A few of them call a fixed program and only receive its arguments (``aretomo2.sh``, ``aretomo3.sh``, ``motioncor3.sh``
and ``ctffind5.sh``). For example, the AreTomo3 launcher:

.. code-block:: bash

   #!/bin/bash

   . /programs/sbgrid.shrc

   AreTomo3 "$@"

Programs installed in their own conda environment (DenoisET, MissAlignment, MaskSeg, relion-warp-convert) use a launcher
that activates it, as in the conda example above. See the :ref:`supported-programs` table below for the launcher of
each program, and the *scripts* folder of your installation for all of them.

.. _supported-programs:

Supported Programs
------------------

The table below lists the external programs that **EMhub-Tomo** runs under the hood, the launcher
template shipped with **emwrap** (``emwrap/config/scripts``), the version used for development and
testing, and where to find installation instructions. Other versions may work, but they have not
been tested. Most programs are also available through
`SBGrid <https://sbgrid.org/>`_, which is how several of the example launchers load them.

.. list-table::
   :header-rows: 1
   :widths: 16 16 22 20 26

   * - Program
     - Config key
     - Launcher template
     - Tested version
     - Installation
   * - Warp / WarpTools / M
     - ``WARP``
     - ``warp_launcher.sh``
     - 2.0.0dev36
     - `Warp installation <https://warpem.github.io/warp/user_guide/warptools/installation/>`_
   * - RELION
     - ``RELION``
     - ``relion_launcher.sh``
     - 5.1.0-beta (CUDA 13.0)
     - `RELION installation <https://relion.readthedocs.io/en/release-5.0/Installation.html>`_
   * - pytom-match-pick
     - ``PYTOM``
     - ``pytom_launcher.sh``
     - 0.13.2
     - `pytom-match-pick docs <https://sbc-utrecht.github.io/pytom-match-pick/>`_
   * - pyTME
     - ``PYTME``
     - ``pytme_launcher.sh``
     - 0.3.6 (0.3.3 in SBGrid)
     - `pyTME docs <https://kosinskilab.github.io/pytme/>`_
   * - AreTomo2
     - ``ARETOMO2``
     - ``aretomo2.sh``
     - 1.0.0
     - `AreTomo2 on GitHub <https://github.com/czimaginginstitute/AreTomo2>`_
   * - AreTomo3
     - ``ARETOMO3``
     - ``aretomo3.sh``
     - 2.2.8
     - `AreTomo3 on GitHub <https://github.com/czimaginginstitute/AreTomo3>`_
   * - IMOD
     - ``IMOD``
     - ``imod_launcher.sh``
     - 5.1.9
     - `IMOD download <https://bio3d.colorado.edu/imod/download.html>`_
   * - DenoisET
     - ``DENOISET``
     - ``denoiset.sh``
     - conda env ``denoiset``
     - `DenoisET on GitHub <https://github.com/apeck12/denoiset>`_
   * - MissAlignment
     - ``MISSALIGNMENT``
     - ``missalignment.sh``
     - conda env ``miss-alignment``
     - `MissAlignment on GitHub <https://github.com/warpem/miss-alignment>`_
   * - relion-warp-convert
     - ``RELION_WARP_CONVERT``
     - ``relion_warp_convert.sh``
     - conda env with ``warpylib`` (e.g. ``miss-alignment``)
     - `relion-warp-convert on GitHub <https://github.com/3dem/relion-warp-convert>`_
   * - MaskSeg (nnU-Net v2)
     - ``MASKSEG``
     - ``maskseg.sh``
     - conda env ``maskseg``
     - ``emwrap/maskseg/README.md``
   * - MotionCor3 (SPA)
     - ``MOTIONCOR3``
     - ``motioncor3.sh``
     - 1.0.1
     - `MotionCor3 on GitHub <https://github.com/czimaginginstitute/MotionCor3>`_
   * - CTFFIND (SPA)
     - ``CTFFIND``
     - ``ctffind5.sh``
     - 5 (SBGrid)
     - `CTFFIND5 <https://grigoriefflab.umassmed.edu/ctffind5>`_
   * - crYOLO (SPA)
     - ``CRYOLO``
     - ``cryolo_launcher.sh``
     - SBGrid
     - `crYOLO docs <https://cryolo.readthedocs.io/>`_

.. note::

   The Warp tilt-series alignment job (``emw-warp-tsalign``) also calls AreTomo2/AreTomo3 or IMOD,
   depending on the alignment method selected, so those launchers must work for the Warp pipeline too.
   ``RELION_WARP_CONVERT`` is used after MissAlignment and M refinements, to write the refined Warp
   alignments back as RELION tilt series (when it is not defined, the ``MISSALIGNMENT`` launcher is
   used instead). ``MASKSEG`` is only needed by the mask segmentation job (``emw-maskseg``).

.. _supported-jobs:

Supported Jobs
--------------

The job types currently implemented in **emwrap** for CryoET processing (plus the SPA jobs used for on-the-fly preprocessing), grouped by the external package they wrap. This list follows the built-in configuration, ``emwrap/config/emwrap_config.json`` (``ProcessingConfig.get_jobs()`` and ``ProcessingConfig.get_packages()``); every job listed here ships with a matching form under ``emwrap/config/forms`` -- see :doc:`job_forms` for how those forms are structured.

.. _Warp: https://warpem.github.io/warp/
.. _Relion: https://relion.readthedocs.io/en/latest/STA_tutorial/Introduction.html
.. _PyTOM: https://github.com/SBC-Utrecht/pytom-match-pick
.. _pyTME: https://github.com/KosinskiLab/pyTME
.. _AreTomo: https://github.com/czimaginginstitute/AreTomo3

emwrap
~~~~~~

General-purpose jobs that are not specific to any external package.

.. list-table::
   :header-rows: 1
   :widths: 30 40 20
   :width: 100%

   * - Job
     - Label
     - Output
   * - ``emw-import-ts``
     - EMwrap Import TS
     - EMwrap
   * - ``emw-subset-ts``
     - EMwrap Subset TS
     - EMwrap
   * - ``emw-subset-particles``
     - EMwrap Subset Particles
     - EMwrap
   * - ``emw-tilt-analyze``
     - EMwrap Tilt Analyze
     - EMwrap
   * - ``emw-tilt-curation``
     - EMwrap Tilt Curation
     - EMwrap
   * - ``emw-subset-classes``
     - EMwrap Subset Classes
     - EMwrap
   * - ``emw-merge-sets``
     - EMwrap Merge Sets
     - EMwrap
   * - ``emw-coordinates-compare``
     - EMwrap Coordinates Compare
     - EMwrap
   * - ``emw-apply-mask``
     - EMwrap Apply Mask
     - EMwrap
   * - ``emw-maskseg``
     - EMwrap Mask Segmentation
     - EMwrap
   * - ``emw-mask-draw``
     - EMwrap Mask Draw
     - EMwrap
   * - ``emw-manual-pick``
     - EMwrap Manual Picking
     - ManualPick
   * - ``emw-geometry-mask``
     - EMwrap Geometry Mask
     - GeometryMask
   * - ``emw-align-volumes``
     - EMwrap Align Volumes
     - EMwrap
   * - ``emw-missalignment``
     - MissAlignment
     - MissAlignment

Warp
~~~~

Jobs wrapping `Warp`_.

.. list-table::
   :header-rows: 1
   :widths: 30 40 20
   :width: 100%

   * - Job
     - Label
     - Output
   * - ``emw-warp-mctf``
     - Warp Motion and CTF
     - WarpMctf
   * - ``emw-warp-tsalign``
     - Warp Tilt Series Alignment
     - WarpTsAlign
   * - ``emw-warp-reconstruct``
     - Warp Reconstruction
     - WarpReconstruct
   * - ``emw-warp-otf``
     - Warp OTF Preprocessing
     - WarpOtf
   * - ``emw-warp-export_particles``
     - Warp Export Particles
     - WarpExportParticles
   * - ``emw-warp-mtools_create``
     - Warp M Create Population
     - WarpMCreatePopulation
   * - ``emw-warp-mtools_add_species``
     - Warp M Add Species
     - WarpMAddSpecies
   * - ``emw-warp-mcore``
     - Warp MCore Refine
     - WarpMCore
   * - ``emw-warp-estimate_weights``
     - Warp Estimate Weights
     - WarpEstimateWeights
   * - ``emw-warp-mtools_resample``
     - Warp M Resample
     - WarpMResample
   * - ``emw-warp-mtools_subset``
     - Warp M Subset Species
     - WarpMSubset

.. note::

   ``emw-warp-reconstruct`` replaces the former ``emw-warp-ctfrec`` job. The old name is kept as an
   alias, so existing projects and workflows that use it still work.

Relion
~~~~~~

Jobs wrapping native `Relion`_ programs, plus a couple of thin Relion-adjacent utilities.

.. list-table::
   :header-rows: 1
   :widths: 30 40 20
   :width: 100%

   * - Job
     - Label
     - Output
   * - ``relion.motioncorr.tomo``
     - Relion Motion Correction
     - TiltSeries
   * - ``relion.ctffind.tomo``
     - Relion CTF Estimation
     - TiltSeries
   * - ``relion.reconstructtomograms``
     - Relion Reconstruct Tomograms
     - Tomograms
   * - ``relion.pseudosubtomo``
     - Relion Extract Subtomograms
     - Extract
   * - ``relion.reconstructparticletomo``
     - Relion Tomo Reconstruct Particles
     - Reconstruct
   * - ``relion.initialmodel.tomo``
     - Relion Tomo Initial Volume
     - InitialModel
   * - ``relion.class3d.tomo``
     - Relion Tomo 3D Classification
     - Class3D
   * - ``relion.refine3d.tomo``
     - Relion Tomo Refine
     - Refine3D
   * - ``emw-relion-symmetrize_volume``
     - *(none -- falls back to the job id)*
     - --
   * - ``emw-relion-mask_create``
     - *(none -- falls back to the job id)*
     - --
   * - ``emw-relion-transform_volume``
     - Relion Transform Volume
     - TransformVolume

PyTOM
~~~~~

Jobs wrapping `PyTOM`_ for 3D template matching.

.. list-table::
   :header-rows: 1
   :widths: 30 40 20
   :width: 100%

   * - Job
     - Label
     - Output
   * - ``emw-pytom-create_template``
     - PyTom Create Template
     - PyTom
   * - ``emw-pytom``
     - PyTom Template Matching
     - PyTom

pyTME
~~~~~

Jobs wrapping `pyTME`_ for 3D template matching.

.. list-table::
   :header-rows: 1
   :widths: 30 40 20
   :width: 100%

   * - Job
     - Label
     - Output
   * - ``emw-pytme``
     - pyTME Template Matching
     - PyTME

AreTomo
~~~~~~~

Jobs wrapping `AreTomo`_.

.. list-table::
   :header-rows: 1
   :widths: 30 40 20
   :width: 100%

   * - Job
     - Label
     - Output
   * - ``emw-aretomo3``
     - Aretomo3
     - Aretomo3
   * - ``emw-aretomo3-align``
     - Aretomo3 Align
     - Aretomo3Align
   * - ``emw-aretomo3-reconstruct``
     - Aretomo3 Reconstruct
     - Aretomo3Reconstruct
   * - ``emw-denoiset``
     - DenoisET
     - DenoisET

SPA
~~~

Single-particle (SPA) jobs, used by the SPA on-the-fly workflow (``config/workflows/internal/spa-otf.json``) and the
``spa_betagal`` test (see :doc:`running_tests`). They need the ``MOTIONCOR3``, ``CTFFIND``, ``CRYOLO`` and
``RELION`` launchers.

.. list-table::
   :header-rows: 1
   :widths: 30 40 20
   :width: 100%

   * - Job
     - Label
     - Output
   * - ``emw-import-movies``
     - Import Movies
     - Import
   * - ``emw-preprocessing``
     - SPA Preprocessing
     - Preprocess
   * - ``emw-rln2d``
     - Relion 2D Classification (batches)
     - Class2D
