.. _analysis_tools:

Line profiles, region FFTs and measurements
===========================================

Right-click an image and choose **Line Profile**, **FFT of Region**,
**Measure** or **Region Statistics**.
The tools use the numerical image before display contrast, gamma, or
colour mapping. An image can have one of each tool open together.
Choose an open tool again to bring its window forward.

Line profile
------------

.. image:: ../_static/line_profile.png
    :align: center
    :width: 100%
    :alt: A line on the real-space image and its intensity profile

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

.. image:: ../_static/region_fft.png
    :align: center
    :width: 100%
    :alt: A rectangle on the real-space image and its FFT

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

Measure
-------

.. image:: ../_static/measure.png
    :align: center
    :width: 100%
    :alt: A line on the real-space image and the Measure table

Right-click an image and choose **Measure**. Move the line or either end;
Shift snaps it to 45-degree steps, as the line profile. The window gives
the end points (zero-based pixels, as in the Python version), Δx, Δy and
the length in pixels. Once the image is calibrated it also gives the
length and Δx, Δy in its units (nm, mrad, ...). The direction is in degrees
from +x towards +y, which points down as in the image. On a diffraction
pattern in mrad, ``d = λ/θ`` is the lattice spacing whose reflection lies
that far from the centre (λ from the accelerating voltage).

Region Statistics
-----------------

Right-click an image and choose **Region Statistics**. Move, resize or
rotate the rectangle. The window gives its centre, size and rotation and the
number of pixels whose centres are inside. Along each of the rectangle's
axes the start edge is inside and the end edge outside, so an n-pixel-wide
rectangle takes n pixel centres. With a calibration, the window also gives
the area. It gives the sum, mean, standard deviation (N − 1), median,
minimum and maximum of the image there. Pixels that are not finite are left
out.

Both windows have **Copy** (tab-separated, for a spreadsheet) and **CSV…**.
They give the same numbers as the Python version.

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
