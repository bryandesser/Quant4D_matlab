function width = fitRingStep(width, radius, mradPerPx)
% The annular ring width (pixels) for one asked for, made to divide the transmitted beam's radius
% so a ring edge falls on the beam's edge and an annulus can be set to alpha exactly. With a
% calibration (mradPerPx > 0), a round step in mrad (0.1, 0.25, 0.5, ...) that divides alpha is
% preferred, the one nearest the step asked for within a factor of 2 (alpha = 10 mrad and 0.3
% asked: 0.25); otherwise radius/n for the whole number n nearest radius/width. Unchanged while
% there is no radius. As the Python annularDetectorCallbacks.fitRingStep.
arguments
    width (1,1) double
    radius (1,1) double
    mradPerPx (1,1) double = 0
end
if ~(radius > 0 && width > 0)
    return
end
if mradPerPx > 0
    roundSteps = [0.01 0.02 0.025 0.05 0.1 0.2 0.25 0.5 1 2 2.5 5 10];
    alpha = radius*mradPerPx;
    asked = width*mradPerPx;
    n = alpha./roundSteps;
    fits = roundSteps(abs(n - round(n)) < 1e-6*max(1, n) & roundSteps./asked >= 0.5 & roundSteps./asked <= 2);
    if ~isempty(fits)
        cost = abs(log(fits./asked));
        best = fits(cost == min(cost));
        width = max(best)/mradPerPx;
        return
    end
end
width = radius/max(1, round(radius/width));
end
