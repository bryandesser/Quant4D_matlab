function [icom, dcom] = integrateCoM(comx, comy, band, opts)
%INTEGRATECOM Integrated (iCoM/iDPC) and differentiated (dCoM/dDPC) images of a CoM field.
%
% Lazic et al., Ultramicroscopy 160 (2016) 265, doi:10.1016/j.ultramic.2015.10.011.
% Replaces the app's inline calculation, which put the zero frequency at n/2+0.5,
% used un-normalised frequencies (so non-square scans were integrated
% anisotropically) and took its band-pass limits from the diffraction pattern.
%
% The Fourier integration sees the scan as one period of an endless pattern. A scan is
% seldom periodic, so by default the field is first continued by mirror images at the scan's
% edges (x component odd along x and even along y, y component the other way round: the
% gradient of the mirrored image), and the scan's own part of the result is returned.
%
% Usage::
%
%     [icom, dcom] = quant4d.integrateCoM(comx, comy)
%     [icom, dcom] = quant4d.integrateCoM(comx, comy, quant4d.periodsToBand([2 200]))
%     icom = quant4d.integrateCoM(comx, comy, Background="plane")
%     icom = quant4d.integrateCoM(comx, comy, Boundary="periodic")
%
% Parameters:
%     comx (double) : CoM x component [rx ry]
%     comy (double) : CoM y component [rx ry]
%     band ([double double]) : band-pass on the spatial frequency in cycles per
%         pixel, 0 to sqrt(2)/2; default [0 Inf], no filter
%     Background (str) : "none" (default), "mean" or "plane", subtracted from comx and comy
%         for icom only (see quant4d.removeBackground)
%     Boundary (str) : "mirror" (default), or "periodic" for a scan of whole unit cells
%
% Returns:
%     icom (double) : integrated CoM [rx ry], zero mean
%     dcom (double) : divergence of the CoM field [rx ry] by the Fourier derivative of the
%         scan taken as periodic, zero mean (as the Python compute.fourier_divergence).
%         It is the laplacian of icom only for Boundary="periodic". Empty if either scan
%         axis has fewer than two samples.
arguments
    comx (:,:) {mustBeNumeric}
    comy (:,:) {mustBeNumeric, mustBeEqualSize(comx, comy)}
    band (1,2) double = [0 Inf]
    opts.Background (1,1) string {mustBeMember(opts.Background, ["plane" "mean" "none"])} = "none"
    opts.Boundary (1,1) string {mustBeMember(opts.Boundary, ["mirror" "periodic"])} = "mirror"
end

[nx, ny] = size(comx);
fx = quant4d.removeBackground(double(comx), opts.Background);
fy = quant4d.removeBackground(double(comy), opts.Background);
if opts.Boundary == "mirror"
    fx = [fx, fliplr(fx)];            % even along y
    fx = [fx; -flipud(fx)];           % odd along x
    fy = [fy, -fliplr(fy)];           % odd along y
    fy = [fy; flipud(fy)];            % even along x
end
[KX, KY, pass] = frequencies(size(fx), band);
k2 = KX.^2 + KY.^2;
k2(1, 1) = 1;                         % DC carries no gradient information
F = (KX.*fft2(fx) + KY.*fft2(fy)) ./ (2i*pi*k2);
F(1, 1) = 0;
icom = bandFilter(real(ifft2(F)), pass);
if opts.Boundary == "mirror"
    icom = icom(1:nx, 1:ny);
    icom = icom - mean(icom(:));
end

dcom = [];
if nargout > 1 && nx >= 2 && ny >= 2
    [KX, KY, pass] = frequencies([nx ny], band);
    dcom = real(ifft2(2i*pi*(KX.*fft2(double(comx)) + KY.*fft2(double(comy)))));
    dcom = bandFilter(dcom, pass);
end
end

function [KX, KY, pass] = frequencies(n, band)
% Spatial frequencies in cycles/pixel, k = 0 at index 1, and those inside the band
kx = ifftshift((0:n(1) - 1) - floor(n(1)/2)).' / n(1);
ky = ifftshift((0:n(2) - 1) - floor(n(2)/2)) / n(2);
[KX, KY] = ndgrid(kx, ky);
radius = sqrt(KX.^2 + KY.^2);
pass = radius >= band(1) & radius <= band(2);
end

function image = bandFilter(image, pass)
if ~all(pass(:))
    image = real(ifft2(fft2(image).*pass));
end
end

function mustBeEqualSize(a, b)
if ~isequal(size(a), size(b))
    error("quant4d:integrateCoM:size", "comx and comy must be the same size.");
end
end
