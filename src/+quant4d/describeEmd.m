function txt = describeEmd(info, kV)
%DESCRIBEEMD Import-window notes about a py4DSTEM DataCube.
%
%   txt = quant4d.describeEmd(info, kV)   % info from quant4d.readEmdInfo
%
%   kV: the accelerating voltage set in the Import window (for 1/Å calibrations).

    arguments
        info (1,1) struct
        kV double = []
    end
    cal = info.calibration;
    lines = "py4DSTEM DataCube";
    if strlength(info.authoring_program) > 0
        lines = lines + " (written by " + info.authoring_program + ")";
    end
    if ~isempty(cal.beam_xy)
        line = sprintf("Beam centre (x, y) = (%.2f, %.2f) px", cal.beam_xy);
        if info.origin_spread_px > 0.01
            line = line + sprintf("; the origin moves by up to %.2f px over the scan (the mean is used)", info.origin_spread_px);
        end
        lines(end+1) = line;
    end
    u = lower(erase(strtrim(cal.q_units), " "));
    factor = quant4d.mradPerUnit(cal.q_units, kV);
    if u == "mrad" && cal.q_pixel_size > 0
        lines(end+1) = sprintf("Detector: %g mrad/px", cal.q_pixel_size);
    elseif cal.q_pixel_size > 0 && ~isnan(factor)
        at = "";
        if isnan(quant4d.mradPerUnit(cal.q_units))   % a spatial frequency: converted at kV
            at = sprintf(" at %g kV", kV);
        end
        lines(end+1) = sprintf("Detector: %g %s/px = %.4g mrad/px%s", cal.q_pixel_size, cal.q_units, cal.q_pixel_size*factor, at);
    elseif u ~= "pixels"
        lines(end+1) = sprintf("Detector: %g %s/px, not used (Quant4D calibrates in mrad; set the accelerating voltage to convert 1/Å)", ...
                               cal.q_pixel_size, cal.q_units);
    end
    if lower(strtrim(cal.r_units)) ~= "pixels"
        lines(end+1) = sprintf("Scan step: %g %s", cal.r_pixel_size, cal.r_units);
    end
    if ~isempty(info.accelerating_voltage_kV)
        lines(end+1) = sprintf("Accelerating voltage: %g kV", info.accelerating_voltage_kV);
    end
    if ~isempty(cal.probe_semiangle_mrad)
        lines(end+1) = sprintf("Convergence semi-angle: %g mrad", cal.probe_semiangle_mrad);
    end
    if ~isempty(cal.probe_radius_px)
        lines(end+1) = sprintf("Transmitted disk radius: %.2f px", cal.probe_radius_px);
    end
    if ~isempty(info.images)
        names = arrayfun(@(p) string(regexp(p, "[^/]+$", "match", "once")), info.images);
        lines(end+1) = "Images: " + strjoin(names, ", ");
    end
    if ~isempty(quant4d.usableCalibration(cal, kV))
        lines(end+1) = "The calibration is applied to the transmitted beam after import (Alignment mode).";
    end
    txt = strjoin(lines, newline);
end
