function width = fitRingStep(width, radius)
% The annular ring width (pixels) made to divide the transmitted beam's radius: radius/n for the
% whole number n nearest radius/width, so a ring edge falls exactly on the beam's edge and an
% annulus can be set to alpha. Unchanged while there is no radius. As the Python version.
if radius > 0 && width > 0
    width = radius/max(1, round(radius/width));
end
end
