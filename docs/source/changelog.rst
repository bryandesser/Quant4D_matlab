.. _changelog:

Changelog
=========

3.5 (December 2026)
-------------------

`Quant4D` 3.5 brings the MATLAB interface level with the Python version 1.3.0:
the same windows, controls, wording, shortcuts and defaults.

* Interface parity with the Python version:

  * The toolbar mode menu appears once a dataset is loaded. Only the
    **Import data** button on the empty page is highlighted, not the toolbar
    icon.
  * The Import window has **Browse...** and a ``/path/to/dataset`` placeholder,
    shows **Swap dataset** beside the GPU choice, and no longer has the file
    type buttons: the type follows from the extension and size, and the offset,
    header, footer, data type and byte order stay editable. The preview frame
    starts at X = 1, Y = 1.
  * **Import Data** (Ctrl+O) and **Save Images** (Ctrl+S) show their shortcuts in
    the File menu. **Dataset Operations** stays enabled, only its entries wait
    for a dataset, and **Preferences** waits for the first dataset. The Debug
    menu no longer has Import File and Breakpoint.
  * Quitting asks for confirmation.
  * Units (mrad, mrad/px, px) are shown inside the numeric boxes.
  * Image statistics read min, max, sum, avg, std. Histogram bars have no
    outline and the gamma handle stays on top of them. The image and colormap
    choices are narrower.
  * Drawing a polygon ROI no longer greys out the other windows.
  * Sentence case in labels. Settings > Windows reads **Image windows** and
    **Center of Mass**.
  * Zooming needs Ctrl with +, =, - or _. Without Ctrl these keys change the
    line profile width. The arrow keys no longer pan: drag to pan.
  * **Import** is no longer in the detector mode menu (use the Import button or
    File > Import Data).
  * Scanning direction controls sit on one line, without the orange highlight;
    the DPC rungs box is on the right; degrees and mrad are shown inside the
    numeric boxes (scan direction, detector rotation, mirror rotation).
  * Virtual aperture: **Rotational symmetry** label on the left, its choice on
    the right with the width of the mirror rotation box.
  * Custom detectors: the intra-mask choice is narrower and shares a line with
    the rotate buttons and step; the seven mask tools sit on one line; the mask
    controls are no longer coloured. **Evaluate** works on the selected Math
    mask, or the last one if another mask is selected.
  * Settings > Windows: **Wheel** (with the colour wheel icon), **Vector field**,
    and fixed-width **Set** / **Set all** buttons.
  * Export window: **Browse...** on the right of the folder box (no shading);
    **Export summary**; **Cancel** beside the green **Export Dataset** /
    **Save Images** button.
  * A new dataset shows the mean diffraction pattern (not the sum).
  * CoM/DPC opens the real-space, iCoM and dCoM windows; Custom Detectors the
    diffraction and real-space images. A window you showed or closed by hand
    stays that way when the mode changes. Outside DPC mode the windows,
    buttons and labels say CoM / Center of Mass.
  * The Apps gallery shows the Quant4D icon (``resources/extensions.json``).
  * Fixed: an error from the zoom keys in an image window before a dataset was
    loaded.

* Window shortcuts Ctrl+Shift+1 and Ctrl+Shift+2 show the diffraction and
  real-space mask windows, as in the Python version.
* The Debug menu, including the UI recovery command, is only shown when Quant4D
  is launched with ``Quant4D(true)``.
* Menu wording follows the Python version: no trailing ellipses, major words
  capitalised, and the phase symbol φ in the CoM phase menus and buttons.
* The File menu no longer has **Open py4DSTEM DataCube**: EMD and HDF5 files open
  through **Import Data**.
* Real-space ROI: an **Edit** panel in the main window sets the ROI's centre,
  size and angle, and a summary line describes the current ROI.
* Real-space images are shown top-down, like the diffraction images (the
  startup never set their axis directions).
* Colormaps are the matplotlib ones (``quant4d.mplColormap``), as in Python;
  diffraction images default to inferno.
* Import Preview is oriented like the diffraction image, is in the detector
  mode list only while previewing, and the mode button reads **Import
  Preview**, greyed, meanwhile.
* Import: **Pixels** and **Frames** rows with the size in brackets; a range ends
  at the last binned pixel. Free GPU memory is checked again just before
  importing.
* Image statistics are laid out as in Python, with the population standard
  deviation. The histogram is blue, without a box. The display choices sit
  beside their buttons.
* DPC lines are white; the annular radius boxes are wider and step in three
  decimals; in CoM/DPC the real-space window opens on top; buttons that stay
  on use the Python accent colour.
* **Debug > Show All Variables** opens a Variables window of its own, closed
  with the app; the Debug menu appears reliably with ``Quant4D(true)``.
* Documentation: new screenshots, the main window modes as tabs, the Variables
  window and the ROI Edit panel; a contributing guide, security policy and
  issue/pull request templates.
* Continuous integration measures code coverage and reports it to Codecov.

3.4 (December 2026)
-------------------

* Open Import on demand, close active line profiles and FFTs when importing,
  and restore access to disabled windows through the UI recovery command.
* Align the startup windows to the display work area. Group the diffraction,
  real-space, and CoM/DPC window toggles in Settings.
* Move mode and calculation policy controls to the main toolbar, combine the
  annular radii into one range slider, and move coordinate controls to Custom
  Detectors.
* Open an FFT for the focused image with Ctrl+F, delete selected annotations
  with Delete, and show the averaging width on line profiles.
* Reuse image graphics and diffraction reductions during real-space ROI
  drags while preserving the diffraction values.

3.3 (December 2026)
-------------------

* Added live line profiles and FFTs of image regions with CSV, MAT, and NPY
  scientific export. FFTs also export PNGs.
* Added line-scan plots, image context actions, custom mask duplication,
  and Dataset and Detector menus.
* The diffraction window defaults to the ROI mean. The reducer, ring
  boundaries, no-count CoM, CoM units and dCoM derivative follow Python
  Quant4D 1.1.0. These changes can affect values compared with MATLAB 3.2.
* EMPAD RAW v1 and v2 are inferred from exact frame sizes with editable
  settings. Nonfinite previews and read-only mapped data receive separate
  handling.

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
