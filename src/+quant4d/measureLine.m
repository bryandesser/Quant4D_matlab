function r = measureLine(p0, p1, pixelSize, units, kV)
%MEASURELINE Length and direction of a line on an image (Python: compute.measure_line).
%
%   r = quant4d.measureLine(p0, p1, pixelSize, units, kV)
%
%   p0, p1 are the end points [x y] in pixels. r has dx, dy, length_px, angle_deg (from +x
%   towards +y, -180..180) and units; with a calibration (units other than "px") also length in
%   those units, and on a diffraction pattern in mrad with a voltage kV, d_A: the lattice spacing
%   whose reflection lies that far from the centre (d = lambda/theta).
arguments
    p0 (1,2) double
    p1 (1,2) double
    pixelSize (1,1) double = 1
    units (1,1) string = "px"
    kV double = []
end
d = p1 - p0;
r = struct("dx", d(1), "dy", d(2), "length_px", hypot(d(1), d(2)), ...
           "angle_deg", atan2d(d(2), d(1)), "units", units);
if units ~= "px"
    r.length = r.length_px * pixelSize;
    if units == "mrad" && ~isempty(kV) && kV > 0 && r.length > 0
        r.d_A = quant4d.electronWavelength(kV) / (r.length * 1e-3);
    end
end
end
