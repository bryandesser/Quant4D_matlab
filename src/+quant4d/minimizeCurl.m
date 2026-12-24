function [scanDeg, flipY, curlScore, ambiguous] = minimizeCurl(comx, comy, scanDeg, flipY)
%MINIMIZECURL Scan rotation and y flip that make a CoM field curl-free.
%
% The CoM of a thin specimen is a gradient field, so the right scan rotation and
% flip make its curl vanish. A least-squares plane (descan) is subtracted from the field
% first, and the rotation is found to 0.1 degrees.
%
% The curl cannot tell an angle from that angle plus 180 degrees, so the sign rests on an
% assumption: in a thin, atomically resolved specimen the field points towards the atoms, so
% its divergence has sharp negative peaks there and iCoM is bright at the atoms. The 180
% degrees are chosen by the skewness of the smoothed divergence; when that is within +-0.3
% the sign is ambiguous, and the angle nearer the current one is kept.
%
% Usage::
%
%     [scanDeg, flipY] = quant4d.minimizeCurl(comx, comy, scanDeg, flipY)
%     [scanDeg, flipY, curlScore, ambiguous] = quant4d.minimizeCurl(...)
%
% Parameters:
%     comx (double) : current CoM x image [rx ry], computed with the current settings
%     comy (double) : current CoM y image [rx ry]
%     scanDeg (double) : current scan rotation in degrees
%     flipY (bool) : current y flip
%
% Returns:
%     scanDeg (double) : scan rotation to use, -180 to 180 degrees
%     flipY (bool) : y flip to use
%     curlScore (double) : remaining mean absolute curl
%     ambiguous (bool) : the data do not tell scanDeg from scanDeg + 180
arguments
    comx (:,:) double
    comy (:,:) double
    scanDeg (1,1) double = 0
    flipY (1,1) logical = false
end
if all(isnan(comx(:)) | isnan(comy(:)))
    error('quant4d:minimizeCurl:nan', 'The CoM images are all NaN; try a different detector.');
end
if any(size(comx) < 3)
    error('quant4d:minimizeCurl:size', 'Need at least 3 x 3 probe positions.');
end
current = scanDeg;
scale = mean(hypot(comx(:), comy(:)), 'omitnan');
comx = quant4d.removeBackground(comx, "plane");
comy = quant4d.removeBackground(comy, "plane");
if ~(max(hypot(comx(:), comy(:))) > 1e-6*scale)         % nothing but the plane: nothing to fit
    curlScore = 0;
    ambiguous = true;
    return
end

% Candidate fields: current field rotated by phi, either as is or mirrored (cy -> -cy).
% Coarse search (1 degree) for each, then refine the better one to 0.1 degrees.
fits = [Inf 0; Inf 0];                                  % [score phi] for toggle 0, 1
for toggle = 0:1
    cy = comy*(1 - 2*toggle);
    for phi = 0:179
        c = score(comx, cy, phi);
        if c < fits(toggle + 1, 1)
            fits(toggle + 1, :) = [c phi];
        end
    end
end
% A field that fits equally well mirrored or not is symmetric (e.g. purely radial): there is
% no evidence for a flip, so the current one is kept (toggle 0), as in the Python version
toggle = double(fits(2, 1) < fits(1, 1) - 1e-9*scale);
best = [fits(toggle + 1, :) toggle];

cy = comy*(1 - 2*toggle);
for phi = best(2) + (-1:0.1:1)
    c = score(comx, cy, phi);
    if c < best(1)
        best(1:2) = [c phi];
    end
end
phi = best(2);

if toggle
    scanDeg = phi - scanDeg;   % cur*F*R(phi) == raw*F_new*R(new):  new = phi - old
    flipY = ~flipY;
else
    scanDeg = scanDeg + phi;
end

% curl cannot tell phi from phi+180 (the field just changes sign): see the help above
[fx, fy] = rotate(comx, cy, phi);
[~, d] = curlDiv(fx, fy);
s = divergenceSkewness(d);
ambiguous = abs(s) <= 0.3;
if ambiguous
    change = abs(mod(scanDeg - current + 180, 360) - 180);
    turn = change > 90;
else
    turn = s > 0;
end
scanDeg = mod(scanDeg + 180*turn + 180, 360) - 180;
curlScore = best(1);
end

function s = divergenceSkewness(d)
% Skewness of the divergence, smoothed twice with [1 2 1]/4 along both axes (the edges
% repeated), without the 3 positions at each border on an axis of 12 or more
for pass = 1:2
    d = (d([1 1:end-1], :) + 2*d + d([2:end end], :))/4;
    d = (d(:, [1 1:end-1]) + 2*d + d(:, [2:end end]))/4;
end
if size(d, 1) >= 12
    d = d(4:end-3, :);
end
if size(d, 2) >= 12
    d = d(:, 4:end-3);
end
d = d(isfinite(d));
s = 0;
if isempty(d)
    return
end
d = d - mean(d);
variance = mean(d.^2);
if variance > 0
    s = mean(d.^3)/variance^1.5;
end
end

function c = score(fx, fy, phi)
[fx, fy] = rotate(fx, fy, phi);
cu = curlDiv(fx, fy);
c = mean(abs(cu(:)), 'omitnan');
end

function [rx, ry] = rotate(fx, fy, phi)
% row vector [fx fy] * rotation_matrix(phi)
rx = fx*cosd(phi) - fy*sind(phi);
ry = fx*sind(phi) + fy*cosd(phi);
end

function [curl, div] = curlDiv(fx, fy)
% x runs along dim 1, y along dim 2; gradient() returns d/d(dim 2) first
[dfx_dy, dfx_dx] = gradient(fx);
[dfy_dy, dfy_dx] = gradient(fy);
curl = dfy_dx - dfx_dy;
div = dfx_dx + dfy_dy;
end
