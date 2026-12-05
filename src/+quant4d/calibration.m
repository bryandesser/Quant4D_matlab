function cal = calibration(opts)
%CALIBRATION A dataset calibration in Quant4D's (x, y) convention.
%
%   cal = quant4d.calibration(Name=Value)
%
%   Fields (defaults: uncalibrated):
%   beam_xy              : transmitted-beam centre [x y] in detector pixels (0-based), or []
%   q_pixel_size, q_units: detector pixel size, e.g. 0.25 and "mrad"
%   r_pixel_size, r_units: scan step, e.g. 1 and "pixels"
%   probe_semiangle_mrad : convergence semi-angle in mrad, or []
%   probe_radius_px      : radius of the transmitted disk in detector pixels, or []
%
%   Mirrors EmdCalibration in the Python version (callbacks/io/emd.py).

    arguments
        opts.beam_xy double = []
        opts.q_pixel_size (1,1) double = 1
        opts.q_units {mustBeTextScalar} = "pixels"
        opts.r_pixel_size (1,1) double = 1
        opts.r_units {mustBeTextScalar} = "pixels"
        opts.probe_semiangle_mrad double = []
        opts.probe_radius_px double = []
    end
    cal = opts;
    cal.q_units = string(cal.q_units);
    cal.r_units = string(cal.r_units);
end
