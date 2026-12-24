function masks = detectorSegments(mask, center, nseg, nrung, rIn, rOut, rotationDeg)
% quant4d.segmentMasks of an annular detector made of whole rings, tiling exactly the pixels of
% its mask: a pixel at the very radius of a ring edge can round to either side of it, and DPC must
% use the same pixels as the annular and CoM detectors.
%
% Parameters:
%    mask (logical) : [kx ky] the detector (its rings)
%    center (1x2 double) : beam centre [x y] in pixels
%    nseg, nrung (int) : segments per ring, and rungs
%    rIn, rOut (double) : the detector's radii in pixels
%    rotationDeg (double) : see quant4d.segmentMasks
%
% Returns:
%    masks (logical) : one row per segment, as quant4d.segmentMasks
n = size(mask);
detector = logical(reshape(mask, 1, []));
masks = quant4d.segmentMasks(n, center, nseg, nrung, rIn, rOut, rotationDeg, false) & detector;
missed = detector & ~any(masks, 1);
if any(missed)
    tol = 1e-6*rOut;
    wider = quant4d.segmentMasks(n, center, nseg, nrung, max(rIn - tol, 0), rOut + tol, rotationDeg, false);
    masks(:, missed) = wider(:, missed);
end
end
