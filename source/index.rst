.. EMhub-Tomo documentation master file, created by
   sphinx-quickstart on Fri Aug 28 14:47:01 2026.
   You can adapt this file completely to your liking, but it should at least
   contain the root `toctree` directive.

Welcome to EMhub-Tomo!
======================

**EMhub-Tomo** is a platform for CryoET data processing that facilitates the execution of heterogeneous pipelines in a flexible and structured way.
It is based on the **emwrap** library, which provides Python wrappers for executing external programs in a consistent way. 
Processing jobs and projects are compatible with the Relion data model, but extended with a form definition for the job parameters and 
GUI layout. **EMhub-Tomo** provides a web interface based on **emhub** and **ScipionWeb** components for displaying the processing pipeline 
and visualizing the results. Defined jobs can also be executed from Relion's GUI (*work in progress*).

.. image:: images/emhub-tomo-overview.png
   :width: 100%
   :alt: EMhub-tomo architecture overview

Installation in 3 easy steps
-----------------------------

#. Create the Python environment and install the sources.
#. Configure program launchers and cluster queues for your site.
#. Run automated tests to ensure the installation is working correctly.


.. _python-environment:

1. Python environment
.....................

**EMhub-Tomo** needs Python 3.10 or newer (3.14 recommended), available through either an active conda environment or a plain Python venv -- the install script auto-detects 
whichever one is active. See :doc:`python_environment` for how to install conda, or use a venv instead.

.. code-block:: bash

   # Create a folder for the installation
   mkdir emhub && cd emhub

   # Create a conda environment and activate it
   conda create -y --name=emhub python=3.14 && conda activate emhub

   # Download and run the install script
   wget -qO- https://3dem.github.io/emhub-tomo/install.sh | bash

   # Or with curl (e.g. on macOS, where wget is not installed by default)
   curl -fsSL https://3dem.github.io/emhub-tomo/install.sh | bash

The install script clones the `emtools`, `emhub`, and `emwrap` repositories (``devel`` branch) into a `source` folder and installs them
in editable mode. All their dependencies are installed **only from pre-built wheels**: pip never compiles a package from source, and if
the newest release of a dependency has no wheel for your platform, the newest older release that has one is used instead. The installer
then generates a `bashrc` file to (re)activate the detected conda/venv environment, an executable `emh` script in the installation
folder (the entry point for everything else: configuration, tests, and running the server), and a `source/requirements-lock.txt` file
with the exact versions that were installed. As its last step, the installer also runs `./emh --update` to set up the configuration
files -- see `2. Configuration`_ below to adapt the program launchers and cluster queues to your site.

If the environment will be used on machines older than the one where you install it (e.g. a cluster with RHEL8 and RHEL9 nodes),
see :ref:`older-platforms` before creating the environment. The other installer options (``PIN_MODE``, ``LOCK_FILE``, ``BRANCH``, ``EMHUB_BRANCH``...) are
described in :ref:`installer-options`.

Once configured, run the server with:

.. code-block:: bash

   ./emh --run

`./emh --run` starts the emhub instance stored at `~/.emhub/instances/tomo` (creating it the first time from a minimal instance, together 
with the processing "extra" files shipped with emhub). The server is started on a free port chosen automatically (or on a given one,
with `./emh --run PORT`) and printed in green, together 
with a ready-to-use `ssh -L` tunnel command for connecting from a client machine when **EMhub-Tomo** runs on a remote or HPC host. The admin 
user is logged in automatically, so no login step is required for this use case.


.. _site-configuration:

2. Configuration
................

`./emh --update` sets up the configuration in the installation folder (this happens automatically once at the end of the
installation). Files that already exist are never overwritten:

.. list-table::
   :header-rows: 1
   :widths: 25 75
   :width: 100%

   * - File / folder
     - Description
   * - ``emwrap.bashrc``
     - Sourced every time ``emh`` runs. It sources the `bashrc` file to load the Python/Conda environment and
       exports ``EMWRAP_CONFIG`` with the path of the site configuration file.
   * - ``emwrap_config.json``
     - The **site configuration**: program launchers, cluster queues and other settings. This is the file to
       adapt to your computing environment.
   * - ``scripts/``
     - Launcher scripts and queue templates used by the site configuration, copied from the templates shipped
       with **emwrap**.
   * - ``forms/``, ``workflows/``
     - Site forms and workflows: a file here adds a new one or overrides the built-in one with the same name.

The configuration has two layers. The **built-in** layer is shipped with the code (``emwrap/config``) and defines the job types,
their forms and the workflows. The **site** layer is your ``emwrap_config.json``, which defines the *programs* and *queues*
and can also add or override jobs. In the site file, ``${CONFIG_DIR}`` is the folder of the file itself and ``${SCRIPTS}``
its ``scripts`` folder. The site file is reloaded when it changes, so there is no need to restart the server.

.. code-block:: bash

   # Pull the latest changes for the emtools/emhub/emwrap source checkouts
   # and add any missing configuration file, script or program launcher
   ./emh --update

   # Print the current configuration (built-in + site), or only one layer
   ./emh --config list
   ./emh --config list:builtin
   ./emh --config list:site

   # Validate the current configuration (launchers, queues, forms)
   ./emh --config check

   # Print the form of a job type
   ./emh --config form:emw-import-ts

See :doc:`supported_programs` and :doc:`queues` for how to configure program launchers and cluster queues in detail.

.. note::

   In older installations, ``EMWRAP_CONFIG`` contains the whole configuration as a JSON literal inside ``emwrap.bashrc``
   and the entry script is called ``emh-tomo``. Both still work, but are deprecated: ``./emh-tomo --update`` adds an
   ``emh`` link, and ``./emh --config export:emwrap_config.json`` writes the JSON literal to a site file, to then set
   ``export EMWRAP_CONFIG=$ROOT/emwrap_config.json`` in ``emwrap.bashrc``.

