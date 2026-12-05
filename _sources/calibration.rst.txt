.. _calibration:

Calibration
-----------
`Quant4D` keeps two calibrations: the diffraction scale (detector pixel size)
and the scan step (distance between probe positions). Both are optional; until
they are set, images, detectors and scale bars are in pixels.

Scan step
*********
The **Scan Step** field in the **Import Window** sets the distance between
neighbouring probe positions in the file, in pm, Å, nm or µm (px means
uncalibrated, the default). Real-space partial import multiplies the step by
the sampling interval, so the step of the loaded data is always correct. The
loaded step is shown, and can be changed, in the **Real-space** tab of
**Settings > Windows**; it is listed in the **Info** tab, drives the real-space
scale bars and is written to exported files.

Diffraction scale
*****************
The diffraction scale is set in the **Alignment** page of the main window, from
the convergence angle and the fitted transmitted beam or directly as a scale
(see :ref:`alignment`). It is also shown in the **Diffraction** tab of
**Settings > Windows**, where its units can be chosen:

* **mrad/px**: scattering angle per detector pixel (default).
* **1/Å/px**: spatial frequency per detector pixel, converted from mrad with the
  relativistic electron wavelength at the **Accelerating Voltage** set on
  import (default 300 kV).
* **px**: uncalibrated.

Changing the scale recalculates the convergence angle, every detector value
shown in mrad, the scale bars and the calibration written on export. The scale
is displayed to 4 decimal places.

Calibration from the file
*************************
When a file carries its own calibration, `Quant4D` applies it on import:

* **DM3/DM4**: the detector calibration sets the diffraction scale (mrad, rad,
  1/nm or Å\ :sup:`-1` per pixel) and the scan calibration sets the scan step.
* **py4DSTEM EMD**: the beam centre, the reciprocal pixel size in mrad and the
  convergence semi-angle set the transmitted beam and the diffraction scale; the
  real-space pixel size sets the scan step.

Both allow for partial import: cropping, binning and subsampling are applied to
the calibration as they are to the data. The calibration found in the file is
listed under **Dataset Info from Metadata** in the **Import Window**.

Scale bars
**********
Diffraction and real-space windows show a scale bar in the bottom-right corner,
rounded to 1, 2 or 5 × 10\ :sup:`n` and about a fifth of the window wide. The
diffraction scale bar is in mrad once the transmitted beam is set (or the file
calibrated it) and the detector values are shown in mrad; the real-space scale
bar uses the scan step. Otherwise both are in pixels. They follow zoom and pan
and can be hidden with the **Scale bar** boxes in **Settings > Windows**.
