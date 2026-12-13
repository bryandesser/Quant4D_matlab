function [kx, ky] = fftAxes(spectrum, pixelSize)
%FFTAXES Column and row frequencies of a centred transform, in cycles per unit.
arguments
    spectrum (:,:) double {mustBeNonempty}
    pixelSize (1,1) double {mustBePositive, mustBeFinite} = 1
end
[ny, nx] = size(spectrum);
kx = ((0:nx-1) - floor(nx/2))/(nx*pixelSize);
ky = ((0:ny-1) - floor(ny/2))/(ny*pixelSize);
end
