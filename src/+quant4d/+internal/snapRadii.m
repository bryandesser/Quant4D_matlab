function radii = snapRadii(radii, edges, moved)
% Inner and outer detector radii at the nearest ring edges, at least one ring apart: a detector is
% rIn <= r < rOut (quant4d.binRange), so equal radii would select nothing.
%
% Parameters:
%    radii (1x2 double) : inner and outer radius in pixels
%    edges (double) : ring edges (quant4d.internal.ringEdges)
%    moved (int) : the radius being moved, 1 inner or 2 outer (or 0, neither); it stops one
%        ring from the other
if nargin < 3
    moved = 2;
end
last = numel(edges) - 1;
k = min(max(quant4d.internal.roundEven(double(reshape(radii, 1, 2))/edges(2)), 0), last);
if k(2) <= k(1)
    if moved == 1
        k = max(k(2), 1) + [-1 0];
    else
        k = min(k(1), last-1) + [0 1];
    end
end
radii = reshape(edges(k + 1), 1, 2);
end
