.. _graphical_user_interface:

Graphical user interface
========================
The graphical user interface (GUI) allows for intuitive interactions with
4D-STEM data. The GUI consists of two main windows and several other windows as
needed, as described below. 

Main window
-----------
The main window shows the controls of the current mode. Each mode is shown below
(choose a tab to see each one).

.. tab-set::

   .. tab-item:: Import Preview

      .. figure:: ../_static/main_window_preview.png
         :alt: Main window in Import Preview mode
         :align: center
         :width: 255px

         **Import Preview:** Check individual diffraction frames before importing.

   .. tab-item:: Alignment

      .. figure:: ../_static/main_window_alignment.png
         :alt: Main window in Alignment mode
         :align: center
         :width: 255px

         **Alignment:** Fit and calibrate the transmitted beam.

   .. tab-item:: Annular

      .. figure:: ../_static/main_window_annular.png
         :alt: Main window in Annular mode
         :align: center
         :width: 255px

         **Annular:** BF and DF imaging with a round or annular detector.

   .. tab-item:: Center of Mass

      .. figure:: ../_static/main_window_com.png
         :alt: Main window in Center of Mass mode
         :align: center
         :width: 255px

         **Center of Mass:** CoM images from an annular or round detector.

   .. tab-item:: Segmented (DPC)

      .. figure:: ../_static/main_window_dpc.png
         :alt: Main window in Segmented (DPC) mode
         :align: center
         :width: 255px

         **Segmented (DPC):** Segmented annular detector and DPC images.

   .. tab-item:: Virtual Aperture

      .. figure:: ../_static/main_window_virtual.png
         :alt: Main window in Virtual Aperture mode
         :align: center
         :width: 255px

         **Virtual Aperture:** A round aperture with rotational and mirror symmetry.

   .. tab-item:: Custom Detectors

      .. figure:: ../_static/main_window_custom.png
         :alt: Main window in Custom Detectors mode
         :align: center
         :width: 255px

         **Custom Detectors:** Any number of masks combined into one detector.

Use the **Detector** menu in the main window to select a mode. The
**Dataset** menu opens Import and, once data is loaded, offers dataset
information and dataset swapping.

Use **Settings > Calculation Policy** to choose when images update. **Active**
updates during interaction, **Reduced** updates when the interaction ends, and
**Passive** updates on demand with Refresh (F5) or when changing detector mode.
 
* **Import Preview**: for previewing individual diffraction frames before
  importing the entire dataset.
* **Alignment**: fit and calibrate transmitted beam centering and radius, 
  including automatic alignment procedure. 
* **Annular**: control simple annulus mask for BF/DF imaging.  
* **Segmented (DPC)**: generate a segmented annular or round detector and compute
  DPC-related images.
* **Center of Mass**: compute CoM-related images from an annular or round detector 
  mask. 
* **Virtual Aperture**: control a round virtual aperture with rotational and/or
  mirror symmetry operations. 
* **Custom Detectors**: generate any number of additional detector masks or
  import your own from file. 

Import window
-------------
.. image:: ../_static/import_window.png
    :scale: 100%
    :width: 306
    :height: 268
    :align: right
    :class: no-scaled-link

The import window allows the user to import several common file formats (EMPAD,
Gatan, Medipix, MRC, HDF5, py4DSTEM EMD) as well as any file format for which
the user knows the file structure.

* ``.raw`` files are assumed to be in the EMPAD file format with 128x128
  detector frames separated by a 1024 byte footer.
* ``.dm3/.dm4``, ``.hdf5``, and ``.hspy`` files are scanned allowing the user to
  select the correct dataset.
* ``.mib`` file metadata are scanned for the relevant parameters. 
* Calibrations stored in ``.dm3/.dm4`` files and in py4DSTEM EMD files are
  applied on import; see :ref:`calibration`.
* **File > Open Recent** lists the last ten datasets imported. Choosing one
  opens this window on it. When a file is selected that was imported before and
  has not changed since (same size and modification time), the settings of that
  import are filled in: data type, byte order, axis order, offset, header and
  footer, sizes, partial-import ranges, memory, voltage and scan step. The
  summary says so. **Clear Recent** empties the list. The list is shared by
  every MATLAB session of the user (``getpref("Quant4D", "RecentFiles")``).

Parameters
^^^^^^^^^^
* **Sub-dataset**: Choice of dataset in hierarchical datasets such as ``.hdf5``, 
  ``.hspy``, and ``.dm3/.dm4`` files.
* **Data offset**: Offset to the start of the 4D-STEM dataset in bytes.
* **Data header**: Header data size in bytes repeated before *each* contiguous
  chunk of data. 
* **Data footer**: Footer data size in bytes repeated after *each* contiguous
  chunk of data.
