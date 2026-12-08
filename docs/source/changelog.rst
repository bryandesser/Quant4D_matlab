.. _changelog:

Changelog
=========

3.2 (December 2026)
-------------------
`Quant4D` 3.2 splits the app into four App Designer apps, one per window, so each
window can be edited on its own in App Designer.

Windows and startup
^^^^^^^^^^^^^^^^^^^
* The **Settings**, **Import** and **Save/Export** windows are now apps of their
  own (``Quant4DSettings``, ``Quant4DImport``, ``Quant4DExport``) alongside the
  main window (``Quant4D``); they share the dataset and settings through
  ``quant4d.Session``.
* A **"Starting Quant4D"** window shows while the app opens.
* Until a file is chosen in the Import window, the preview panel, preview image
  and Settings window stay hidden.
* The Import window opens on top of the preview image.
* In Import mode the Misc and Info tabs (Settings) and the Export Dataset tab
  (Save/Export) are greyed out instead of removed.

Images and detectors
^^^^^^^^^^^^^^^^^^^^
* **Click and drag** on an image pans it (ROIs and other annotations still drag
  as before).
* The diffraction combine dropdown (sum, mean, max, ...) is created on the
  Diffraction window by the app.
* The bandpass panel is named **iDPC / dDPC** in DPC mode and is disabled outside
  CoM and DPC modes.
* Rotating a custom detector whose centre axis has been moved turns it about that
  axis instead of the beam centre.
* Dragging an export ROI moves it in every window of the same space, and the
  export details update when the drag ends.

Packaging and development
^^^^^^^^^^^^^^^^^^^^^^^^^
* ``buildtool package`` builds the app installer from everything in ``src``,
  including all four apps and every icon.
* ``buildtool check`` fails if an icon path in the app XML files is not a bare
  file name.

3.1 (December 2026)
-------------------
`Quant4D` 3.1 brings the MATLAB version level with the features added to the
Python version up to its 0.4.2 release.

Calibration
^^^^^^^^^^^
* **Scan step** in the Import window and in **Settings > Windows**, scaled by
  partial import and export sampling, listed in the Info tab and written on
  export.
* **Accelerating voltage** in the Import window (default 300 kV); the
  diffraction scale can be shown in mrad/px, 1/Å/px or px.
* **DM3/DM4 calibration** sets the diffraction scale and scan step on import.
* **py4DSTEM EMD calibration** (beam centre, mrad/px, convergence angle, scan
  step) sets the transmitted beam on import, allowing for partial import and
  binning.
* **Scale bars** on the diffraction and real-space windows.
* The diffraction scale is shown to 4 decimal places.
* iCoM/dCoM **bandpass** limits in px, 1/Å or mrad. The filter now works in
  spatial frequency, so its radius is the same in both directions on
  non-square scans.

Detectors, CoM and DPC
^^^^^^^^^^^^^^^^^^^^^^
* **Centre axis** button for Circle, Grid, Bandpass and Wedge custom detectors:
  drag the mask centre off the beam centre; right-click resets it.
* The first visit to CoM or DPC with a dataset runs AutoCurl, places the
  detector at the beam centre, and opens the phase/magnitude, iCoM and dCoM
  windows and **Settings > Windows**.
* AutoCurl keeps the current flip when the field is symmetric.
* **Mask maths** formulas are parsed instead of passed to ``eval``; only the
  operators and functions listed in :doc:`custom_apertures` are accepted.

Display and windows
^^^^^^^^^^^^^^^^^^^
* Histogram: gold **γ** handle to drag the gamma, axis 5 % past the image
  range, double-click to reset brightness, contrast and gamma.
* Keyboard shortcuts (F5, Ctrl+O, Ctrl+S) work from every window; image windows
  add +/- zoom and Home (see :ref:`shortcuts`).
* The mask icon in the Display tab resets the mask opacity to 0 %.
* Double-click a disk in the diffraction window (Alignment page) to make it the
  transmitted beam.
* First window layout: windows open beside Settings at the top of the screen.
* **Fix Circle / Fix Square** on the right-click menu of ellipse and rectangle
  ROIs.
* **Settings > Windows**: diffraction scale and scan step, both tabs laid out
  the same way; W/H is the display area.
* File sizes are shown in bytes and GiB.

Export
^^^^^^
* **py4DSTEM EMD export**: the dataset as a py4DSTEM DataCube with its
  calibration, the images selected in the Save Images tab and a record of the
  session. Files open with ``py4DSTEM.read``.
* HDF5 export writes the dataset as ``/data`` with a ``/metadata`` group (scan
  step, voltage, export ranges, transmitted beam), like the Python version.
  Files exported by 3.0 (``/STEM4D``) still import.

Fixes
^^^^^
* Scale bars no longer raise listener errors when a second dataset is imported.

3.0 (December 2026)
-------------------
* Requires MATLAB R2026b; the app is saved in App Designer's plain-text format
  (``Quant4D.m`` and ``Quant4D.xml``).
* Fixes: custom File-mask invert, Color Mix orientation, inverted point ROI,
  ROI max/std patterns, display of a constant image, re-saving a DPC mask TIFF
  stack, EMPAD file-size check, histogram bin edges, NaN zeroing in the
  preview, the Import window hides as soon as Import Data is clicked, and
  closing a progress window cancels a cancellable task.
