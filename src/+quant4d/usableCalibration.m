function out = usableCalibration(cal, kV)
%USABLECALIBRATION The parts of a file's calibration Quant4D can use, or [] if none.
%
%   out = quant4d.usableCalibration(cal, kV)
%
%   Quant4D calibrates the detector in mrad. Other angles (rad, µrad) are
%   rescaled; a pixel size in 1/Å (py4DSTEM's "A^-1") or 1/nm (DM's "1/nm")
%   is converted with the relativistic wavelength at kV; without a voltage,
%   or in other units (plain pixels), it is dropped.

    arguments
        cal (1,1) struct
        kV double = []
    end
    semi = cal.probe_semiangle_mrad;
    if isempty(semi) || ~(semi > 0)
        semi = [];
    end
    factor = NaN;
    if cal.q_pixel_size > 0
        factor = quant4d.mradPerUnit(cal.q_units, kV);
    end
    out = cal;
    if ~isnan(factor)
        q = cal.q_pixel_size * factor;
        if isempty(semi) && ~isempty(cal.probe_radius_px) && cal.probe_radius_px > 0
            semi = cal.probe_radius_px * q;          % the disk radius at the detector scale
        end
        out.q_pixel_size = q;
        out.q_units = "mrad";
    else
        out.q_pixel_size = 1;
        out.q_units = "pixels";
    end
    out.probe_semiangle_mrad = semi;
    if isempty(out.beam_xy) && out.q_units ~= "mrad" && isempty(semi) ...
            && (isempty(out.probe_radius_px) || ~(out.probe_radius_px > 0))
        out = [];
    end
end
