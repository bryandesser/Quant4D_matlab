.. _annular_round:

.. |radius_link| image:: ../../src/icons/link.svg
    :height: 2ex

Annular detectors
-----------------
The most basic and intuitive detector format, this mode provides the user with a
pair of circular annotations on the diffraction pattern, which are linked to
slider bars and numerical inputs in the main UI. These can be used to form
circular or annular detectors centered on the transmitted beam. The width of the
detector can be fixed by enabling the |radius_link| icon between the two slider
bars. This allows the user to change the inner and outer angles simultaneously.

A pixel is counted when the distance *r* of its center from the beam center is
*Ri* ≤ *r* < *Ro*: the detector ends at the circles drawn. Two detectors that share a
radius, such as 0 to α and α to 3α, therefore share no pixels. CoM and DPC use the
same pixels. The radii are whole **Annular Integration Steps** (below) and at least one
step apart.

.. note::
   Versions 3.3 to 3.7 (and 2.1) also counted one step beyond the outer circle for the
   annular and CoM images. To reproduce such an image, make *Ro* one step larger.

When the user first switches to this mode from the **Alignment** mode, a
pre-calculation step is performed to improve display speeds upon interaction.
Here we calculate a range of images with a given annular step size, defined by
the **Annular Integration Step** field at the bottom of the panel in the main UI. 
This way, when the user changes the detector range, the images can be directly 
plotted, rather than calculated from the entire dataset. The initial value for 
**Annular Integration Step** is set to one pixel step in diffraction space, or a
maximum of 250 steps. This balances reasonably fine control of detector geometry
and computational efficiency; however, the user can directly change this step
size for finer/coarser control, at which point the pre-calculation is repeated
with the new step size. The step is fitted so a whole number of steps reaches
the transmitted beam's edge, so an annulus can be set to α exactly; when a round
step (0.1, 0.2, 0.25, 0.5, 1, 2 mrad, ...) divides α and is within a factor of four
of the step asked for, the nearest one is used (α = 10 mrad: 0.3 becomes 0.25;
α = 12 mrad on a 7.4 px beam: 2 mrad). Only when none fits is the step α/n.

.. video:: ../_static/annular_round.mp4
    :width: 100%
    :autoplay:
    :loop:
    :controlslist: nodownload,noremoteplayback