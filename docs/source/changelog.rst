.. _changelog:

Changelog
=========

3.9 (2026-12-31)
----------------

Matches the Python version 1.7.0.

* **Results change: iCoM/iDPC**: the scan is integrated together with its mirror images, so an image
  whose opposite edges differ is no longer bent, and a background is subtracted from
  CoM X and Y first: **Plane** (default; removes descan), **Mean** or **None**, in the
  Scanning Direction panel. CoM and dCoM images are of the field as measured. The
  choice is kept in sessions (``icom_background``); those saved by an earlier version
  open with Plane.
* **Results change: Auto scan direction** ignores descan, and of the two directions 180° apart takes
  the one with bright atoms in iCoM. This assumes a thin, atomically resolved
  specimen; the panel says when the sign was assumed or is ambiguous, and **+180°**
  turns it. Scans with fewer than 3 positions along an axis no longer raise an error.
* **Outer radius at its maximum**: such a detector still reaches the outermost pixels
  after the beam, the scale or the Annular Integration Step is changed. It kept the old
  radius, so the outermost pixels could be left out.
* **Sessions and batch runs on other files**: a DM3/DM4, HDF5/EMD, MRC or MIB file
  opened with another file's session keeps the data offset, type, byte order, sizes,
  voltage and scan step of its own header. Only the choices made in the Import window
  (axis order, sub-image, partial import, binning, memory) come from the session, and
  the scan shape where the header gives only the number of frames. Raw files are read
  as the session says, EMPAD files too (the Python version keeps the frame footer and the
  scan size it finds for an EMPAD file).
  Earlier versions used the session's values for files with a header too, so results they
  made this way can be wrong, and they stored those values with the file: run such batches
  again from the original session, do not reuse the ``.q4d.json`` files they wrote, and
  choose **File > Open Recent > Clear Recent** before importing those files again.
  The iCoM/dCoM bandpass filter keeps its spatial frequencies on a scan of another size.
* **MRC files with an extended header** are read from the right position (the extended
  header was taken for data), also when opened from a session or the recent files of an
  earlier version. Images made from such a file before are wrong.
* **Integer files**: sessions, recent files and batch runs record the data type of the
  file. They recorded the type in memory (32-bit float), so such files were read
  wrongly or not at all when reopened. For files with a header, sessions saved by
  earlier versions are corrected on opening.
  A raw file without a header has to be imported once more with its type set, and the
  session saved again.
* **Swap Diffraction X/Y**, as in the Python version: for a detector that is not square
  the two sizes are exchanged and the data read that way, which corrects sizes entered
  the wrong way round (the patterns were transposed). The patterns of a square detector
  are still transposed, now with all custom masks in every mode, and sessions, batch runs,
  Swap Dataset and exports follow the swap. The undo history starts again after it.
  A session saved after such a swap by an earlier version does not say so: align the
  beam and place the detectors again.
* **Math masks** follow the masks they use. When the transmitted beam is moved, all
  custom masks are made again: mirror images, grids and wedges are laid out from the new
  beam centre, unless their centre axis was moved. The apertures themselves stay where
  they were placed.
* **Batch**: datasets of the same name in different folders no longer overwrite each
  other's results (``<folder>_<file>``, then a number), and the session file and the
  datasets are never written over.
* **Scripts**: ``quant4d.integrateCoM`` mirrors the scan by default
  (``Boundary="periodic"`` gives the earlier result) and subtracts a background only when
  asked (``Background="plane"``). ``quant4d.binRange`` takes the radii at the nearest ring
  edges.

3.8 (2026-12-28)
----------------

Matches the Python version 1.6.0.

* **Results change: annular and CoM detectors end at the drawn outer circle.** They also
  counted the pixels up to one Annular Integration Step beyond it (3.3 to 3.7), so BF,
  ABF and ADF values were too high, and detectors that share a radius overlapped. To
  reproduce an earlier image, make the outer radius one step larger. DPC images do not
  change, but their mask is now shown as it is used. For CoM, set the outer radius
  slightly larger than the beam. Saved sessions keep their radii, so their annular and
  CoM values change too.
* The inner and outer radius stay at least one step apart, and the outermost pixels can
  be selected.
