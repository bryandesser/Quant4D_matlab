function cal = calibrationForRegion(cal, start_xy, binning)
%CALIBRATIONFORREGION A file's calibration, in pixels of an imported region.
%
%   cal = quant4d.calibrationForRegion(cal, start_xy, binning)
%   start_xy : first file pixel of the region, 0-based [x y]
%   binning  : detector binning of the import
%
%   Pixel i of the region covers file pixels start + i*b .. start + i*b + b - 1,
%   so a centre c becomes (c - start + 0.5)/b - 0.5.

    arguments
        cal (1,1) struct
        start_xy (1,2) double
        binning (1,1) double {mustBePositive}
    end
    b = binning;
    if ~isempty(cal.beam_xy)
        cal.beam_xy = (cal.beam_xy - start_xy + 0.5)/b - 0.5;
    end
    if cal.q_units ~= "pixels"
        cal.q_pixel_size = cal.q_pixel_size * b;
    end
    if ~isempty(cal.probe_radius_px)
        cal.probe_radius_px = cal.probe_radius_px / b;
    end
end