* **Data type**: Data type of the 4D-STEM dataset (8-, 16-, 32-, or 64-bit;
  signed integer, unsigned integer, or floating point)
* **Byte order**: Big or little endian ordering.
* **Axis order**: Order of the data axes as saved on disk. k\ :sub:`x` and
  k\ :sub:`y` represent detector axes (i.e. camera pixels); whereas,
  r\ :sub:`x` and r\ :sub:`y` represent the scan axes (i.e. real space probe
  positions). Default is (k\ :sub:`x`, k\ :sub:`y`, r\ :sub:`x`, r\ :sub:`y`)
  where detector images (k\ :sub:`x`, k\ :sub:`y`) are contiguous in memory.
* **Pixels (x,y)**: Number of detector pixels in each diffraction pattern. 
* **Frames (x,y)**: Number of probe positions.
* **Scan Step**: Distance between neighbouring probe positions in the file, in
  px (uncalibrated, the default), pm, Å, nm or µm. Real-space partial import
  multiplies it by the sampling step.
* **Accelerating Voltage**: Beam energy in kV (default 300 kV), used to convert
  between scattering angle (mrad) and spatial frequency (1/Å).

File information
^^^^^^^^^^^^^^^^
* **Size**: Actual file size in GiB.
* **Estimated size**: Estimated dataset size in GiB based on the above
  parameters. If the two agree, the text will be shown in green; if not, it will
  show in red. 
* **Dataset Info from Metadata**: Information automatically detected from the 
  file metadata.

Import Options
^^^^^^^^^^^^^^
* **Memory**: Physical Memory reads the dataset into RAM (assuming there is
  sufficient memory available); Virtual Memory generates a
  `memmapfile <https://www.mathworks.com/help/matlab/ref/memmapfile.html>`_ for
  lazy loading. Virtual memory option is only available for contiguous datasets
  (i.e. no frame headers or footers), and is not particularly efficient on
  Windows systems.
* **GPU**: Selected CUDA-capable GPU (if available with sufficient memory).
* **Diffraction Partial Import**: Bin and/or crop each diffraction pattern.
* **Real-space Partial Import**: Subsample and/or crop the 4D-STEM dataset probe
  positions.
* **Import Summary**: Summarized import options. 

Preview window
--------------
.. image:: ../_static/import_preview.png
    :scale: 75%
    :width: 549
    :height: 365
    :align: center
    
Upon file selection, but before clicking **Import Data** in the **Import
Window**, the user can view individual frames from the dataset to ensure that
the file parameters are correct. If parameters like header, footer, offset, or
data type are incorrect, frames will display incorrectly especially further into
the dataset. Preset buttons are available for the first, middle, and final probe
positions in x and y, and the user can enter any given probe position as desired.
Image statistics automatically update and the user is given access to image
display controls (brightness/contrast/gamma).

Settings window
---------------

The Settings window has Display, Windows and Info tabs:

.. list-table::
   :widths: 33 33 34

   * - .. image:: ../_static/settings_display_tab.png
          :width: 100%
          :class: no-scaled-link
     - .. image:: ../_static/settings_windows_tab.png
          :width: 100%
          :class: no-scaled-link
     - .. image:: ../_static/settings_info_tab.png
          :width: 100%
          :class: no-scaled-link
   * - **Display** tab
     - **Windows** tab
     - **Info** tab

Display Tab
^^^^^^^^^^^
* **Image**: Currently selected image window. Dropdown allows selection of any 
  currently available image window. 
* **Show image**: Bring currently selected image window to the front (or show if
  currently closed).
* **Image lock**: Lock current image window selection; helps keeps focus on 
  image statistics for the selected image window. 
* **Colormap**: Change the displayed colormap for the selected image window.
* **Invert**: Invert selected colormap.
* **Image stats**: Statistics for the currently selected image window.
* **Histogram**: Display histogram for currently selected image window. Allows 
  for interactive brightness/contrast and log/linear view.
* **Histogram handles**: Drag the two round handles (or the box between them)
  to set the display limits, and drag the gold **γ** handle on the gamma curve
  up or down to set the gamma. The histogram axis extends 5 % beyond the image
  range. Double-click the histogram to reset brightness, contrast and gamma.
* **Brightness/Contrast/Gamma**: Controlled via sliderbar or numerical input;
  reset via the icon at the left. 
* **Mask**: Modify mask opacity used on currently selected image window (i.e.
  diffraction pattern mask or real-space ROI). The icon at the left resets the
  opacity to 0 %.

Windows Tab
^^^^^^^^^^^
* **Show image windows** toggles each window. A highlighted button means the
  window is open.
* **Vector field**: Add vector arrows to real-space images in DPC or CoM
  modes. Modify vector density/sampling and color. Show vector colorwheel.
