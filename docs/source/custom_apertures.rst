.. _custom_apertures:


.. |circle| image:: ../../src/icons/circle.svg
    :height: 2ex
    :class: no-scaled-link
.. |grid| image:: ../../src/icons/grid.svg
    :height: 2ex
    :class: no-scaled-link
.. |grid_no_tb| image:: ../../src/icons/grid_no_tb.svg
    :height: 2ex
    :class: no-scaled-link
.. |bandpass| image:: ../../src/icons/bandpass.svg
    :height: 2ex
    :class: no-scaled-link
.. |wedge| image:: ../../src/icons/wedge.svg
    :height: 2ex
    :class: no-scaled-link
.. |poly| image:: ../../src/icons/poly.svg
    :height: 2ex
    :class: no-scaled-link
.. |openMask| image:: ../../src/icons/openMask.svg
    :height: 2ex
    :class: no-scaled-link
.. |mirrored| image:: ../../src/icons/mirrored.svg
    :height: 2ex
    :class: no-scaled-link
.. |invertColors| image:: ../../src/icons/invertColors.svg
    :height: 2ex
    :class: no-scaled-link
.. |colorPicker| image:: ../../src/icons/colorPicker.svg
    :height: 2ex
    :class: no-scaled-link
.. |left_rotate| image:: ../../src/icons/left_rotate.svg
    :height: 2ex
    :class: no-scaled-link
.. |right_rotate| image:: ../../src/icons/right_rotate.svg
    :height: 2ex
    :class: no-scaled-link
.. |mirrorHorz| image:: ../../src/icons/mirrorHorz.svg
    :height: 2ex
    :class: no-scaled-link
.. |mirrorVert| image:: ../../src/icons/mirrorVert.svg
    :height: 2ex
    :class: no-scaled-link
.. |transpose| image:: ../../src/icons/transpose.svg
    :height: 2ex
    :class: no-scaled-link
.. |centreAxis| image:: ../../src/icons/centreAxis.svg
    :height: 2ex
    :class: no-scaled-link
.. |math| image:: ../../src/icons/math.svg
    :height: 2ex
    :class: no-scaled-link

================
Custom Detectors
================

Quant4D offers a number of more flexible detector mask options that can also be
interfered in several different ways, as described in further detail below. 

Detector Types
**************
There currently six pre-defined detector mask options, as listed below, with
the added ability to import a pre-calculated diffraction mask (with caveats).
Pre-defined masks are centered on the transmitted beam unless their centre axis
is moved (see |centreAxis| below).

| |circle| - Circular aperture (can be mirrored for a pair of apertures).
| |grid| - Grid of circular apertures
| |grid_no_tb| - Grid of circular apertures, excluding the transmitted beam,
  as well as every 2nd lattice location. Especially useful when interrogating
  superlattice reflections, whilst ignoring Bragg reflections from the matrix. 
| |bandpass| - Bandpass mask.
| |wedge| - Wedge mask extending from the transmitted beam to the edges of the
  diffraction pattern. Default is mirrored across the transmitted beam;
  however, this can be turned off to only capture scattering on one side of
  diffraction space.
| |poly| - User-drawn polygon shaped diffraction mask.
| |openMask| - Import a mask image from file.
| |math| - Mask from a formula combining other masks (see `Mask maths`_).

In the detector mask table, each mask has attributes listed as described below:

* **ID** : A letter-based ID used in the software for addressing each mask.
* **Type** : Mask class (``Circle``, ``Grid``, ``GridNoCenter``, ``Bandpass``,
  ``Wedge``, ``Polygon``, ``File``)
* **Label** : User-defined label for easy data-specific context.
* **✅** : Enable/disable mask (disabled mask annotations are hidden).
* **👁** : Show/hide mask annotation (does not affect enable/disable state).
* **μ** : Mask weighting (default = 1; limits = (-Inf, Inf))

*Tip:* to centre a Circle, Grid, Bandpass or Wedge mask somewhere other than
the transmitted beam, use the |centreAxis| button below.

Detector mask interactions
**************************
The user can add as many instances of a detector type as they wish. Because of
this, the interaction between masks must be defined, both at the inter- and
intra-mask level.

Inter-mask
========== 
This controls the interaction between all enabled detector masks.

* **Color Mix**: Images generated from each detector mask are added together
  with their automatically assigned color, which can also be changed by the
  user. (Default)
* **Union**: Logical `or` operation across all enabled detector masks.
  Resultant mask is binary 0 or 1. 
* **Intersection**: Logical `and` operation across all enabled detector masks.
  Resultant mask is binary 0 or 1.
