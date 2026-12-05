function k = pickDisk(centers, radii, click)
%PICKDISK  The detected disk a double-click picks, as the Python version.
%   k = quant4d.pickDisk(centers, radii, click) returns the row of CENTERS (n x 2, [x y])
%   nearest the CLICK ([x y]) if the click is on that disk or just beside it (within 1.5
%   radii, at least 3 px), else 0: nothing detected there, so the beam centre goes to the
%   click and keeps its radius.

arguments
    centers (:,2) double
    radii (:,1) double
    click (1,2) double
end

k = 0;
if isempty(centers)
    return
end
[d, nearest] = min(hypot(centers(:,1) - click(1), centers(:,2) - click(2)));
if d <= max(1.5*radii(nearest), 3)
    k = nearest;
end
end
