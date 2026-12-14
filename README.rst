.. |zenodo-badge| image:: https://zenodo.org/badge/DOI/10.5281/zenodo.15493503.svg
  :target: https://doi.org/10.5281/zenodo.15493503
.. |matlab-badge| image:: https://github.com/bryandesser/Quant4D_matlab/actions/workflows/matlab-tests.yml/badge.svg
  :target: https://github.com/bryandesser/Quant4D_matlab/actions/workflows/matlab-tests.yml
.. |gh-badge| image:: https://github.com/bryandesser/Quant4D_matlab/actions/workflows/gh-pages.yml/badge.svg
  :target: https://github.com/bryandesser/Quant4D_matlab/actions/workflows/gh-pages.yml
.. |push-actions-badge| image:: https://github.com/bryandesser/Quant4D_matlab/actions/workflows/push_actions.yml/badge.svg
  :target: https://github.com/bryandesser/Quant4D_matlab/actions/workflows/push_actions.yml

|zenodo-badge| |matlab-badge| |gh-badge| |push-actions-badge|

.. _index:

Welcome to the Quant4D documentation
====================================

`Quant4D` is an open source graphical interface for quickly and intuitively 
opening, interacting with, and performing basic analysis of 4D-STEM data.

.. image:: ./docs/_static/screenshot.png
   :align: center
   :width: 100%
   :class: no-scaled-link

|



Documentation
=============

Quant4D documentation is available at `quant4d-matlab.readthedocs.io <https://quant4d-matlab.readthedocs.io/en/latest>`_.

.. _installation:

Installation
============

MATLAB Requirements
-------------------

`Quant4D` 3.3 requires MATLAB R2026b or later. Install the following
MATLAB toolboxes.

#. Image Processing
#. Parallel Computing

If MATLAB is already installed, check whether or not the required Toolboxes are
installed by typing in ``ver`` to the MATLAB Command Window.

If some or all of the required Toolboxes are missing, they can be installed by
first running MATLAB with administrator rights. Then, from the **Home** tab,
under the **Environment** section, click the **Add-Ons** icon. From the Add-On
Explorer, you can search for and install the required toolboxes listed above.
More info can be found on the
`MathWorks website <https://mathworks.com/help/matlab/matlab_env/get-add-ons.html>`_.

Installing Quant4D App
----------------------
.. image:: ./docs/_static/app_install.png
    :scale: 50%
    :align: right
    
The simplest way to install `Quant4D` is via the application installer file
(`Quant4D.mltbx <https://github.com/bryandesser/Quant4D_matlab/blob/master/app_installer/Quant4D.mltbx>`_).
Download and open the file, which will open MATLAB and ask to install `Quant4D`
into **My Apps** (see below). Click `Install` and then open the app from the
**Apps** tab on the MATLAB Toolstrip. The app may be buried on the list - if
so, click the drop-down arrow on the far right of the toolstrip.

Running Quant4D code directly
-----------------------------

`Quant4D` can also be run directly from the source code, which gives access to
debugging and live user interaction with the underlying experimental data for
additional functionality. Running from source needs MATLAB R2026b or newer,
because the app is saved in App Designer's plain-text format: the code is in
``Quant4D.m`` and the component layout in ``Quant4D.xml`` (keep the two files
together). To do this, first download the
`source code <https://github.com/bryandesser/Quant4D_matlab/tree/master/src>`_.
Then open MATLAB, navigate to the downloaded source code directory, and add the
directory and subdirectories to the MATLAB path by right-clicking on the parent
directory and clicking `Add to Path > Selected Folders and Subfolders`.
Alternatively, you can type ``addpath(genpath('.'))``. Once the source code
directory is on the MATLAB path, type ``Quant4D`` in the Command Window to start
the app. To work on the app, open ``Quant4D.m`` by double-clicking it in the
MATLAB file explorer tab, which opens it in the MATLAB App Designer, and press
the **Run** button in the **Designer** Tab under the **Run** section. This will
start the `Quant4D` app, whilst still allowing the user to debug, insert
breakpoints, and modify code as desired. ``Quant4D.m`` is plain text, so it can
also be read and compared in any text editor or with git.

.. image:: ./docs/_static/add_to_path.png
    :width: 382
    :height: 260
    :align: center


.. _acknowledgement:

Acknowledgement
===============

If you use the Quant4D software for your 4D-STEM related research,
please cite the software using the Zenodo DOI.

`B. D. Esser (2025). Quant4D (MATLAB), Zenodo. https://doi.org/10.5281/zenodo.15493503
<https://doi.org/10.5281/zenodo.15493503>`_.

A Python version of Quant4D, with optional GPU acceleration, is available at
`bryandesser/Quant4D <https://github.com/bryandesser/Quant4D>`_

.. image:: https://zenodo.org/badge/289643259.svg
  :target: https://doi.org/10.5281/zenodo.15493503

A peer-reviewed publication is still in progress, but will be updated here when
complete.

Please also watch the
`Quant4D_matlab repository <https://github.com/bryandesser/Quant4D_matlab>`_ on GitHub for
future updates.
