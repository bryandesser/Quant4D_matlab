.. _rois:

ROIs
----
By default, Quant4D uses all real space probe positions to generate a
diffraction pattern; however, the user can specify a region of interest (ROI)
on any real space image to generate a local diffraction pattern. This is done
in the **Real-space ROI** panel of the main UI. 

* **Full image** - default, uses all real space probe positions.
* **Point** - used to visualize individual diffraction patterns.
* **Ellipse** - defaults to a circle
* **Rectangle** - defaults to a square
* **Draw Polygon** - prompts the user to select a real-space image for initial
  drawing. The user clicks as many vertices as desired until finally finishing
  the polygon by clicking on the initial vertex or double clicking anywhere in
  the image. 
* **From File** - loads a boolean mask from an image file; frames where the mask is
  true are used.

`Point`_, `Ellipse`_, `Rectangle`_, and `Polygon`_ ROIs generate interactive
annotations on *all* real space images, whether or not all images are
displayed. All annotations are synced across images, allowing the user to
interact with them on whichever image is most convenient.

Ellipse and Rectangle ROIs can be resized, translated, and rotated. Their aspect
ratio can be fixed by right clicking on the annotation and selecting "Fix
Aspect Ratio". The same menu has "Fix Circle" (ellipse) or "Fix Square"
(rectangle), which makes both sides equal to the longer one, keeping the
centre, and keeps them equal while the ROI is resized; select it again to
release it.

Additional vertices can be added to Polygon ROIs by right clicking on the
polygon line and selecting "Add Vertex". Vertices can be removed by right
clicking on the vertex and selecting "Delete Vertex".

The mask can be inverted with the **Invert ROI** button, which selects all frames
*outside* the drawn region instead.

If any ROI is deleted (right click, "Delete ROI"), the UI reverts to using all
probe positions. 


Editing an ROI numerically
--------------------------
The **Edit** button beside the ROI shape list opens a panel with every number
of the ROI, which can be typed instead of dragged (the ROI on the images
follows, and the other way round):

* **Point**: its position (X, Y).
* **Rectangle**: centre (X, Y), **Width**, **Height** and **Angle**.
* **Ellipse**: centre (X, Y), **Axis 1**, **Axis 2** (full lengths) and
  **Angle**.
* **Polygon**: a table of the vertices; edit a number to move one vertex.

Positions are frame numbers (the first frame is 1). Sizes are measured
between the outer edges of the frames covered, so a rectangle over frames 10
to 19 is 10 wide; a frame is inside the ROI when its centre is. The angle is
in degrees from the scan's +x axis towards +y, the same convention as the scan
rotation of CoM/DPC mode. A one-line status beside the Edit button summarises
the ROI.

Tick **Calibrated units** to show the numbers in the units of the scan step
(nm, Å, ...) instead of frames; calibrated positions start at 0 in both
versions of Quant4D. The box is greyed out until the data has a scan step; the
link beside it opens the **Scan Step** field in **Settings > Windows >
Real-space**.

.. _Point : https://mathworks.com/help/images/ref/images.roi.point.html
.. _Ellipse : https://mathworks.com/help/images/ref/images.roi.ellipse.html
.. _Rectangle : https://mathworks.com/help/images/ref/images.roi.rectangle.html
.. _Polygon : https://mathworks.com/help/images/ref/images.roi.polygon.html

.. video:: ../_static/rois.mp4
    :width: 100%
    :autoplay:
    :loop:
    :controlslist: nodownload,noremoteplayback