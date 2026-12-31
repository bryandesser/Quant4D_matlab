.. _parity_development:

Python parity development
=========================

Revisions
---------

The implementation branch starts at MATLAB master
``a4bd01f2783962a14f7d3f2802884389c557c627``. The plan's MATLAB reference
``b84b404e7a6267d15f8acf70c0f96f53e2713288`` resolves locally and has
diverged from master. It contains separate SVG icon and test changes.
The branch uses master's PNG icons and paired App Designer files.
Python 1.1.0 at ``2da8796aad1de616646722c20ba459b4a17fa12f`` is the
scientific comparison revision.

Numerical and workflow contracts
--------------------------------

The analysis kernels receive an image with rows in y and columns in x
and use zero-based pixel-centre geometry. App figures are adapted from
MATLAB's one-based coordinates at the tool boundary. Profile lengths and
FFT sizes round ties to even. Profiles average interpolated parallel
lines with a one-pixel zero border and omit NaN samples. The FFT uses the
rectangle frame, a periodic Hann, finite-mean fill, weighted mean removal,
the full centred transform, and global inclusive percentiles for rendering.
FFT display bins do not change the exported spectrum.

Diffraction defaults to the selected-frame mean. A point uses the single
frame and temporarily hides redundant reductions. Inversion restores the
multi-frame choices. Weights are applied before selected-frame maximum
and sample standard deviation. Empty selections and single-frame
standard deviation give zero.

Annular imaging, CoM and DPC use the pixels with inner radius <= distance
< outer radius. Ring membership is ``floor(distance / pitch)``: the ring
that starts at the outer radius is not selected, and the radii are at
least one ring apart; ``quant4d.binRange`` is the one place with this rule.
(Python up to 1.5.0 also selected that ring for annular imaging and CoM.)
DPC computes wedge weights before applying scan flip and rotation. CoM
normalizes with the Python float32 epsilon floor, producing
zero vectors for zero counts. CoM components are measured in detector
pixels. iCoM is integrated on the mirrored scan (twice the size along each
axis) after subtracting the background chosen (a plane by default). dCoM is the
Fourier derivative of the field as measured, with the scan taken as periodic: the
mirrored form was less accurate at the edges, so dCoM is not exactly the Laplacian
of iCoM. The 180 degrees that the curl leaves open are chosen by the skewness of the
divergence (threshold 0.3), the same in both versions.

The existing real and diffraction scale models, calibration controls,
and cycles-per-scan-width bandpass are shared with the tools.
The data revision invalidates full-pattern results and ring projections.
A detector-frame result is keyed by geometry and data before applying the
displayed scan flip and rotation. Tool handles own their listeners and are
released on dataset unload or source destruction. The foreground tools
process the newest synchronous drag callback, with throttled previews.

Feature disposition
-------------------

.. list-table::
   :header-rows: 1
   :widths: 14 86

   * - Plan row
     - Implementation and evidence
   * - 1–2
     - Profile and FFT kernels, live tools, and CSV/MAT/NPY exports.
       ``AnalysisParityTest`` uses fixtures generated from Python.
   * - 3–6
     - Modified zoom and profile width keys, Escape through Import/Export
       close handlers, Export Data title, image menu reset and real ROI deletion.
   * - 7
     - Custom mask duplication preserves geometry and settings with a new ID,
       including formula references to existing mask IDs. IDs are not recycled
       within the session. Maths controls follow the mask inventory.
   * - 8–10
     - Existing calibration and bandpass conversion retained. Double-precision
       display statistics, nonfinite masking, selected-frame reducers, and
       Python ring boundaries verified in source and numerical tests.
   * - 11–13
     - Detector and Dataset menus use the existing controls. The existing
       export callbacks own the synchronized yellow export rectangles.
   * - 14–16
     - Horizontal and vertical scan plots, frame selection and calibrated
       cursor. EMPAD inference checks exact records and shows ambiguous or
       inconsistent hints. Touched controls describe the relevant units.
   * - 17–18
     - Standalone windows and tiling remain the supported layout. Native
       docking was accepted by the local R2026b runtime. The analysis
       windows were inspected in light and dark themes. Desktop focus and
       docking portability still need an interactive check.
   * - 19–21
     - Dataset revisions, tool lifetime, bounded whole-pattern and ring
       buffers, and detector-frame caching. A background scheduler is
       deferred pending representative foreground latency measurements.
   * - 22–24
     - Current source-storage choices remain in place. Raw and HDF5 reads
       use bounded slabs where possible. Dataset nonfinite edits are
       blockwise, mapped data is read-only for that edit, and GPU ring
       projection halves weight batches on allocation failure before using
       CPU frame blocks. GPU status is exposed in Dataset Info. Python
       package-manager and CUDA installation settings are inapplicable.

Fixtures and measurements
-------------------------

``tests/parity/analysis.json`` uses JSON row-major nested arrays and explicit
real and imaginary arrays. The generator records singletons, asymmetric
rotated crops, ties, and nonfinite cases. The MATLAB tests compare masks
and axes exactly where possible. Absolute tolerance is 2e-12 for double
profile samples and complex transforms, and 2e-10 for rendered FFT values
and log-clip limits. Single-precision ring projections use looser
tolerances reflecting their accumulator order.

Run ``benchmarkParity(source, output)`` from ``tests/parity`` to compare a
checkout with the branch. Its synthetic 64 × 64 detector and 64 × 48 scan
has a 24 MiB uint16 payload and occupies 48 MiB when loaded as single.
The reference HDF5 file uses 32 × 32 × 8 × 1 chunks with deflate level 1.
The harness records first-call and warm medians separately. The first call
is after the fixture was written, so it includes MATLAB startup for the
operation with a potentially warm operating-system file cache. The process
memory snapshot is not a peak host or device measurement.

The local run used Windows MATLAB R2026b Update 3, a 16-logical-processor
host with 63.5 GiB RAM, and an NVIDIA RTX PRO 1000 laptop GPU with
approximately 8 GiB of device RAM. In the final paired synthetic run,
warm medians were 902 ms for baseline compressed HDF5 and 327 ms for
the branch. Raw was 195 ms on baseline and 223 ms on the branch. In an
earlier paired run raw was 150 ms and 134 ms, respectively, so the raw
speed difference was inconsistent. The branch measured about 0.6 ms for
a cached full pattern, 10 ms for the profile, 12 ms for the FFT, and
0.2 ms to sum retained first moments after a 22 ms cache build. Other
MATLAB work ran on the same host, so the timings do not establish
release performance. Native integer storage needs a larger dtype,
binning and peak-memory study. Validate OS-cold I/O, GPU allocation
recovery under controlled memory pressure, and foreground latency with
representative datasets before closing the corresponding release gates.

Use ``writeAnalysisExports`` to generate the interoperability case and
``check_analysis_exports.py`` to load it with NumPy and SciPy.

GUI regression and App Designer
-------------------------------

The R2026b Update 3 GUI suite covered 104 integration cases. The
footerless EMPAD v2 test initially expected the old Custom classification.
After it was updated to check both scan axes and import the data, the
corrected case passed. The combined result was 103 passes and one expected
skip for full-image ROI inversion.

App Designer opened and saved disposable copies of all four plain-text
app pairs. Synchronizing the Import callback headings and its generated
XML cleared an external-edit warning that also occurred before parity.
The Import startup callback still hides its window. All pairs matched
the source after the final save, allowing for line ending conversion.
Interactive focus, drag and docking behavior across platforms remains
a separate release check.
