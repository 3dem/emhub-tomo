Cluster Queues
===============

Cluster queues are defined in the *queues* section of the site configuration file (``emwrap_config.json`` in the
installation folder, see :ref:`the configuration overview <site-configuration>`). You can define as many queues as you need, and each queue can have a
different job script template, submit command, and parameters.
The following example (the one shipped as a starting point) defines three queues: ``None`` runs the jobs directly
on the machine of the project, ``lsf`` submits them to an LSF cluster and ``slurm`` to a SLURM one. Both cluster queues
let the user choose the scheduler queue (or partition), the memory per CPU and the run time limit in the job form.

.. code-block:: json

    "queues": [
        {
            "name": "None"
        },
        {
            "name": "lsf",
            "label": "LSF cluster",
            "template": "${SCRIPTS}/lsf_template.txt",
            "submit": "${SCRIPTS}/lsf_submit.sh {job_script}",
            "cancel": "bkill {job_id}",
            "inspect": "bjobs -l {job_id}",
            "gpu_line": "#BSUB -gpu \"num={gpus}:mode=shared\"",
            "cores_per_gpu": 8,
            "params": [
                {
                    "name": "lsf_queue",
                    "label": "Queue",
                    "help": "LSF queue the job is submitted to (bsub -q).",
                    "default": "normal",
                    "paramClass": "StringParam"
                },
                {
                    "name": "mem_per_cpu",
                    "label": "Memory per CPU (MB)",
                    "help": "Memory reserved for each CPU (rusage[mem]), in the units of LSF_UNIT_FOR_LIMITS (usually MB).",
                    "default": 4000,
                    "paramClass": "IntParam"
                },
                {
                    "name": "walltime",
                    "label": "Run time limit",
                    "help": "Maximum run time as hours:minutes (bsub -W).",
                    "default": "24:00",
                    "paramClass": "StringParam"
                }
            ]
        },
        {
            "name": "slurm",
            "label": "SLURM cluster",
            "template": "${SCRIPTS}/slurm_template.txt",
            "submit": "${SCRIPTS}/slurm_submit.sh {job_script}",
            "cancel": "scancel {job_id}",
            "inspect": "scontrol show job {job_id}",
            "gpu_line": "#SBATCH --gres=gpu:{gpus}",
            "cores_per_gpu": 8,
            "params": [
                {
                    "name": "partition",
                    "label": "Partition",
                    "help": "SLURM partition the job is submitted to (sbatch --partition).",
                    "default": "gpu",
                    "paramClass": "StringParam"
                },
                {
                    "name": "mem_per_cpu",
                    "label": "Memory per CPU (MB)",
                    "help": "Memory reserved for each CPU (sbatch --mem-per-cpu), in MB.",
                    "default": 4000,
                    "paramClass": "IntParam"
                },
                {
                    "name": "walltime",
                    "label": "Run time limit",
                    "help": "Maximum run time as days-hours:minutes:seconds or hours:minutes:seconds (sbatch --time).",
                    "default": "1-00:00:00",
                    "paramClass": "StringParam"
                }
            ]
        }
    ]

``${SCRIPTS}`` is the ``scripts`` folder next to the site configuration file. After changing the queues, validate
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
     - Name of the queue (required), the one users pick in the job form. It is also the value of ``{queue_name}`` in
       the job script template: a template can use it as the queue or partition of the scheduler, or (as the shipped
       examples do) take that from a param. The special name ``None`` runs the jobs on the machine of the project,
       without a scheduler, and takes no other setting.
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
job-specific options for that particular queue. In the example above, the ``lsf`` and ``slurm`` queues define the
scheduler queue (``lsf_queue``) or partition (``partition``), the memory per CPU (``mem_per_cpu``) and the run time
limit (``walltime``). Each param is defined as in the job forms, with its own ``paramClass`` (``EnumParam``,
``StringParam``, ``IntParam``, ``BooleanParam``, etc. -- see :doc:`job_forms` for the full list of supported types).
An ``EnumParam`` with ``choices`` shows a list, e.g. the partitions users can choose.

The value of every param is available in the job script template under its name, e.g. ``{mem_per_cpu}``:

.. code-block:: json

    {
        "name": "mem_per_cpu",
        "label": "Memory per CPU (MB)",
        "help": "Memory reserved for each CPU, in MB.",
        "default": 4000,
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

The shipped SLURM template (``scripts/slurm_template.txt``):

.. code-block:: bash

    #!/bin/bash
    #SBATCH --partition={partition}
    #SBATCH --nodes=1
    #SBATCH --ntasks=1
    #SBATCH --cpus-per-task={cpus}
    #SBATCH --mem-per-cpu={mem_per_cpu}M
    #SBATCH --time={walltime}
    {gpu_line}
    #SBATCH --output={job_out}
    #SBATCH --error={job_err}

    cd {working_dir}

    echo "Running on $(hostname -f), SLURM job $SLURM_JOB_ID"

    {command}

And the shipped LSF template (``scripts/lsf_template.txt``):

.. code-block:: bash

    #!/bin/bash
    #BSUB -q {lsf_queue}
    #BSUB -n {cpus}
    #BSUB -R "span[hosts=1] rusage[mem={mem_per_cpu}]"
    #BSUB -W {walltime}
    {gpu_line}
    #BSUB -o {job_out}
    #BSUB -e {job_err}

    cd {working_dir}

    echo "Running on $(hostname -f), LSF job $LSB_JOBID"

    {command}

Test a queue without submitting anything with ``./emh --config test-queue:NAME`` (or ``test-queue:NAME:GPUS``), or
with *Dry run* in the queue form of *Configuration > EMwrap* in **EMhub**: it renders the job script and the submit
command of a test job and checks the script with ``bash -n``.

Requesting GPUs
~~~~~~~~~~~~~~~~~

``{gpu_line}`` is empty for jobs that do not request GPUs, so the same template serves CPU-only and GPU jobs. For jobs
with GPUs, it is the ``gpu_line`` setting of the queue, a format string that can use ``{gpus}``, ``{gpu_type}`` and
``{mig}``. The shipped examples use:

.. code-block:: json

    "gpu_line": "#SBATCH --gres=gpu:{gpus}"
    "gpu_line": "#BSUB -gpu \"num={gpus}:mode=shared\""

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
