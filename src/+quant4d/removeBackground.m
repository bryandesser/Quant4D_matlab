function out = removeBackground(field, background)
%REMOVEBACKGROUND CoM component without the slow change that descan adds over the scan.
%
% The beam centre drifts over the detector as the probe is scanned (descan), which adds a
% nearly linear ramp to CoM X and Y. The integration turns that ramp into a large curved
% background, so quant4d.integrateCoM and quant4d.minimizeCurl can subtract it first.
%
% Usage::
%
%     out = quant4d.removeBackground(field, "plane")
%
% Parameters:
%     field (double) : CoM x or y component [rx ry]
%     background (str) : "plane" (least-squares plane), "mean" or "none". Only finite
%         positions are used. The slope along an axis with fewer than 3 positions is
%         not fitted.
%
% Returns:
%     out (double) : field minus the background, the same size
arguments
    field (:,:) double
    background (1,1) string {mustBeMember(background, ["plane" "mean" "none"])} = "plane"
end
out = field;
values = field(:);
valid = isfinite(values);
if background == "none" || ~any(valid)
    return
end
[nx, ny] = size(field);
[x, y] = ndgrid((0:nx-1) - (nx-1)/2, (0:ny-1) - (ny-1)/2);
A = ones(nx*ny, 1);
if background == "plane"
    if nx >= 3
        A = [A, x(:)/nx];
    end
    if ny >= 3
        A = [A, y(:)/ny];
    end
end
B = A(valid, :);
coefficients = pinv(B.'*B)*(B.'*values(valid));     % pinv: also when the finite positions lie on a line
out = field - reshape(A*coefficients, nx, ny);
end