* **Window size and orientation**: Set the size of the image display area
  (W/H) in real or diffraction space; define x,y orientation (i.e. origin
  location); rotate image; show/hide axes on image. The **Diffraction** and
  **Real-space** tabs share the same layout.
* **Scale** (Diffraction tab): the diffraction scale and its units (mrad/px,
  1/Å/px or px), kept in step with the main window; see :ref:`calibration`.
* **Scan Step** (Real-space tab): the scan step of the loaded data (the file's
  step times the import sampling) and its units.
* **Scale bar**: Show or hide the scale bars on the diffraction or real-space
  windows.
* **Bandpass Filter**: Low and high cut-offs for the iCoM/dCoM images, in px,
  1/Å or mrad; see :ref:`dpc_com`.

Settings Menu and Dataset Operations
^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
The options of the former **Misc** tab moved to where they are used:

* **Swap Byte Order**, **Swap Diffraction X/Y** and **Swap Real-space X/Y**
  are in **File > Dataset Operations**. They swap big endian <-> little endian
  or the x,y axes of the loaded data in memory, in case they were selected
  incorrectly on import, without importing the data again. Swapping the axes is
  most useful for non-square datasets and CoM/DPC.
* **Detector coordinate options** (polar or Cartesian; relative to the
  transmitted beam or absolute; pixel or angular units) are on the
  **Custom Detectors** page.
* **Calculation Policy** is in the **Settings** menu of the main window.

Info Tab
^^^^^^^^
* **Dataset info**: All information and parameters used for the currently loaded
  dataset, including the scan step.

Variables
^^^^^^^^^
.. image:: ../_static/settings_variables_window.png
    :align: right
    :width: 380px
    :class: no-scaled-link

**Debug > Show All Variables** opens the **Variables** window beside
**Settings**. The Debug menu (with the UI recovery command) is only shown when
Quant4D is launched with ``Quant4D(true)``. Closing the window (or choosing the
menu item again) hides it. In the Python version the same tool is a **Variables**
tab of the Settings window.

The window shows a tree view allowing the user to view the value of and relative
path to all of the important and relevant variables. Top level tree nodes are
first level children of the ``app``. For example, the ``ColorWheel`` window
listed under the ``figures`` node can be found at ``app.figures.ColorWheel``.
All variables are displayed read-only at this point.

Image windows
-------------
.. |image_toolbar| image:: ../_static/image_toolbar.png
    :height: 2ex

.. image:: ../_static/image_windows.png
    :align: center
    :scale: 50%

Individual windows are created for all images, including diffraction space,
real-space, ROI masks, and vector colorwheel. All image windows that view the
same space respond simultaneously to any changes in zoom and pan to unify their
field of view. All image windows come with a toolbar |image_toolbar| in the
upper righthand corner that allows the user to export (save, copy, or copy as
vector graphic), query pixel intensities, pan, zoom in/out, and reset the field
of view. Zoom also works from the keyboard (see :ref:`shortcuts`); pan by dragging.

