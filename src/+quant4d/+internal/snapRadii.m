function radii = snapRadii(radii, edges, thumb)
% Inner and outer detector radii on ring edges, with at least one ring between them: a detector
% sums the rings from the inner up to, not including, the ring starting at the outer radius
% (see quant4d.binRange).
%
% Parameters:
%    radii (1x2 double) : inner and outer radius in pixels
%    edges (double) : ring edges (quant4d.internal.ringEdges)
%    thumb (int) : the radius being moved, 1 inner or 2 outer; the other one stays. Default 2
if nargin < 3
    thumb = 2;
end
n = numel(edges) - 1;
k = quant4d.internal.roundEven(double(radii)/edges(2));
k = min(max(k, 0), n);
if k(2) <= k(1)
    if thumb == 1
        k(1) = k(2) - 1;
    else
        k(2) = k(1) + 1;
    end
    if k(1) < 0
        k = [0 1];
    elseif k(2) > n
        k = [n-1 n];
    end
end
radii = reshape(edges(k + 1), 1, 2);
end
