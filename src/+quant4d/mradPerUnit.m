function f = mradPerUnit(units, kV)
%MRADPERUNIT mrad per detector unit, or NaN if the unit cannot be converted.
%
%   f = quant4d.mradPerUnit(units)       % angles: mrad, rad, µrad
%   f = quant4d.mradPerUnit(units, kV)   % also spatial frequencies (1/Å, 1/nm, 1/pm)
%
%   Spatial frequencies use py4DSTEM's convention (k in 1/Å without 2*pi,
%   small angles): theta = lambda * k, so 1/Å is 1000*lambda mrad.

    arguments
        units {mustBeTextScalar}
        kV double = []
    end
    u = lower(erase(strtrim(string(units)), " "));
    angles = dictionary(["mrad" "rad" "urad" "µrad" "μrad"], [1 1000 1e-3 1e-3 1e-3]);
    if isKey(angles, u)
        f = angles(u);
        return
    end
    per_A = dictionary( ...
        ["a^-1" "å^-1" "a-1" "å-1" "1/a" "1/å" "a^{-1}" "å^{-1}" "angstrom^-1" "inverseangstrom" ...
         "1/nm" "nm^-1" "nm-1" "nm^{-1}" "1/pm" "pm^-1"], ...
        [1 1 1 1 1 1 1 1 1 1 0.1 0.1 0.1 0.1 100 100]);
    if ~isKey(per_A, u) || isempty(kV) || ~isfinite(kV) || kV <= 0
        f = NaN;
        return
    end
    f = per_A(u) * 1000 * quant4d.electronWavelength(kV);
end
