Supported Programs
==================

Program Launchers
-----------------

In **emwrap**, external programs can be defined by specifying "program launchers". The idea of the launcher is to create a bash script that wraps the program call and sets up the necessary environment. For example, the launcher can load cluster modules, source bash files, or set up environment variables. In that way, the code from **emwrap** just needs to call the launcher without taking care of local installation details.

Jobs implemented in **emwrap** itself are launched via ``emh-tomo --launch MODULE`` (configured as the default ``EMWRAP`` launcher in *EMWRAP_CONFIG*, typically ``$ROOT/emh-tomo --launch``). Submitting jobs from the Relion GUI uses the ``relion_dispatcher`` entry in *EMWRAP_CONFIG* (typically ``$ROOT/emh-tomo --submit``).

There is a section in the *EMWRAP_CONFIG* variable related to the launchers:

.. code-block:: json

   "programs": {
        "EMWRAP": {"launcher": "$ROOT/emh-tomo --launch"},
        "WARP": {"launcher": "$SCRIPTS/warp_launcher.sh"},
        "PYTOM": {"launcher": "$SCRIPTS/pytom_launcher.sh"},
        "RELION": {"launcher": "$SCRIPTS/relion_launcher.sh"},
        "MOTIONCOR2": {"launcher": "$SCRIPTS/motioncor2.sh"},
        "MOTIONCOR3": {"launcher": "$SCRIPTS/motioncor3.sh", "version": 3},
        "ARETOMO2": {"launcher": "$SCRIPTS/aretomo2.sh"},
        "ARETOMO3": {"launcher": "$SCRIPTS/aretomo3.sh"},
        "IMOD": {"launcher": "$SCRIPTS/imod_launcher.sh"},
        "CTFFIND": {"launcher": "$SCRIPTS/ctffind5.sh", "version": 5},
        "CRYOLO": {
            "launcher": "$SCRIPTS/cryolo_launcher.sh",
            "model": "/path/to/cryolo/gmodel_phosnet_202005_nn_N63_c17.h5",
            "janni_model": "/path/to/cryolo/gmodel_janni_20190703.h5"
        },
        "CRYOCARE": {"launcher": "$SCRIPTS/cryocare_launcher.sh"},
        "DENOISET": {"launcher": "$SCRIPTS/denoiset_launcher.sh"},
        "MISSALIGNMENT": {"launcher": "$SCRIPTS/missalignment.sh"}
    }

After the installation, there is a *scripts* folder that is created with some of the launcher scripts, but YOU MIGHT NEED TO MODIFY them to work in your environment. In the following sections, there are some examples of launchers.

Warp Launcher
~~~~~~~~~~~~~

In the following example, Warp is loaded from the available modules, together with Aretomo2, version 1.0.0.

.. code-block:: bash

   #!/bin/bash

   PROGRAM=$1
   shift

   export MODULES="warp/2.0dev33-latest aretomo2/1.0.0"
   echo Loading modules $MODULES
   module load -s $MODULES

   $PROGRAM $@

Or, if we are loading Warp from an SBGrid installation, the launcher could be something like:

.. code-block:: bash

   #!/bin/bash

   PROGRAM=$1
   shift

   export SBGRID=/programs/sbgrid.shrc
   source $SBGRID
   echo "Loading Warp from SBGrid file: ${SBGRID}."

   $PROGRAM $@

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
``RELION`` launcher from *EMWRAP_CONFIG* for that job only, e.g. to try a different Relion version.

Other Launchers
~~~~~~~~~~~~~~~

**emwrap** is still under development, and more tools will be integrated in the future. Right now, apart from Warp and Relion, it might be helpful to configure the following launchers:

* PyTOM launcher: for 3D template matching
* IMOD launcher: for etomo tilt-series alignment

.. _supported-programs:

Supported Programs
------------------

The table below lists the external programs that **EMhub-Tomo** runs under the hood, the version
set in the launcher templates shipped with **emwrap** (``emwrap/config/scripts``), and where to find
installation instructions. These are the versions used for development and testing. Other
versions may work, but they have not been tested. Most programs are also available through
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

.. _supported-jobs:

Supported Jobs
--------------

The job types currently implemented in **emwrap** for CryoET processing (plus the SPA jobs used for on-the-fly preprocessing), grouped by the external package they wrap. This list is generated from ``ProcessingConfig.get_jobs()`` and ``ProcessingConfig.get_packages()`` (in ``emwrap/base/config.py``); every job listed here ships with a matching form under ``emwrap/config/forms`` -- see :doc:`job_forms` for how those forms are structured.

.. _Warp: https://warpem.github.io/
.. _Relion: https://relion.readthedocs.io/en/latest/STA_tutorial/Introduction.html
.. _PyTOM: https://github.com/SBC-Utrecht/pytom-match-pick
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
   * - ``emw-warp-ctfrec``
     - Warp CTF and Reconstruction
     - WarpCtfRec
   * - ``emw-warp-otf``
     - Warp OTF Preprocessing
     - WarpOtf
   * - ``emw-warp-export_particles``
     - Warp Export Particles
     - WarpExportParticles
   * - ``emw-warp-mtools_create``
     - Warp M Create Population
     - WarpMCreatePopulation
   * - ``emw-warp-mcore``
     - Warp MCore Refine
     - WarpMCore
   * - ``emw-warp-estimate_weights``
     - Warp Estimate Weights
     - WarpEstimateWeights
   * - ``emw-warp-mtools_resample``
     - Warp M Resample
     - WarpMResample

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

Single-particle (SPA) jobs, used by the SPA on-the-fly workflow (``config/workflows/spa-otf.json``) and the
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
