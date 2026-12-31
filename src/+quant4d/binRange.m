function k = binRange(edges, rIn, rOut)
%BINRANGE Rings of the detector rIn <= r < rOut.
%
% The radii are taken at the nearest ring edges (the app keeps them there), and the
% rings between those edges are selected: the ring that starts at rOut is outside, so
% the detector ends at the drawn outer circle, and the detectors [0, a] and [a, max]
% share no ring. At least one ring is selected, also when rIn equals rOut.
%
% Usage::
%
%     k = quant4d.binRange(edges, rIn, rOut)
%
% Parameters:
%     edges (double) : ring edges from quant4d.radialBins
%     rIn (double) : inner radius in pixels
%     rOut (double) : outer radius in pixels
%
% Returns:
%     k (int) : indices of the selected rings
arguments
    edges (1,:) double
    rIn (1,1) double
    rOut (1,1) double
end
n = numel(edges) - 1;
first = quant4d.internal.roundEven(rIn/edges(2)) + 1;
last = quant4d.internal.roundEven(rOut/edges(2));
first = min(max(first, 1), n);
last = min(max(last, first), n);
k = first:last;
end
