function band = bandpassFor(band, imp, n, step, units, top)
% The iCoM/dCoM bandpass limits of a session for the dataset that is open.
%
% The limits are cycles per scan width: on a scan of another size than the session's the same
% spatial frequencies are other numbers, and a filter that kept everything there keeps
% everything here (as _bandpass_here of the Python version).
%
% Parameters:
%    band (1x2 double) : the session's limits
%    imp (struct) : the "import" part of the session's dataset section
%    n (1x2 double) : scan size of the open dataset
%    step (double), units (str) : its scan step, "pixels" when not calibrated
%    top (double) : the limit that keeps everything of it
%
% Returns:
%    band (1x2 double) : limits for the open dataset
band = sort(reshape(double(band), 1, 2));
n = double(n);
old = reshape(double(quant4d.internal.getfieldOr(imp, "scan", n)), 1, []);
sampling = 1;
part = quant4d.internal.getfieldOr(imp, "scan_part", []);
if isstruct(part)
    old = reshape(double(quant4d.internal.getfieldOr(part, "size", old)), 1, []);
    sampling = double(quant4d.internal.getfieldOr(part, "sampling", 1));
end
ratio = n(1)/old(1);
oldStep = double(quant4d.internal.getfieldOr(imp, "scan_step", 0))*sampling* ...
    angstrom(quant4d.internal.getfieldOr(imp, "scan_units", "pixels"));
newStep = double(step)*angstrom(units);
if ratio ~= 1 && oldStep > 0 && newStep > 0
    ratio = ratio*newStep/oldStep;
end
% the limit that keeps everything, as versions up to 3.6 rounded it
everything = band(2) >= ceil(old(1)*hypot(floor(old(1)/2)/old(1), floor(old(2)/2)/old(2)));
band = min(band*ratio, top);
if everything
    band(2) = top;
end
end

function f = angstrom(units)
% One of these units in angstrom, 0 for "pixels"
switch char(units)
    case 'pm', f = 0.01;
    case 'A', f = 1;
    case 'nm', f = 10;
    case 'um', f = 1e4;
    otherwise, f = 0;
end
end
