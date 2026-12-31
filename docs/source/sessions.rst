.. _sessions:

Sessions, layouts and batch processing
======================================

Sessions
--------

**File > Save Session** writes the whole analysis to a ``.q4d.json`` file: the
calibration (beam centre, scale, convergence angle, scan direction and step),
the detector mode with the annular, virtual aperture and custom detector
settings, the real-space ROI, the display settings of each image and which
windows are shown, together with the dataset's path and the settings it was
imported with (the data themselves are not in the file). **File > Open Session**
puts it all back (the windows stay where they are; **Window > Layouts** moves
them): on the loaded dataset at once, otherwise after importing the
session's dataset with the session's import settings. A dataset that has moved
is looked for beside the session file, and then Quant4D asks where it is. If
another file is chosen, it keeps what its own header states (see :ref:`batch`). The
Python version reads and writes the same files. While a dataset is loaded the
analysis is also saved every two minutes, and on quitting, to
``Quant4D_autosave.q4d.json`` in MATLAB's preferences folder (``prefdir``);
**File > Restore Autosaved Session** opens it. From the command line,
``app.save_session(path)``, ``app.open_session(path)``, ``app.capture_state()``
and ``app.apply_state(state)`` do the same.

Custom detectors come back with their IDs, labels, colours, settings and
geometry, centre axis and **Math** formula. A mask made from a file is left out
(it needs its file), and a warning says which.

What a session holds
^^^^^^^^^^^^^^^^^^^^

A session file is plain JSON (``schema_version`` 1), the same as the Python
version's, one section per part of the analysis.  Positions are 0-based
diffraction pixels and scan frames, with the scale (mrad per pixel) beside
them, so a session can be applied to a dataset of another camera length.

.. list-table::
   :header-rows: 1
   :widths: 22 78

   * - Section
     - Contents
   * - ``dataset``
     - The dataset's path, size and modification time, and the settings it was
       imported with (format, scan and pattern size, byte order, binning, …).
   * - ``calibration``
     - Beam centre and radius, convergence semi-angle, mrad per pixel, voltage,
       scan step and units, annular ring step, band-pass.
   * - ``mode``
     - The detector mode (Alignment, Annular, Virtual Aperture, CoM, DPC, Custom).
   * - ``annular``
     - Inner and outer radii, segments, rungs, rotation, scan direction and flip,
       background subtracted for iCoM (``icom_background``: ``plane``, ``mean`` or
       ``none``; sessions without it get ``plane``).
   * - ``virtual``
     - Aperture centre and radius, symmetry, invert and mirror settings.
   * - ``custom``
     - Every custom detector (shape, geometry, weight, colour, label) and how they
       are combined.
   * - ``roi``
     - The real-space ROI: shape, geometry, invert, pattern mode, a mask from a file.
   * - ``display``
     - Per image: colour map, invert, brightness, contrast, gamma, mask opacity.
   * - ``windows``
     - Per window: whether it is shown, and where.

Undo, the layouts and the autosave use the same state:
``app.capture_state(sections)`` reads only the sections named.

Recent files
------------

**File > Open Recent** lists the last ten datasets; each is reopened with the
import settings it was imported with.  The list is shared by every MATLAB
session of the user (``getpref("Quant4D", "RecentFiles")``).

Undo and redo
-------------

**Edit > Undo** (Ctrl+Z) and **Redo** (Ctrl+Y, or Ctrl+Shift+Z from any window)
step back and forth through changes of the calibration, the detector mode and
its settings, the custom detectors and the real-space ROI, up to 50 steps. A
change is recorded once it has stayed the same for half a second, so a drag is
one step. Display settings and window positions are not undone, and the
history starts again with each dataset and after **Swap Diffraction X/Y**.

Layouts
-------

**Window > Layouts > Save Current Layout** keeps where every window is and
which image windows are open, under a name (kept with
``getpref("Quant4D", "Layouts")``); choose the name in **Window > Layouts** to
arrange the windows that way again. **Default** puts the windows back as at startup (sizes too), with the
other image windows of each space staggered behind its main image; **Delete Layout** removes one.

.. _batch:

Batch processing
----------------

``quant4d.batch`` runs one analysis (a session file, or ``app.capture_state()``)
over many datasets, without dialogs::

    log = quant4d.batch("analysis.q4d.json", "scans/*.bin", "results", ...
                        Images=["Real" "CoMPh"], Formats=["tif" "png"]);

Each file is imported with the session's import settings. A file with a header of
its own (DM3/DM4, HDF5/EMD, MRC, MIB) keeps what that states: data offset, type, byte
order, sizes, voltage and scan step. Only the choices made in the Import window
(axis order, sub-image, partial import, binning, memory) come from the session,
and the scan shape when the header gives only the number of frames. A raw file is
read exactly as the session says. The transmitted beam
is found again in each file (``RefindBeam=false`` keeps the session's beam
centre), and the detectors keep their place relative to it. The chosen images
(by default every image of the mode) are saved to the output folder as
``<file>_<image>.tif`` (raw) and/or ``.png`` (as displayed), with
``<file>.q4d.json`` holding the analysis of each file and ``batch_log.csv``
listing each file's outcome, beam centre, outputs and any message. Files of the
same name in different folders are saved as ``<folder>_<file>``, with a number behind
if that is not enough or if the session file or a dataset would be written over. A file that
fails is skipped (``OnError="stop"`` stops the run instead). Image names are
the same as Python's, so the files are those Python
Quant4D's ``quant4d batch`` writes. By default a Quant4D with hidden windows is
started for the run and closed afterwards; ``App=app`` uses a running one (the
last file then stays loaded). See ``help quant4d.batch``.

All arguments, and running a batch from a terminal, are in :ref:`launching`.
