.. _shortcuts:

Keyboard shortcuts
------------------
These shortcuts work from every `Quant4D` window: the main window, **Settings**,
**Import**, **Save/Export** and the image windows.

**Help > Keyboard Shortcuts** (Ctrl+/, ⌘/ on macOS) lists them all in a
window with a search box; the menu shortcuts in it are read from the menus.

=================  ===========================================
Key                Action
=================  ===========================================
F1                 Open the help (**Help > Quant4D Help**)
F5                 Update the images (as the Refresh button)
Ctrl+/ (⌘/)        List the shortcuts (**Help > Keyboard Shortcuts**)
Ctrl+Z (⌘Z)        Undo (**Edit > Undo**)
Ctrl+Y (⌘Y)        Redo (**Edit > Redo**); Ctrl+Shift+Z also works
Ctrl+O (⌘O)        Open the **Import** window (**File > Import Data**)
Ctrl+S (⌘S)        Open the **Save/Export** window (**File > Save Images**)
Ctrl+Q (⌘Q)        Quit, after a confirmation (**File > Quit**)
=================  ===========================================

The **Window** menu shortcuts also work from every window. Add **Shift** to
show the mask window instead of the image (menu accelerators cannot include
Shift, so these two are key listeners).

=====================  ===========================================
Key                    Window
=====================  ===========================================
Ctrl+1                 Diffraction pattern
Ctrl+Shift+1           Diffraction mask
Ctrl+2                 Real-space image
Ctrl+Shift+2           Real-space mask
Ctrl+3                 CoM X
Ctrl+4                 CoM Y
Ctrl+5                 iCoM
Ctrl+6                 dCoM
Ctrl+7                 \|CoM\| φ
Ctrl+8                 \|CoM\|
Ctrl+9                 CoM φ
Ctrl+0                 Colorwheel
Ctrl+Home              Window > Layouts > Default
Ctrl+R                 Update all images
Ctrl+U / Ctrl+H        Show all (unhide) / hide all images
Ctrl+W                 Close the Settings, Import, Save, shortcut or tool window
=====================  ===========================================

In an image window, **Ctrl+F (⌘F)** opens or raises **FFT of Region** for the
focused image, **Ctrl+L** starts a **Line Profile** and **Ctrl+M** a **Measure** line
(as in the image's right-click menu). The **arrow keys** move the selected annotation one pixel (ten with
Shift); Shift while rotating a real-space ROI turns it in 45° steps, and a point ROI
sits on whole frames. **Delete** removes the selected annotation. Deleting a real-space
selection returns the ROI to **Full Image**. In Custom Detectors mode, Delete
also removes the selected mask when the detector table has focus.

The keys below zoom the view; drag with the mouse to pan. All windows that show
the same space follow.

=================  ===========================================
Key                Action
=================  ===========================================
Ctrl+\+ or Ctrl+=  Zoom in
Ctrl+\- or Ctrl+_  Zoom out
Home               Show the whole image
=================  ===========================================

The zoom keys need **Ctrl** (**Command** on macOS). When a line profile is
active, the same keys without Ctrl (**+**, **=**, **−**, **_**) change its
averaging width instead. Escape closes the analysis window, or uses the
existing close action in Import and Export Data.

In a line profile or FFT window the mouse wheel zooms about the cursor (a profile
along the line only) and **Home**, or a double-click, shows the whole plot.
**Delete** in a line profile, FFT, Measure or Region Statistics window closes it and
removes its line or rectangle from the image (while a number is being edited it
deletes text as usual).
