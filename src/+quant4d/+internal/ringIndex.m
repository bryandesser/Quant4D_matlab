function [index, edges] = ringIndex(nPixels, center, step, maxRadius)
% One-based ring number for each detector pixel, in MATLAB storage order. Ring k covers
% edges(k) <= r < edges(k+1); the last ring holds r == maxRadius.
[x, y] = ndgrid((1:nPixels(1))-center(1), (1:nPixels(2))-center(2));
edges = quant4d.internal.ringEdges(step, maxRadius);
index = floor(sqrt(x(:).^2 + y(:).^2)/edges(2)) + 1;
end