The data tip (the toolbar's pixel query) shows the pixel and its value, and
where that pixel is in physical units once the space is calibrated: in
diffraction windows the scattering vector from the beam centre,
``k=(kx, ky) mrad  |k|=… mrad  φ=…°``, and the lattice spacing it corresponds to
(``d=… Å``, from the accelerating voltage); in real-space windows the probe
position in the scan step's units, ``r=(x, y) nm``. Positions count from the
first pixel (0 there), as in the Python version.

When the windows first open, they are placed beside the **Settings** window at
the top of the screen: the diffraction windows in one column and the real-space
windows in a second, each staggered behind the one before.

Diffraction and real-space windows show a scale bar in the bottom-right corner,
about a fifth of the window wide. It is in calibrated units once the data are
calibrated (mrad for diffraction, the scan step units for real space) and in
pixels otherwise. Scale bars can be switched off in **Settings > Windows**.

Line profile
------------
Right-click an image and choose **Line Profile** to plot the intensity along a
line drawn on it. The profile uses the numerical image, before display contrast,
gamma or colour mapping. Move the line or either end to change the measurement,
set the averaging **Width**, and use **Calibrated units** when the image has a
scale. **Copy** puts the profile on the clipboard, and CSV, MAT and NPY exports
are available. See :ref:`analysis_tools` for details.

FFT of a region
---------------
Right-click an image and choose **FFT of Region** (or press Ctrl+F) to compute
the Fourier transform of a rectangle that can be moved, resized and rotated. The
spectrum can be shown as magnitude or phase, with optional Hann window, log
scale and binning, and clicking it reads out the frequency, angle and spacing.
See :ref:`analysis_tools` for details.

Export Data window
------------------
The **Save/Export** window allows users to save images or export a cropped
and/or binned subset of the original 4D-STEM dataset.

Save Images Tab
^^^^^^^^^^^^^^^
.. image:: ../_static/save_window.png
    :align: right
    :scale: 75%

The **Save Images Tab** displays all images available for saving for the current
imaging mode. The user can select a filename prefix that will be prepended to
all images selected for saving. Additionally, annular collection angles can be
added to the filename, if desired. Multiple images can be selected by holding
**ctrl** whilst clicking, while holding **shift** will select a continuous range
of images for saving. 

* **Raw data**: data will be saved in the same intensity units and pixel density 
  as the original dataset in single precision TIFF file format.
* **As-displayed**: data will be saved as-displayed on the screen in PNG file
  format
* **with annotations**: PNG files will include all visible image annotations
  (i.e. detectors, ROIs, axes, etc.)
* **DPI**: user-defined dots per inch resolution of the PNG file (default 72 
  DPI).

Export Dataset Tab
^^^^^^^^^^^^^^^^^^
.. image:: ../_static/export_window.png
    :align: center

The **Export Dataset Tab** allows the users to export the dataset as HDF5
(``.h5``), py4DSTEM EMD (``.h5``) or raw binary (``.raw``) format with options for
selecting smaller ROIs in the diffraction and/or real-space dimensions (see
:doc:`export`). The output file dimensions can
optionally be appended to the filename for convenience. 

* **Diffraction Partial Export**: diffraction space can be binned to reduce file 
  size; an ROI can be selected by changing the starting location
  (x\ :sub:`1`\, y\ :sub:`1`\) and the total number of pixels (X, Y).
* **Real-space Partial Export**: real-space can be subsampled to reduce file 
  size; an ROI can be selected by changing the starting location
  (x\ :sub:`1`\, y\ :sub:`1`\) and the total number of pixels (X, Y).

Sessions, undo and layouts
**************************
**File > Save Session** writes the whole analysis to a ``.q4d.json`` file: the
calibration (beam centre, scale, convergence angle, scan direction and step),
the detector mode with the annular, virtual aperture and custom detector
settings, the real-space ROI, the display settings of each image and which
windows are shown, together with the dataset's path and the settings it was
imported with (the data themselves are not in the file). **File > Open Session**
puts it all back (the windows stay where they are; **Window > Layouts** moves
them): on the loaded dataset at once, otherwise after importing the
session's dataset with the session's import settings. A dataset that has moved
is looked for beside the session file, and then Quant4D asks where it is. The
Python version reads and writes the same files. While a dataset is loaded the
analysis is also saved every two minutes, and on quitting, to
``Quant4D_autosave.q4d.json`` in MATLAB's preferences folder (``prefdir``);
**File > Restore Autosaved Session** opens it. From the command line,
``app.save_session(path)``, ``app.open_session(path)``, ``app.capture_state()``
and ``app.apply_state(state)`` do the same.

Custom detectors come back with their IDs, labels, colours, settings and
geometry, centre axis and **Math** formula. A mask made from a file is left out
(it needs its file), and a warning says which.

**Edit > Undo** (Ctrl+Z) and **Redo** (Ctrl+Y, or Ctrl+Shift+Z from any window)
step back and forth through changes of the calibration, the detector mode and
its settings, the custom detectors and the real-space ROI, up to 50 steps. A
change is recorded once it has stayed the same for half a second, so a drag is
one step. Display settings and window positions are not undone, and the
history starts again with each dataset.

**Window > Layouts > Save Current Layout** keeps where every window is and
which image windows are open, under a name (kept with
``getpref("Quant4D", "Layouts")``); choose the name in **Window > Layouts** to
arrange the windows that way again. **Default** is the arrangement made at
startup; **Delete Layout** removes one.

Batch processing
****************
``quant4d.batch`` runs one analysis (a session file, or ``app.capture_state()``)
over many datasets, without dialogs::

    log = quant4d.batch("analysis.q4d.json", "scans/*.bin", "results", ...
                        Images=["Real" "CoMPh"], Formats=["tif" "png"]);

Each file is imported with the session's import settings; the transmitted beam
is found again in each file (``RefindBeam=false`` keeps the session's beam
centre), and the detectors keep their place relative to it. The chosen images
(by default every image of the mode) are saved to the output folder as
``<file>_<image>.tif`` (raw) and/or ``.png`` (as displayed), with
``<file>.q4d.json`` holding the analysis of each file and ``batch_log.csv``
listing each file's outcome, beam centre, outputs and any message. A file that
fails is skipped (``OnError="stop"`` stops the run instead). Image names are
Python's (``Dfrn`` for the diffraction pattern), so the files are those Python
Quant4D's ``quant4d batch`` writes. By default a Quant4D with hidden windows is
started for the run and closed afterwards; ``App=app`` uses a running one (the
last file then stays loaded). See ``help quant4d.batch``.