* **Additive**: Similar to Color Mix; however, detector masks are added before
  image generation, thus individual component images are less obvious in the
  final resultant image. Additive overlap between detector masks can result in
  significant weighting in diffraction space.
* **Current only**: Only generate an image using the currently selected
  detector mask, irrespective of other enabled detector masks. 

Intra-mask
==========
Similar to inter-mask operations, some detector masks can result in overlapping
components, requiring well-defined behavior. 

* **Union**: Logical `or` operation for all components within the selected
  mask. Resultant mask is binary 0 or 1. (Default)
* **Intersection**: Logical `and` operation for all components within the
  selected mask. Resultant mask is binary 0 or 1.
* **Additive**: Any overlapping components within the selected mask will be
  added, resulting in increased weighting in those regions of diffraction
  space.

Mask-specific options
*********************
Several mask transformation options exist depending on the specifics of the
selected mask geometry. Not all options are available at all times. 

| |mirrored| - mirror the mask across the transmitted beam.
| |invertColors| - invert the mask ([True, False] -> [False, True]).
| |colorPicker| - change mask display color.
| |left_rotate|, |right_rotate| - rotate mask by angle in the dropdown.
| |mirrorHorz| - mirror the mask across the horizontal plane ([x, y] -> [x, -y]).
| |mirrorVert| - mirror the mask across the vertical plane ([x, y] -> [-x, y]).
| |transpose| - transpose the mask ([x, y] -> [y, x])
| |centreAxis| - free the centre axis (Circle, Grid, Bandpass and Wedge): drag
  the point that appears to move the mirror centre, grid origin, bandpass
  centre or wedge apex off the transmitted beam; right-click the point to reset
  it to the beam centre. Press the button again to lock the axis where it is.

**Snap to Disk**: right-click the outline of a Circle, or of either draggable
aperture of a Grid, to centre it on the diffraction disk under it, to a fraction
of a pixel. The disk can be orders of magnitude weaker than the transmitted beam
and unevenly bright; dead pixels are ignored. The aperture keeps its radius. The
disk's radius is expected to be within about 25% of the transmitted beam's (so
align the beam first), and its centre within one beam radius of the aperture's.
The status line of the main window says how far it moved; if no disk is found,
nothing moves.

**Fit Lattice**: right-click the outline of either draggable aperture of a Grid to
fit the grid to all the diffraction disks that can be seen. Put the two apertures
roughly (within about one beam radius) on two disks first, and align the beam. Weak
disks are looked for where the others predict them; absent disks do no harm. The
status line gives the two spacings and the angle between them. The grid's origin
stays on its centre axis, and the status line says how far from it the disks' own
centre is; while the axis point is shown (|centreAxis|), it moves there too. The
apertures keep their radius. If no lattice is found, nothing moves. It works best
when the disks do not overlap: with overlapping disks (a highly convergent beam) it
may find no lattice.

Mask maths
**********
The |math| button adds a mask defined by a formula of the other masks. The
formula is typed in the **Math** tab of **Settings** and applied with
**Evaluate**. Each mask is referred to by its **ID** (``A``, ``B``, ...), as a
2-D array whose 1st and 2nd dimensions are the X and Y axes of the diffraction
pattern. For example:

* ``A & (B | C)``: the union of B and C, intersected with A.
* ``(A.^2 + B .* C)'``: A squared plus B times C, element-wise, then transposed.
* ``[A(1:3,:) ; B(4:end,:)]``: rows 1-3 of A followed by rows 4 to the end
  of B.

A formula is evaluated again whenever a mask it uses changes, also through other
**Math** masks. If it no longer works (a mask it uses was deleted), the mask stays as it
was. All masks are made again after the transmitted beam has been moved.

Formulas use MATLAB syntax, but they are parsed rather than run, so only the
following are accepted:

* numbers, ``pi``, ``eps``, ``Inf``, ``NaN``, ``true``, ``false`` and mask IDs;
* operators ``+ - .* ./ .^ * / ^``, ``== ~= < <= > >=``, ``& | ~ && ||`` and the
  transposes ``'`` and ``.'``;
* ranges ``a:b`` and ``a:s:b``, indexing such as ``A(1:3,:)``,
  ``A(end,2:end)`` or ``A(k)``, and concatenation ``[A, B; C D]``;
* the functions ``abs sqrt exp log log2 log10 sin cos tan round floor ceil fix
  sign mod rem max min sum mean any all rot90 fliplr flipud circshift transpose
  double single logical not and or xor zeros ones numel size isnan isinf``.

Anything else is reported as an error, and the mask is left unchanged. A
scalar result fills the whole pattern.
