function [shown, unit, len] = niceLength(target, units)
%NICELENGTH A round scale-bar length not above TARGET (in UNITS).
%
%   [shown, unit, len] = quant4d.niceLength(target, units)
%   shown : the number to print (1, 2 or 5 x 10^n)
%   unit  : the unit to print it in
%   len   : the bar length in UNITS
%
%   Lengths (pm, A, nm, um, mm) are relabelled in pm, nm, µm or mm so the
%   number stays between 1 and 1000; other units (mrad, px) keep theirs.

    arguments
        target (1,1) double
        units {mustBeTextScalar}
    end
    if ~(target > 0) || ~isfinite(target)
        error("Quant4D:scaleBar", "No scale bar for a target length of %g.", target)
    end
    units = string(units);
    metres = dictionary(["pm" "A" "nm" "um" "mm"], [1e-12 1e-10 1e-9 1e-6 1e-3]);
    if isKey(metres, units)
        m = target * metres(units);
        names = ["pm" "nm" "µm" "mm"];
        sizes = [1e-12 1e-9 1e-6 1e-3];
        k = find(m >= sizes, 1, "last");
        if isempty(k), k = 1; end
        shown = floor125(m / sizes(k));
        unit = names(k);
        len = shown * sizes(k) / metres(units);
        return
    end
    shown = floor125(target);
    if ismember(units, ["pixels" "px" ""])
        unit = "px";
    else
        unit = units;
    end
    len = shown;
end

function y = floor125(x)
    % The largest 1, 2 or 5 x 10^n not above x (x > 0)
    base = 10^floor(log10(x));
    for m = [5 2 1]
        if m*base <= x*(1 + 1e-9)
            y = m*base;
            return
        end
    end
    y = base;
end
