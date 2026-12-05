function c = dmCalibration(img)
%DMCALIBRATION Scan step, detector scale and voltage of a DM3/DM4 image.
%
%   c = quant4d.dmCalibration(img)   % img: one image struct returned by dmInfo
%
%   c fields ([] when the file does not give them):
%   scan      : {step, units} of DM dimension 3 (scan x) of a 4-D image
%   scan_y    : {step, units} of DM dimension 4 (scan y)
%   detector  : {scale, units} of DM dimension 1 (detector x) of a 3-D or 4-D image
%   detector_y: {scale, units} of DM dimension 2 (detector y)
%   voltage_kV: microscope accelerating voltage
%
%   DM stores dimensions fastest first: a 4-D STEM dataset is (kx, ky, rx, ry).

    c = struct("scan", [], "scan_y", [], "detector", [], "detector_y", [], "voltage_kV", []);
    dims = [];
    if isfield(img, "Dimensions")
        dims = img.Dimensions;
    end
    n = numel(dims);
    if n >= 4
        c.scan = dimension(img, 3);
        c.scan_y = dimension(img, 4);
    end
    if n >= 3
        c.detector = dimension(img, 1);
        c.detector_y = dimension(img, 2);
    end
    if isfield(img, "Voltage") && isnumeric(img.Voltage) && isscalar(img.Voltage) && img.Voltage > 0
        c.voltage_kV = double(img.Voltage) / 1000;
    end
end

function d = dimension(img, k)
    % {scale, units} of dimension k, or [] if it is not calibrated
    d = [];
    try
        cal = img.Calibrations.Dimension;
        if iscell(cal), cal = cal{k}; else, cal = cal(k); end
        scale = double(cal.Scale);
        units = textOf(cal.Units);
    catch
        return
    end
    if isscalar(scale) && isfinite(scale) && scale > 0 && strlength(units) > 0
        d = {scale, units};
    end
end

function s = textOf(v)
    if iscell(v)
        v = [v{:}];
    end
    if isnumeric(v)
        v = char(v);
    end
    s = strtrim(string(v));
    if numel(s) > 1
        s = strjoin(s, "");
    end
end
