Cluster Queues
===============

Cluster queues are defined in the *queues* section of the site configuration file (``emwrap_config.json`` in the
installation folder, see :ref:`the configuration overview <site-configuration>`). You can define as many queues as you need, and each queue can have a
different job script template, submit command, and parameters.
The following example (the one shipped as a starting point) defines four queues: ``None`` runs the jobs directly on the
machine of the project, two queues use LSF and the last one uses SLURM. In the ``cryo`` queue it is possible to select
the GPU type for the job.

.. code-block:: json

    "queues": [
        {
            "name": "None"
        },
        {
            "name": "cryo",
            "template": "${SITE_SCRIPTS}/lsf_template.txt",
            "submit": "${SITE_SCRIPTS}/lsf_submit.sh {job_script}",
            "cancel": "bkill {job_id}",
            "params": [
                {
                    "name": "gpu_type",
                    "label": "GPU type",
                    "help": "Select the GPU type if you need a specific one for this job.",
                    "default": "any",
                    "paramClass": "EnumParam",
                    "choices": ["any", "V100", "A100"]
                }
            ]
        },
        {
            "name": "cryo_core",
            "template": "${SITE_SCRIPTS}/lsf_template.txt",
            "submit": "${SITE_SCRIPTS}/lsf_submit.sh {job_script}",
            "cancel": "bkill {job_id}"
        },
        {
            "name": "rtx5000",
            "template": "${SITE_SCRIPTS}/slurm_rtx5000_template.txt",
            "submit": "${SITE_SCRIPTS}/slurm_submit.sh {job_script}",
            "cancel": "scancel {job_id}",
            "gpu_line": "#SBATCH --gres=gpu:{gpus}"
        }
    ]

``${SITE_SCRIPTS}`` is the ``scripts`` folder next to the site configuration file. After changing the queues, validate
them with ``./emh --config check``: it reports missing scripts, required settings, and template placeholders that no
parameter provides.

Queue Settings
----------------

.. list-table::
   :header-rows: 1
   :widths: 18 82
   :width: 100%

   * - Setting
     - Description
   * - ``name``
     - Name of the queue (required). It is also the value of ``{queue_name}`` in the job script template, so it should
       be the name of the queue or partition in the scheduler. The special name ``None`` runs the jobs on the machine
       of the project, without a scheduler, and takes no other setting.
   * - ``label``
     - Optional name to display instead of ``name``.
   * - ``template``
     - Job script template of the queue (required), see `Job Script Template`_.
   * - ``submit``
     - Command that submits the job script, given as ``{job_script}`` (required). It must print the scheduler job id,
       which is stored in the job folder. The ``lsf_submit.sh`` and ``slurm_submit.sh`` scripts shipped with
       **emwrap** run ``bsub`` / ``sbatch`` and print only that id.
   * - ``cancel``
     - Command that cancels a job, given its scheduler job id as ``{job_id}`` (required), e.g. ``bkill {job_id}`` or
       ``scancel {job_id}``. It is used when a job is stopped.
   * - ``inspect``
     - Optional command that reports the state of a job in the scheduler, given ``{job_id}`` (for example, why a
       pending job has not started yet).
   * - ``params``
     - Optional parameters shown to the user in the job form, see `Queue Parameters`_.
   * - ``gpu_line``
     - Line(s) requesting GPUs, the value of ``{gpu_line}`` in the template, see `Requesting GPUs`_.
   * - ``cores_per_gpu``
     - CPU cores requested for each GPU of a job (default: 10). A job gets at least this number of cores per GPU, or
       the number of CPUs it asks for when that is higher.
   * - ``cpu_only``
     - ``true`` for a queue without GPUs: jobs requesting GPUs are rejected with an explanatory error.
   * - ``mappings``
     - Optional dictionary of path prefixes to replace in the path of the job script given to ``submit``, for when
       the machine that submits the job sees the project under a different path.

Queue Parameters
------------------

A queue can define any number of params that are shown to the user in the job submission form, letting them pick
job-specific options for that particular queue. In the example above, the ``cryo`` queue adds a ``gpu_type`` param
(an ``EnumParam`` with choices ``any``, ``V100``, and ``A100``), so a user submitting to ``cryo`` can request a specific
GPU type. The other queues do not define any, so no extra options are shown for them. Each param is defined as in the
job forms, with its own ``paramClass`` (``EnumParam``, ``StringParam``, ``IntParam``, ``BooleanParam``, etc. -- see
:doc:`job_forms` for the full list of supported types).

