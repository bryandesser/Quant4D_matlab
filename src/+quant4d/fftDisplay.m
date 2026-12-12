function [rendered, kx, ky, values, limits, amplitude] = fftDisplay(spectrum, opts)
%FFTDISPLAY Render the magnitude or magnitude-shaded phase of a complex FFT.
arguments
    spectrum (:,:) double {mustBeNonempty}
    opts.Mode (1,1) string {mustBeMember(opts.Mode, ["Magnitude", "Phase"])} = "Magnitude"
    opts.Log (1,1) logical = true
    opts.Clip (1,2) double {mustBeInRange(opts.Clip, 0, 100)} = [1 99]
    opts.Bin (1,1) double {mustBePositive, mustBeInteger} = 1
    opts.Binning (1,1) string {mustBeMember(opts.Binning, ["mean", "max"])} = "mean"
    opts.PixelSize (1,1) double {mustBePositive, mustBeFinite} = 1
end
n = opts.Bin;
[ny, nx] = size(spectrum);
nyBins = floor(ny/n);
nxBins = floor(nx/n);
if nyBins == 0 || nxBins == 0
    error("quant4d:fftDisplay:BinTooLarge", "Binning exceeds the FFT dimensions.")
end
[kx, ky] = quant4d.fftAxes(spectrum, opts.PixelSize);
kx = mean(reshape(kx(1:n*nxBins), n, nxBins), 1);
ky = mean(reshape(ky(1:n*nyBins), n, nyBins), 1);
blocks = reshape(spectrum(1:n*nyBins, 1:n*nxBins), n, nyBins, n, nxBins);
if opts.Binning == "max"
    amplitude = max(abs(blocks), [], [1 3]);
else
    amplitude = mean(abs(blocks), [1 3]);
end
amplitude = reshape(amplitude, nyBins, nxBins);
values = amplitude;
if opts.Log
    values = log10(values + 1e-6*max(values, [], "all") + 1e-300);
end
% Map the inclusive ranks used by NumPy onto MATLAB's default midpoint
% percentiles. The midpoint method is also available in older releases.
sampleCount = max(nnz(~isnan(values)), 1);
percentiles = 50/sampleCount + sort(opts.Clip)*((sampleCount - 1)/sampleCount);
limits = prctile(values(:), percentiles);
if limits(2) > limits(1)
    rendered = min(max((values - limits(1))/diff(limits), 0), 1);
else
    rendered = zeros(size(values));
end
if opts.Mode == "Phase"
    phase = angle(reshape(mean(blocks, [1 3]), nyBins, nxBins));
    hue = mod((phase + pi)/(2*pi), 1);
    rendered = hsv2rgb(cat(3, hue, ones(size(hue)), rendered));
end
end