* **Freeze while windows open**: MATLAB could stop responding for minutes when a window
  was put in place while another one was being drawn, for example during an import. A
  window now waits until Quant4D has finished what it is doing.

3.7 (2026-12-27)
----------------

Matches the Python version 1.5.0.

* **Snap to Disk**: right-click a custom **Circle**, either draggable aperture of a
  **Grid**, or the aperture in **Virtual Aperture** mode, to centre it on the
  diffraction disk under it, even one that is far
  weaker than the transmitted beam or unevenly bright. Nothing moves if no disk is
  found.
* **Fit Lattice**: right-click a draggable aperture of a **Grid** to fit the grid to all
  the diffraction disks that can be seen, from two roughly placed apertures. The status
  line gives the two spacings and the angle between them.
* **Picking the beam**: a double-click on the Alignment page fits the disk that was
  clicked, so weak disks are found too. The centre can differ slightly from before.
* **Typing slips in the tables**: something that is not a number (``,7`` for ``.7``,
  or nothing) typed as a custom mask's coordinate, radius or weight, or as a vertex
  of a real-space polygon, is put back and the status line says why.
* **Duplicating a custom mask** keeps its colour.
* **Closing the mask colour picker** with Esc or Cancel leaves the colour as it is
  (it raised an error).
* **Mouse wheel on a grid's second radius**: it changes the radius (it did nothing).

3.6 (2026-12-24)
----------------

Matches the Python version 1.4.0: sessions, undo, batch processing, publication
export, measuring tools and window layouts.

* **Startup (2026-12-23)**: the windows are put in place again only once the startup
  has finished; on a slow computer this could interrupt it with an error in the
  Command Window.
* **Fixes (2026-12-23, last)**: the export summary follows a start or size typed for
  a partial export (it changed only when the rectangle was dragged; the exported
  data was right), and the Measure and Region Statistics windows no longer show a
  stray "Label".
* **Units in the tool windows (2026-12-23)**: the line profile, FFT, Measure and
  Region Statistics windows write Å and µm (they showed ``A`` and ``um``), also in
  the tables they copy and save.  Metadata files keep the unit codes.
* **Tool windows and startup (2026-12-23)**: the mouse wheel zooms the line profile
  and FFT windows; Home shows the whole plot, and Delete closes a line profile, FFT,
  Measure or Region Statistics window with its line or rectangle.  The startup
  arrangement is applied again once the windows are drawn, and each window is put in
  place again after it is first shown.  An image's right-click menu is the Python
  version's: Reset View first, then the tools with their keys (a real-space ROI is
  deleted from its own right-click menu).
* **Feedback fixes (2026-12-23, later)**: windows are really moved to their place
  (a window shown for the first time could sit a menu bar lower than its
  Position, and Ctrl+Home did not move it); Ctrl+Home no longer prints
  ``ans = 1``; no warning about deleting a running timer after an import; Invert is
  allowed after opening a session with a real-space ROI from a file and after the
  Mask Imported note; Ctrl+L Line Profile, Ctrl+M Measure and Ctrl+Home Default
  layout; the Save list shows each image's panel letter in click order; round
  annular steps again when the shown scale is rounded.
* **Feedback fixes (2026-12-23)**: Save Figure Panel works with colour images
  (CoM phase, colour wheel, masks) and its dialog starts in the chosen format.
  A real-space ROI chosen in the list is selected, so the arrow keys move it at
  once; a point ROI stays on the scan (frames 1 to n); a real-space ROI from a
  file can be inverted.  Opening the Import window hides the mask windows too.
  The line profile zooms and pans along the line only, and Ctrl+drag scales
  the axes of the profile and FFT plots.  **Window > Layouts > Default** puts the
  sizes back too and staggers the other image windows.  Windows are placed on
  the monitor they are on, the primary being the one at the origin; the
  Settings window opens beside the main window, title bars level.
* **Docs**: *Launching the application* (after Installation) and *Sessions,
  layouts and batch processing*.
