.. _analysis_tools:

Line profiles and region FFTs
=============================

Right-click an image and choose **Line Profile** or **FFT of Region**.
The tools use the numerical image before display contrast, gamma, or
colour mapping. An image can have one profile and one FFT open together.
Choose an open tool again to bring its window forward.

Line profile
------------

Move the line or either endpoint to change the measurement. **Width**
averages parallel samples across the line. The shaded band on the source
image shows the sampled width. The arrow marks the end of the profile.
**Calibrated units** uses
the source image scale when available. The horizontal axis measures
distance from the first endpoint. **Copy** puts the distance and
intensity on the clipboard as tab-separated columns.

In the profile context, **+** and **−** adjust the width. Use
**Ctrl/Command +** or **Ctrl/Command −** on the source image to zoom.
The line snaps in 45-degree increments when Shift is detected on an
endpoint drag. MATLAB's native drag interaction can show finer increments
while drawing. A completed line has a minimum length of one pixel.

FFT of Region
-------------

Move, resize, or rotate the rectangle to change the sampled region.
The transform uses the rectangle's axes. **Hann** applies a periodic
window. **Subtract mean** removes the window-weighted mean when Hann
is selected. **Magnitude** and **Phase** share the same underlying
complex FFT. Phase is hue, with magnitude controlling brightness.

Use **Log**, **Clip percentiles**, and **Bin width** to adjust the
display. Bins at the far edges that cannot be filled are dropped. Click
on the spectrum to read the frequency components, radius, angle in the
rectangle frame, and spacing where the signal supports it. Frequency
uses cycles per pixel unless the real-space source has an enabled
physical calibration.

Analysis exports
----------------

* **CSV** profiles have ``distance`` and ``intensity`` columns. FFT rows
  have zero-based ``row`` and ``column`` indices, ``kx``, ``ky``, and separate
  ``real`` and ``imaginary`` values. Units are in the JSON companion.
* **MAT** uses MATLAB v7. Profiles store ``distance`` and ``intensity``.
  FFTs store ``spectrum``, ``kx``, and ``ky``. Load with MATLAB
  ``load`` or Python ``scipy.io.loadmat``. The ``metadata_json`` field
  holds the portable metadata alongside the MATLAB ``metadata`` struct.
* **NPY** profiles are N-by-2 little-endian float64 arrays. FFTs are
  little-endian complex128 arrays in frequency row/column order, with
  one-dimensional ``_kx.npy`` and ``_ky.npy`` files.
  Load with ``numpy.load(path, allow_pickle=False)``. These files use
  NumPy's Fortran-order flag to describe MATLAB's storage order.
* **PNG** saves the rendered FFT for presentation.

CSV and NPY exports include a companion with the data suffix followed by
``.json``, such as ``region.npy.json``. Keep it with the data and any
frequency-axis files. It records array roles, units, geometry, settings,
and provenance. FFT numerical exports contain every coefficient of the
centred, unbinned complex transform.

Line scans
----------

A real-space result with one scan row or column appears as a line plot.
Click a position to select its diffraction frame. The cursor follows the
frame controls. When scan-step calibration is available, the plot uses
physical distance. Missing samples remain gaps. Two-dimensional scans
return to the image view.
