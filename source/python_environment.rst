Python Environment
====================

EMhub-Tomo needs Python 3.10 or newer (tested with 3.10 - 3.15, 3.14 is the recommended default), made available through either a conda environment or a plain Python venv. The install script auto-detects whichever one is active when you run it and generates a `bashrc` file that (re)activates the same environment on every later run -- see `Re-activating the Environment`_ below.

Installing Conda
------------------

If you do not already have conda available, you can install Miniconda with:

.. code-block:: bash

   mkdir miniconda3 && wget https://repo.anaconda.com/miniconda/Miniconda3-latest-Linux-x86_64.sh -O miniconda.sh && bash ./miniconda.sh -b -u -p ./miniconda3

   # Or on macOS (Apple Silicon), with curl and the macOS installer
   mkdir miniconda3 && curl -fsSL https://repo.anaconda.com/miniconda/Miniconda3-latest-MacOSX-arm64.sh -o miniconda.sh && bash ./miniconda.sh -b -u -p ./miniconda3

   # Make conda available in your current shell (only needed once per shell,
   # or add this line to your shell's startup file, e.g. ~/.bashrc)
   source miniconda3/etc/profile.d/conda.sh

Once conda is available, create and activate the environment used for the installation:

.. code-block:: bash

   conda create -y --name=emhub python=3.14 && conda activate emhub

Using Python 3.14 + venv Instead
---------------------------------

If you would rather not use conda, EMhub-Tomo also works with a plain Python venv:

.. code-block:: bash

   python3.14 -m venv venv && source venv/bin/activate

A few caveats with this path:

* Unlike conda, `venv` does not install a Python interpreter for you -- the exact `python3.14` (or whichever Python >= 3.10 you point it at) must already be installed on the system beforehand.
* You are responsible for installing that Python version yourself first (through your OS package manager, `pyenv`, building from source, etc.); `python3.14 -m venv ...` will fail if it is not already present.
* Make sure the venv is activated before running the installer, and remember it needs to be (re)activated the same way in any new shell where you run `emh` directly instead of through the generated `bashrc`.

.. _older-platforms:

Older Platforms (e.g. RHEL8)
-----------------------------

