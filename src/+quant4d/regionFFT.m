function spectrum = regionFFT(crop, opts)
%REGIONFFT Centred complex transform of a cropped image.
arguments
    crop (:,:) double {mustBeReal, mustBeNonempty}
    opts.Window (1,1) logical = true
    opts.SubtractMean (1,1) logical = true
end
finite = isfinite(crop);
if any(finite, "all")
    crop(~finite) = mean(crop(finite));
else
    crop(:) = 0;
end
window = 1;
if opts.Window
    [ny, nx] = size(crop);
    window = periodicHann(ny)' * periodicHann(nx);
end
if opts.SubtractMean
    if opts.Window && any(window, "all")
        crop = crop - sum(crop.*window, "all")/sum(window, "all");
    else
        crop = crop - mean(crop, "all");
    end
end
spectrum = fftshift(fft2(crop.*window));
end

function w = periodicHann(n)
w = 0.5 - 0.5*cos(2*pi*(0:n-1)/n);
end
