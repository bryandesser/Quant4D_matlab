.. _launching:

Launching the application
=========================

Once `Quant4D` is installed (:ref:`installation`), start it from MATLAB.

Starting Quant4D
----------------

.. list-table::
   :header-rows: 1
   :widths: 38 62

   * - Command
     - What it does
   * - **Apps** tab > **Quant4D**
     - Starts the installed app (``Quant4D.mltbx``).
   * - ``Quant4D``
     - The same from the Command Window: the installed app, or the source code
       when its folder is on the MATLAB path.  The app is also put in the base
       workspace as ``app``, for working with its data from the Command Window.
   * - ``app = Quant4D;``
     - Starts it and keeps the handle, e.g. for ``app.open_session(path)``,
       ``app.capture_state()`` or a batch run with ``App=app``.
   * - ``Quant4D(true)``
     - Debug mode: the **Debug** menu (*Enable All UIs*, *Show All Variables*), and a
       timing line in the Command Window for each callback (its source, event and
       time).  Copy this output into a bug report.
   * - ``quant4d.batch(session, files, out)``
     - Batch mode: runs the analysis saved in a session file over many datasets,
       without dialogs (:ref:`batch`).
   * - ``matlab -batch "quant4d.batch(...)"``
     - The same from a terminal (Windows PowerShell, macOS or Linux shell),
       without the MATLAB desktop.
   * - ``help Quant4D``, ``help quant4d.batch``
     - The help text of the app and of the batch function (``doc`` for the
       Help browser).
   * - **Help > About Quant4D**
     - Shows the installed version ("development version" when run from the
       source).  ``matlab.addons.installedAddons`` lists it too.

Running from the source code is described in :ref:`installation`.

Batch mode
----------

::

    log = quant4d.batch("analysis.q4d.json", "scans/*.bin", "results", ...
                        Images=["Real" "CoMPh"], Formats=["tif" "png"]);

From a terminal::

    matlab -batch "addpath(genpath('src')); quant4d.batch('analysis.q4d.json', 'scans/*.bin', 'results')"

.. list-table::
   :header-rows: 1
   :widths: 30 70

   * - Argument
     - Meaning
   * - ``session``
     - The session file (``.q4d.json``, **File > Save Session**) or a state struct
       (``app.capture_state()``).
   * - ``files``
     - The datasets: file names, or patterns such as ``"scans/*.bin"``. Files of the
       same name are saved with their folder's name in front (:ref:`batch`).
   * - ``out``
     - The output folder.
   * - ``Images=``
     - The images to save (default: every image of the mode).
   * - ``Formats=``
     - ``"tif"`` (raw values, the default), ``"png"`` (as displayed) or both.
   * - ``RefindBeam=false``
     - Use the session's beam centre in every file instead of finding the beam again.
   * - ``OnError="stop"``
     - Stop at the first file that fails (otherwise it is logged and skipped).
   * - ``App=app``
     - Use a running Quant4D (the last file then stays loaded) instead of one with
       hidden windows started for the run.

``log`` is a table with one row per file (the same as ``batch_log.csv``).

Python version
--------------

The Python version starts with ``quant4d`` (or ``python -m quant4d``) in a terminal;
``quant4d --debug``, ``quant4d --help``, ``quant4d --version`` and
``quant4d batch`` are described in its documentation.