The install script only uses pre-built wheels, and by default it picks the newest wheels that run on the machine where it is executed.
If that environment is later used from older machines -- typically a shared installation on a cluster that mixes RHEL8 (glibc 2.28)
and RHEL9 (glibc 2.34) nodes, or a server newer than the compute nodes -- some compiled libraries may fail to load there with errors
like ``version `GLIBC_2.34' not found``. To avoid it, target the **oldest** glibc that must run the environment in both steps:

#. Create the conda environment telling conda to only use packages compatible with that glibc, so Python itself and conda's own
   libraries (openssl, libffi...) also run on the older nodes. ``CONDA_OVERRIDE_GLIBC`` makes conda solve the environment as if the
   machine had that glibc version:

   .. code-block:: bash

      CONDA_OVERRIDE_GLIBC=2.28 conda create -n emhub -c conda-forge python=3.14
      conda activate emhub

#. Run the installer with the matching pip platform tag, so pip only downloads wheels built for that glibc (``manylinux_2_28``) or older:

   .. code-block:: bash

      wget https://3dem.github.io/emhub-tomo/install.sh && chmod +x install.sh
      TARGET_PLATFORM=manylinux_2_28_x86_64 ./install.sh

      # Or, without saving the script first
      wget -qO- https://3dem.github.io/emhub-tomo/install.sh | TARGET_PLATFORM=manylinux_2_28_x86_64 bash

A few notes:

* ``TARGET_PLATFORM`` can not be newer than the glibc of the machine running the installer, because the downloaded wheels are also
  installed there. Run the installer on the newest of your machines, or on one with the target glibc.
* At the end, the installer scans every compiled library in the environment and fails if any of them requires a newer glibc than the
  target (this check needs ``objdump``, from the ``binutils`` package; it is skipped if ``objdump`` is not available).
* If a dependency has no wheel for the older platform in its latest release, an older release is installed instead. The versions
  that were actually used are listed in ``source/requirements-lock.txt``.
* With a venv, the Python interpreter comes from the system, so it must already run on the older machines (the RHEL8 system Python is
  3.6, too old for EMhub-Tomo). Conda with ``CONDA_OVERRIDE_GLIBC`` is the simpler option in this case.

.. _installer-options:

Installer Options
------------------

The behavior of the install script can be adjusted with the following environment variables:

.. list-table::
   :header-rows: 1
   :widths: 20 80
   :width: 100%

   * - Variable
     - Description
   * - ``TARGET_PLATFORM``
     - pip platform tag the environment must run on (default: the current machine), e.g. ``manylinux_2_28_x86_64``. See `Older Platforms (e.g. RHEL8)`_.
   * - ``PIN_MODE``
     - How the ``==`` pins in the repositories' ``requirements.txt`` files are used: ``latest`` ignores them and uses the newest compatible wheel (default), ``cap`` never goes newer than the pin (older if needed), and ``exact`` uses them as they are and fails if there is no compatible wheel.
   * - ``LOCK_FILE``
     - Requirements file with exact versions, e.g. the ``requirements-lock.txt`` written by a previous installation, to reproduce it. Overrides ``PIN_MODE``.
   * - ``BRANCH``
     - Git branch cloned for the three repositories (default: ``devel``). The repositories without that branch use ``devel``.
   * - ``EMTOOLS_BRANCH``, ``EMHUB_BRANCH``, ``EMWRAP_BRANCH``
     - Git branch for a single repository, overriding ``BRANCH``. The branch must exist, otherwise the installer stops before installing anything.
   * - ``REDIS_SERVER``
     - Install the Redis server (``redis-server`` from conda-forge) in the conda environment: ``1`` (default) or ``0`` to skip it. See `Redis`_.

For example, to reproduce an existing installation in a new folder (the installer refuses to run if a ``source`` folder already exists,
so copy the lock file out of the old one first):

.. code-block:: bash

   mkdir emhub-new && cd emhub-new
   cp ../emhub/source/requirements-lock.txt .
   wget https://3dem.github.io/emhub-tomo/install.sh && chmod +x install.sh
   # or, on macOS: curl -fsSLO https://3dem.github.io/emhub-tomo/install.sh && chmod +x install.sh
   LOCK_FILE=requirements-lock.txt ./install.sh

Redis
------

The installer always installs the Redis Python client (``redis`` from PyPI), used by the EMhub workers and by the Redis project lock
of emwrap (``EMWRAP_PROJECT_LOCK=redis``). In a conda environment it also installs the Redis server (``redis-server`` from
conda-forge), unless ``REDIS_SERVER=0`` is set. There are no usable pip packages of the server, so with a venv install it with your
system package manager instead (e.g. ``dnf install redis``, ``apt install redis-server`` or ``brew install redis``).

To add both to an existing installation, from its activated environment (``source bashrc``). The client is pure Python, so it
runs on any platform; for the server, set ``CONDA_OVERRIDE_GLIBC`` to the oldest glibc that must run the environment (as in
`Older Platforms (e.g. RHEL8)`_), and check with ``--dry-run`` first which packages conda would change:

.. code-block:: bash

   pip install --only-binary=:all: redis
   CONDA_OVERRIDE_GLIBC=2.28 conda install --dry-run -c conda-forge redis-server
   CONDA_OVERRIDE_GLIBC=2.28 conda install -c conda-forge redis-server

The server only needs to run on the machine of the EMhub server; it is configured with the ``redis.conf`` file in the EMhub instance folder.

Re-activating the Environment
--------------------------------

While running the installation, the install script tries to determine the conda path and the currently activated environment (conda or venv). Based on that, it creates a `bashrc` file in the installation folder that reactivates the same environment and exports `EMSTACK_HOME`; this file is what gets sourced from `emwrap.bashrc` every time `emh` runs.

If you are not using conda, or the generated `bashrc` file is not correct for your setup, edit it directly so that it properly loads the Python environment for launching **emhub/emwrap**:

.. code-block:: bash

   # Edit the bashrc file
   vim bashrc