2.1 Program Launchers
~~~~~~~~~~~~~~~~~~~~~

In **emwrap**, external programs can be defined by specifying "program launchers": bash scripts that wrap a program call and set up whatever environment it needs (loading cluster modules, sourcing other bash files, setting environment variables, etc.), so that **emwrap** itself does not need to know about local installation details.

Launchers are configured in the *programs* section of ``emwrap_config.json``, and after installation a *scripts* folder is created with example launcher scripts that you will likely need to adapt to your environment. Jobs implemented in **emwrap** use ``${CONFIG_DIR}/emh --launch`` as the ``EMWRAP`` launcher (no separate shell script).

See :doc:`supported_programs` for the *programs* configuration example and detailed launcher examples (Warp, Relion, and others).
The list of supported programs, the versions tested with **EMhub-Tomo**, and links to their installation
instructions are in the :ref:`supported-programs` table.


2.2 Cluster Queues
~~~~~~~~~~~~~~~~~~

The *queues* section of ``emwrap_config.json`` defines the cluster queues. You can define as many queues as you need, and each queue can have a different job script template, submit command, and parameters (for example, letting the user pick a GPU type).

See :doc:`queues` for the *queues* configuration example and details on writing job script templates (including SLURM and LSF examples).


3. Running Tests
................

Running automated tests is a good way to ensure that the installation is working correctly. 

You can use the same ``./emh`` entry point to discover and launch some tests. 

.. code-block:: bash

   # List the available tests
   ./emh --test list

   # Download the dataset used by the tests
   ./emh --test data --download WarpApofTutorial

   # Run the Warp test with 2 GPUs, keeping the results in the TestProject folder
   ./emh --test apof_warp -p TestProject -g 2 -w medium

   # Or run the AreTomo3 test with 1 GPU
   ./emh --test apof_aretomo3 -p TestProject_aretomo3 -g 1

The project folder is created by the test when it does not exist. See :doc:`running_tests` for all the tests and their options, and :doc:`test_data` for the datasets.


Other Features
--------------

Processing Jobs
...............

Processing jobs in **EMhub-Tomo** follow the same convention as Relion's `External job type`_: each job runs in its own 
job folder with an input arguments file and writes to an output folder, reporting success or failure the same way a 
native Relion job would -- so pipelines built from **EMhub-Tomo** jobs stay visible and reusable from within Relion itself.

.. _External job type: https://relion.readthedocs.io/en/release-5.0/Reference/Using-RELION.html#the-external-job-type

On top of that convention, each job type ships its own form, a JSON file (see ``emwrap/config/forms``) describing the 
parameters shown to the user and how they are organized in the Form UI. See :doc:`job_forms` for the full reference.

See :ref:`supported-jobs` for the job types currently implemented for CryoET processing, grouped by software package 
(Warp, Relion, PyTOM, pyTME, AreTomo, and emwrap's own jobs).


Workflows
.........

A workflow is a JSON file that defines a list of jobs, the parameters passed to each one, and the links between them.
Loading a workflow into a project creates all its jobs at once, ready to run. The idea is that processing pipelines built
in **EMhub-Tomo** can be exported as workflows and reused in other projects.

The workflows offered when loading one come from two places: the built-in ones shipped with **emwrap**
(``emwrap/config/workflows``, e.g. the ``apof-warp-tutorial-part1`` and ``apof-warp-tutorial-part2`` workflows of the
tutorial) and the site ones, the JSON files in the ``workflows`` folder of the installation. A site workflow with the
name of a built-in one overrides it. See :doc:`overall_design` for the format of a workflow.


Tutorials and Guides
--------------------

The :doc:`tutorials` page lists the tutorials, which walk through complete processing pipelines on test
datasets, and the :doc:`guides` page lists shorter guides focused on specific tasks.

Warp ApoF Tutorial
..................

The :doc:`warp_apof_tutorial` walks through a complete subtomogram averaging pipeline on the ``WarpApofTutorial``
test dataset (5 apoferritin tilt series from EMPIAR-10491), mixing **Warp**, **PyTOM**, and **Relion**. It covers
creating and opening a project, loading the two predefined workflows (``apof-warp-tutorial-part1`` for preprocessing,
particle picking and the first Relion refinement, and ``apof-warp-tutorial-part2`` for the M refinements), working
with the job forms, and inspecting the results: tomograms with the picked coordinates, the initial model, and the
final map with its FSC curves after the M refinements.

Guides
......

* :doc:`gui_overview` -- tour of the projects page, the project page, job forms and viewers.
* :doc:`dashboard_view` -- review tilt-series quality, exclude bad tilts and create a subset.
* :doc:`tomogram_viewer` -- slices, 3D planes, filters, ruler and coordinate display.
* :doc:`map_viewer` -- iso-surface and slices, threshold, masks and local resolution.
* :doc:`guide_3d_masks` -- view, check and create 3D masks (Relion and geometry wizards).
* :doc:`guide_tomogram_mask` -- draw masks on a few tomograms, train a model with them, and infer the masks of the rest.
* :doc:`guide_particles_comparison` -- remove duplicate coordinates/particles, compare and merge two sets, and
  remove the particles close to the edges of the tomograms.


.. toctree::
   :hidden:

   Overview <self>

.. toctree::
   :maxdepth: 2
   :caption: Installation
   :hidden:

   python_environment
   supported_programs
   queues   
   running_tests

.. toctree::
   :maxdepth: 2
   :caption: Reference
   :hidden:

   overall_design
   job_forms
   test_data

.. toctree::
   :maxdepth: 2
   :caption: Extra
   :hidden:

   tutorials
   guides


