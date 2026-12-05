function g = scaleBarGeometry(xlim, ylim, xdir, ydir, az, axesPixels, perPixel, units, fraction)
%SCALEBARGEOMETRY Where to draw a scale bar in the bottom-right corner of an image axes.
%
%   g = quant4d.scaleBarGeometry(xlim, ylim, xdir, ydir, az, axesPixels, perPixel, units)
%   g = quant4d.scaleBarGeometry(..., fraction)    % bar about fraction of the width (0.2)
%
%   xlim, ylim  : axes limits (data pixels)
%   xdir, ydir  : "normal" or "reverse"
%   az          : view azimuth, a multiple of 90 (the app's rotation; elevation 90)
%   axesPixels  : [width height] of the axes on screen
%   perPixel    : units per data pixel (e.g. 0.25 for 0.25 mrad/px)
%   units       : "px", "mrad", "pm", "A", "nm", "um"
%
%   g fields ([] if no bar fits): rect ([x y w h], data coordinates, for
%   rectangle()), text ([x y] of the label's bottom centre), label.
%
%   With view [az 90] the screen shows data rotated by -az: screen = R(-az)*diag(sx, sy)*data,
%   sx/sy = -1 for a reversed axis.

    arguments
        xlim (1,2) double
        ylim (1,2) double
        xdir {mustBeTextScalar}
        ydir {mustBeTextScalar}
        az (1,1) double
        axesPixels (1,2) double
        perPixel (1,1) double
        units {mustBeTextScalar}
        fraction (1,1) double = 0.2
    end
    g = [];
    if ~(perPixel > 0) || any(axesPixels <= 0)
        return
    end
    lims = [xlim; ylim];
    s = [1 1];
    if string(xdir) == "reverse", s(1) = -1; end
    if string(ydir) == "reverse", s(2) = -1; end
    a = deg2rad(az);
    M = round([cos(a) sin(a); -sin(a) cos(a)]) * diag(s);
    [~, j] = max(abs(M(1, :)));            % data axis along the screen's x
    sj = sign(M(1, j));
    k = 3 - j;                             % data axis along the screen's y
    tk = sign(M(2, k));
    ext = abs(diff(lims, 1, 2)).';
    dpp = max(ext(j)/axesPixels(1), ext(k)/axesPixels(2));   % data pixels per screen pixel
    try
        [shown, unit, len] = quant4d.niceLength(fraction * axesPixels(1) * dpp * perPixel, units);
    catch
        return
    end
    L = len / perPixel;                    % bar length in data pixels
    margin = 8*dpp; height = 4*dpp; gap = 2*dpp;
    if sj > 0, right = max(lims(j, :)); else, right = min(lims(j, :)); end
    if tk > 0, bottom = min(lims(k, :)); else, bottom = max(lims(k, :)); end
    along = sort([right - sj*margin, right - sj*(margin + L)]);
    across = sort([bottom + tk*margin, bottom + tk*(margin + height)]);
    label_at = bottom + tk*(margin + height + gap);
    if j == 1
        g.rect = [along(1) across(1) diff(along) diff(across)];
        g.text = [mean(along) label_at];
    else
        g.rect = [across(1) along(1) diff(across) diff(along)];
        g.text = [label_at mean(along)];
    end
    g.label = sprintf("%g %s", shown, unit);
end
