function edges = ringEdges(step, maxRadius)
% Edges of the detector rings of width `step` (pixels) that cover 0 to maxRadius. edges(end) is the
% largest outer radius: a detector up to there includes the outermost pixels.
if ~(step > 0 && isfinite(step))
    step = 1;                   % no calibration yet (a convergence angle of 0)
end
edges = (0:floor(maxRadius/step)+1)*step;
end
