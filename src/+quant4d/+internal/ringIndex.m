function [index, edges] = ringIndex(nPixels, center, step, maxRadius)
% One-based ring number for each detector pixel, in MATLAB storage order.
[x, y] = ndgrid((1:nPixels(1))-center(1), (1:nPixels(2))-center(2));
index = floor(sqrt(x(:).^2 + y(:).^2)/step) + 1;
edges = quant4d.internal.ringEdges(step, maxRadius);
end
