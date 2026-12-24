function edges = ringEdges(step, maxRadius)
% Edges of the detector rings of width `step` (pixels) that cover 0 to maxRadius; edges(end) is
% the largest outer radius, whose detector reaches the outermost ring.
edges = (0:floor(maxRadius/step)+1)*step;
end
