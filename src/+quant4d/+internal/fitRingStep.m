function width = fitRingStep(width, radius, mradPerPx)
% The annular ring width (pixels) for one asked for, made to divide the transmitted beam's radius
% so a ring edge falls on the beam's edge and an annulus can be set to alpha exactly. With a
% calibration (mradPerPx > 0), a round step in mrad (0.1, 0.25, 0.5, 1, 2, ...) that divides alpha
% is used, the one nearest the step asked for within a factor of 4 (feedback 2026-12-23: alpha =
% 12 mrad on 7.37 px gave 12/7 = 1.714, because alpha from the shown, rounded scale was 11.9998;
% now 2); otherwise radius/n for the whole number n nearest radius/width. Unchanged while there is
% no radius. As the Python annularDetectorCallbacks.fitRingStep.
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
    % the scale is shown to 4 decimals: alpha is off by up to radius*0.00005; alpha as entered
    if abs(alpha - round(100*alpha)/100) <= radius*5e-5 + 1e-9
        alpha = round(100*alpha)/100;
    end
    n = alpha./roundSteps;
    fits = roundSteps(abs(n - round(n)) < 1e-6*n & n >= 1 & ...
        roundSteps./asked >= 0.25 & roundSteps./asked <= 4);
    if ~isempty(fits)
        cost = abs(log(fits./asked));
        best = max(fits(cost == min(cost)));
        width = radius/round(alpha/best);      % a whole number of rings in the radius
        return
    end
end
width = radius/max(1, round(radius/width));
end
