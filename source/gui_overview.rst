:orphan:

GUI Overview
============

This page gives a quick tour of the **EMhub-Tomo** web interface: the list of tomography
projects, the project page with its jobs, and the viewers used to inspect the results.
For a complete processing pipeline run through the GUI, see the :doc:`warp_apof_tutorial`.


Getting Around
--------------

The interface has a **light** and a **dark** theme, switched with the toggle in the top bar.
The choice is remembered by the browser and shared by all the tomography pages.

.. figure:: images/gui_overview/01_projects_list_light.jpg
   :width: 100%
   :alt: The tomography projects page in the light theme

   The tomography projects page in the light theme.

.. figure:: images/gui_overview/02_projects_list_dark.jpg
   :width: 100%
   :alt: The tomography projects page in the dark theme

   The same page in the dark theme.


Tomography Projects Page
------------------------

The *Tomography projects* page lists the projects you can access, grouped by their last
activity (this week, this month, older).

.. figure:: images/gui_overview/03_projects_cards.jpg
   :width: 100%
   :alt: The tomography projects page in the cards view

   The tomography projects page in the cards view.

Toolbar
.......

* **Cards** / **List** switches between a grid of project cards and a table with one row per
  project, which also shows the project paths.
* **All** / **Mine** / **Shared with me** shows all the projects, only your own, or only
  the ones other users have shared with you.
* **Tags** filters the projects by their tags (see `Tags`_).
* The **search** box filters the projects by title or path.
* **New project** opens the project form (see `The Project Form`_).

Project Cards
.............

Each card (or row, in the list view) shows the project title, the number of jobs in total and
per state (running, failed, saved), its tags and the date of the last activity. A share icon
marks the projects that are shared with other users. **Open** opens the project page and
**Dashboard** opens it directly in the `Dashboard view <Views_>`_. The ``⋮`` menu edits the
project settings, copies the project path or deletes the project.

.. figure:: images/gui_overview/05_project_card_menu.jpg
   :width: 100%
   :alt: The menu of a project card

   The menu of a project card.

Tags
....

Tags group the projects (by paper, sample, collaboration...). The ``+`` button of a card adds a
tag to the project. The **Tags** menu shows the number of projects with each tag and filters the
list: check one or more tags and choose whether a project must have **any** or **all** of them,
or check *Untagged* to find the projects without tags. **Manage tags** creates new tags, changes
their color and deletes them.

.. figure:: images/gui_overview/04_projects_tags.jpg
   :width: 100%
   :alt: Filtering the projects by tags

   Filtering the projects by tags.

The Project Form
................

The same form is used to create a project and to edit its settings. The ``?`` icons next to
the fields explain each of them.

* **Title** and an optional **Description**.
* **Processing folder**: the folder where the project files and the jobs are stored.
  For a new project, the folder must not exist yet, but its parent must exist and be writable.
  An existing Relion project folder (with a ``default_pipeline.star`` file) can also be given,
  to register it in EMhub as it is.