* **Feedback fixes (2026-12-22)**: Show All Images is Ctrl+U (Ctrl+A is
  select-all again) and Ctrl+W closes the Settings, Import, Save, shortcut and
  tool windows. The arrow keys move the selected annotation (Shift: ten
  pixels); Shift while rotating an ROI turns it in 45° steps; a point ROI sits
  on whole frames. **Swap Diffraction X/Y** on a square detector asks whether
  the beam alignment still holds and keeps the detectors and masks, transposed
  (a non-square detector is aligned again). The annular integration step fits a
  whole number of times into the transmitted beam, preferring a round step
  (0.1, 0.25, 0.5 mrad, ...) when one divides α. The FFT starts linear with
  the mean kept, is calibrated for a diffraction pattern too (1/mrad, or Å),
  offers a link to the calibration when there is none, and the FFT and profile
  plots pan and zoom. Open Session imports the file again when the loaded
  dataset is another import of it. An ROI from a file has no outline and no
  "check the mask" dialog. AutoCurl runs on the first CoM visit after an undo
  or autosave too. The Default layout and the Import window use the main
  window's monitor; the Settings window no longer opens a title bar too low.
  The Annotated export box is declared in the app files. The wheel steps the
  custom-mask coordinate table; the Save folder path has one kind of
  separator; the session restores brightness and contrast (tested).

* **File > Open Session** restores every custom mask type with its geometry,
  options, centre axis and Math formula. Before, only circles kept their place.
  It also no longer moves the windows: it still shows and hides them as the
  session did, and **Window > Layouts** puts them in place.
* Closing Quant4D no longer reports "Error while evaluating Figure DeleteFcn"
  when one of its windows cannot be closed. Starting it no longer warns
  "Focusing this component is not supported".
* The new session, layout, recent-file, batch and export code now sits in the
  methods blocks App Designer keeps. Before this fix, opening ``Quant4D.m`` in
  App Designer dropped that code, and the app stopped at startup with
  "Unrecognized function or variable 'setup_extra_menus'" (a blank window
  with only the Edit menu).
* **Batch processing**: ``quant4d.batch(session, files, outFolder)`` runs a
  session's analysis over many datasets: each is imported with the session's
  settings, the beam is found again, and the chosen images, a session file per
  dataset and a CSV log are written, with the same names as Python Quant4D's
  ``quant4d batch``. A file that fails is skipped and logged.
* **Publication export**: annotated images can be PNG, SVG or PDF, with a
  scale bar, the colour wheel (CoM phase), an inset of the detector mask and a
  label from a template (``{mode} {inner}-{outer} {unit}, {voltage} kV``).
  **Save Figure Panel** tiles the selected images into one labelled figure with
  a shared scale bar. Saved PNGs and TIFFs carry the analysis that made them
  (PNG text chunk ``Quant4D``, TIFF ImageDescription), as in Python Quant4D.
* **Measure** and **Region Statistics** in the image windows' right-click
  menu: a line's calibrated length, direction and (in mrad) lattice spacing; a
  rectangle's pixel count, area, sum, mean, std, median, min and max. Both copy
  their table or save it as CSV.
* The diffraction window's pattern list adds **min**. Every mode stays in the
  list for a point ROI, which shows the frame itself (sum) until the ROI covers
  several frames again; mean, max, min and std used to disappear from the list.
* **Sessions**: **File > Save Session** / **Open Session** keep the whole
  analysis in a ``.q4d.json`` file with the dataset's path and import
  settings; opening one imports the dataset if needed. The Python version uses
  the same files. The analysis is autosaved every two minutes (**File >
  Restore Autosaved Session**).
* **Edit > Undo / Redo** (Ctrl+Z, Ctrl+Y or Ctrl+Shift+Z) for the calibration,
  detector, mask and ROI settings, 50 steps.
* **Window > Layouts**: save the window arrangement under a name and return to
  it, or to the startup arrangement.
* **File > Open Recent** lists the last ten datasets. A file imported before,
  and unchanged since, gets the settings of that import filled in.
* **Help > Keyboard Shortcuts** (Ctrl+/) lists every shortcut, with a search box.
* Data tips in calibrated image windows add the scattering vector (mrad), its
  angle and the lattice spacing (Å) in diffraction, and the probe position in
  scan units in real space.
* ``Quant4D.capture_state`` / ``apply_state`` read and set the whole analysis
  (calibration, detector settings, masks, ROI, display, windows) in the JSON
  layout of the Python version, for sessions, undo and batch processing.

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