The value of every param is available in the job script template under its name. For example, a queue with this param
can use ``{mem_per_core}`` in its template:

.. code-block:: json

    {
        "name": "mem_per_core",
        "label": "RAM per core (MB)",
        "help": "Requested RAM (in MB) per core.",
        "default": 7000,
        "paramClass": "IntParam"
    }

Always give params a ``default``: jobs created without the web form (workflows, tests, command line) use it.

Two param names have a meaning in the default GPU request for LSF (see `Requesting GPUs`_): ``gpu_type`` and ``mig``.

Job Script Template
--------------------

For each queue, a template is required to create the job script of each job. The template is the script that will be
executed by the cluster scheduler, with placeholders written as ``{name}`` (write ``{{`` and ``}}`` for literal braces).
Besides the params defined in the queue, these placeholders are available:

* **queue_name**: the ``name`` of the queue.
* **command**: the command to execute.
* **jobId**: the project job id (and folder), e.g. ``External/job004``, not the scheduler job id.
* **cpus**: number of CPUs requested by the job.
* **gpus**: number of GPUs requested by the job.
* **gpu_line**: the line(s) requesting the GPUs, empty for jobs without GPUs (see `Requesting GPUs`_).
* **working_dir**: the working directory for the job (the project folder).
* **job_out**: the path to the job output file (``run.out`` in the job folder).
* **job_err**: the path to the job error file (``run.err`` in the job folder).

The following is an example of a SLURM template:

.. code-block:: bash

    #!/bin/bash

    #SBATCH --partition={queue_name}
    #SBATCH --nodes=1
    #SBATCH --tasks=1
    #SBATCH --cpus-per-task={cpus}
    {gpu_line}
    #SBATCH --mem=200G
    #SBATCH --output={job_out}
    #SBATCH --error={job_err}

    cd {working_dir}
    hostname -f
    {command}

And the following is an example of a LSF template:

.. code-block:: bash

    #!/bin/bash

    #BSUB -P emwrap-tomo
    {gpu_line}
    #BSUB -R "rusage[mem=5000]"
    #BSUB -q {queue_name}
    #BSUB -n {cpus}
    #BSUB -R "span[ptile={cpus}]"
    #BSUB -e {working_dir}/{jobId}/run.err -o {working_dir}/{jobId}/run.out

    cd {working_dir}
    hostname -f
    {command}

Requesting GPUs
~~~~~~~~~~~~~~~~~

``{gpu_line}`` is empty for jobs that do not request GPUs, so the same template serves CPU-only and GPU jobs. For jobs
with GPUs, it is the ``gpu_line`` setting of the queue, a format string that can use ``{gpus}``, ``{gpu_type}`` and
``{mig}``. For SLURM, for example:

.. code-block:: json

    "gpu_line": "#SBATCH --gres=gpu:{gpus}"

A queue without a ``gpu_line`` setting gets the LSF default:

.. code-block:: bash

    #BSUB -gpu "num={gpus}/host:mode=shared"
    #BSUB -R <gpu_type>     # only when a 'gpu_type' param is defined and is not 'any'

When the queue defines a boolean ``mig`` param and the user enables it, ``:mig=2`` is added to the ``-gpu`` request.

Scratch and Paths on the Compute Nodes
----------------------------------------

Two top-level keys of the site configuration (next to ``programs`` and ``queues``) help when jobs run on compute nodes:

* ``scratch``: a local folder (e.g. a node's SSD) where jobs create their temporary files. A job's own ``scratch_dir``
  parameter, when set, takes precedence.
* ``validate_paths``: ``true`` by default. When a job is created, its parameters pointing to paths *outside* the project
  folder (models, scratch, launcher scripts...) are checked to exist on the machine creating the job, and a missing
  scratch folder makes the job fail. Set it to ``false`` when those paths are only visible from the compute nodes, not
  from the machine running **EMhub-Tomo**: then a job running where the scratch folder does not exist writes its
  temporary files in the job folder instead. Paths inside the project folder are always checked.

.. code-block:: json

   "scratch": "/scratch/local",
   "validate_paths": false,