* **Raw data folder**: the folder with the frames, ``.mdoc`` files and gain reference. It is
  not changed, copied or moved: a ``data`` link to it is created in the project folder, so that
  the jobs use paths relative to the project (e.g. ``data/frames/*.eer``).
* **Acquisition**: pixel size, voltage, spherical aberration, amplitude contrast and dose per
  tilt, used as default values by the jobs of the project.
* **Share with**: the users that can see (*view-only*) or also change the project.

.. figure:: images/gui_overview/06_project_form.jpg
   :width: 100%
   :alt: The project form

   The project form (dark theme).


Project Page
------------

Opening a project shows its header, a toolbar and the jobs of the project.

.. figure:: images/gui_overview/07_project_tree.jpg
   :width: 100%
   :alt: A project in the Tree view

   A project in the Tree view.

Header
......

The header shows the project title, the number of jobs (total, finished, running, failed), the
date of the last activity and the project path, with a button to copy it. On the right are the
project tags, **Edit** (the project form) and a button to refresh the project. The ``<`` button
goes back to the projects page.

Toolbar
.......

* The **search** box finds jobs by job id, job type or label.
* **Tags** shows only the jobs with the selected tags.
* **Jobs** opens a panel with all the job types, grouped by software package, with a search
  box. Drag a job type to the project (or onto an existing job, to use its outputs as inputs)
  to add a new job.
* **Workflows** opens the list of workflows that can be loaded into the project (see below).
* **Tree** / **Table** / **Dashboard** switches between the views of the project
  (see `Views`_).

.. figure:: images/gui_overview/08_jobs_panel.jpg
   :width: 100%
   :alt: The Jobs panel

   The Jobs panel.

The **Workflows** panel lists the **Built-in** workflows shipped with **emwrap**, the **Site**
ones of the installation and the ones saved in the **Project**, with their description and
requirements. Double-click a workflow to add all its jobs to the project, already linked and
with their parameters filled in.

.. figure:: images/gui_overview/09_workflows_panel.jpg
   :width: 100%
   :alt: The Workflows panel

   The Workflows panel.

.. warning::

   Every time a workflow is loaded, a new copy of all its jobs is added to the project.

Views
.....

* **Tree**: the jobs as a graph, linked by their inputs and outputs. The buttons on the right
  zoom in and out, arrange the graph and show or hide the minimap (bottom left), which also
  helps to move around large projects.
* **Table**: one row per job, with its job type, state, tags, cluster job id, elapsed time and
  the jobs that use its outputs (*Dependent*).
* **Dashboard**: the quality of the tilt series of the project. *Session trends* plots metrics
  such as the accumulated motion, defocus, CTF fit resolution and alignment roughness per tilt
  series, and marks each one as *Good*, *Needs review* or *Poor*. The *Tilt series* table
  below lists them, with tools to adjust the **Thresholds**, **Propose exclusions** of bad
  tilts and **Create a subset** with the selected tilt series. See :doc:`dashboard_view`.

.. figure:: images/gui_overview/10_project_table.jpg
   :width: 100%
   :alt: A project in the Table view

   A project in the Table view.

.. figure:: images/gui_overview/11_project_dashboard.jpg
   :width: 100%
   :alt: A project in the Dashboard view

   A project in the Dashboard view.

Job Cards
.........

Each job box shows:

* The **job id** (the job folder, e.g. ``PyTom/job040``) and its **label**, an optional short
  annotation (here, the version of the program used).
* Its **tags** (here, the GPU type used).
* Its **outputs**, with a short summary (number of items, pixel size...). The eye icon opens
  an output in its viewer (see `Viewers`_).
* Its **state** (saved, running, finished, failed...), the **process or cluster job id** and
  the **elapsed time**.

.. figure:: images/gui_overview/12_job_card.png
   :width: 50%
   :alt: A job card with its outputs

   A job card with its outputs.

Job Menu
........

The ``...`` button of a job card opens the job menu. The options depend on the state of the
job:

* **Browse** shows the job folder, **Annotate** sets the job label and **Tags** adds or removes
  tags.
* **Duplicate** creates a copy of the job, with the same inputs and parameters.
* **Select from** / **Select to** select a range of jobs, to act on all of them at once.
* **Delete** removes the job.
* **Stop**, **Retry**, **Continue all**, **Restart all** and **Reset from** control the
  execution of the job and of the jobs that depend on it.
* The **Workflow** submenu has **Copy** / **Paste** (also between projects), **Export** (to a
  workflow file), **Computing Summary** (the computing resources used by the jobs) and
  **New Project from Selection**.

.. figure:: images/gui_overview/13_job_menu.jpg
   :width: 100%
   :alt: The job menu

   The job menu.

Job Form
........

Double-click a job card (or use the expand button of the card) to open its form. The header
shows the job id, job type and state, and the ``?`` button the help of the job. The form has
three tabs:

* **Parameters**: the inputs and parameters of the job, grouped into sub-tabs. Inputs come
  from the outputs of other jobs: the search icon selects one, the folder icon browses for a
  file. The **Compute** sub-tab selects the queue the job is submitted to (see :doc:`queues`).
* **Logs**: the output and error logs of the job.
* **Metadata**: the outputs of the job and other information stored in its folder.

**Save** keeps the changes and **Launch** runs the job. The arrow next to **Launch** offers
the other execution modes, for example to schedule the job to run after the jobs it depends
on. Missing or wrong parameters are listed before the job is launched.

.. figure:: images/gui_overview/14_job_form.jpg
   :width: 70%
   :alt: A job form

   The form of a RELION 3D refinement job.


Viewers
-------

The eye icon of a job output opens it in a viewer. Outputs with many items (tilt series,
tomograms, coordinates, particles...) open in the **table viewer**: one row per item, with a
search box and a button to **Create subset** with the selected rows. The action icons of each
row open other viewers on the right side, without leaving the table.

.. figure:: images/gui_overview/15_viewer_table.jpg
   :width: 60%
   :alt: The table viewer

   The tomograms of a particles set in the table viewer, with the tilt-series and tomogram
   buttons on each row.

The main viewers are:

* **Tilt-series viewer**: the tilt images of a tilt series, with plots of the dose, motion,
  defocus and alignment per tilt.
* **Dashboard**: the eye icon of a *TiltSeriesAnalysis* output switches the project to the
  `Dashboard view <Views_>`_ for that job, with the quality of each tilt series and its tilts
  (see :doc:`dashboard_view`).
* **Tomogram and coordinates viewer**: a tomogram as orthogonal slices or 3D planes, with its
  picked coordinates, filtering, measurement tools and display options. See :doc:`tomogram_viewer`.
* **3D map viewer**: maps such as references and reconstructions, as slices or as a 3D
  density with an adjustable threshold. See :doc:`map_viewer`.
* **Plot** and **PDF** viewers: plots of job results and PDF reports.

.. figure:: images/gui_overview/17_viewer_tiltseries.jpg
   :width: 100%
   :alt: A tilt series in the tilt-series viewer

   A tilt series in the tilt-series viewer.

.. figure:: images/gui_overview/16_viewer_tomogram.jpg
   :width: 100%
   :alt: A tomogram with its picked coordinates in the tomogram viewer

   A tomogram with its picked coordinates in the tomogram and coordinates viewer.

Some jobs also use interactive **wizards** built on these viewers: drawing or creating masks,
picking particles by hand, preparing a PyTOM template or exporting particles. The
:doc:`guides` show some of them in use.
