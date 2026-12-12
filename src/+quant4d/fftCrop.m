function crop = fftCrop(image, center, regionSize, rotation)
%FFTCROP Sample a rectangle in its own frame, with zero padding.
% Image rows are y and columns are x. The zero-based centre is [x y].
% Positive angles turn from +x towards +y. Size is [width height].
arguments
    image (:,:) double {mustBeReal, mustBeNonempty}
    center (1,2) double {mustBeFinite, mustBeReal}
    regionSize (1,2) double {mustBeFinite, mustBeReal}
    rotation (1,1) double {mustBeFinite, mustBeReal} = 0
end
extent = max(1, quant4d.internal.roundEven(abs(regionSize)));
nx = extent(1);
ny = extent(2);
if abs(mod(rotation + 180, 360) - 180) < 1e-9
    origin = floor(center - (extent-1)/2 + 0.5);
    x = origin(1) + (0:nx-1);
    y = origin(2) + (0:ny-1);
    inX = x >= 0 & x < size(image, 2);
    inY = y >= 0 & y < size(image, 1);
    crop = zeros(ny, nx);
    crop(inY, inX) = image(y(inY)+1, x(inX)+1);
else
    [u, v] = meshgrid((0:nx-1) - (nx-1)/2, (0:ny-1) - (ny-1)/2);
    theta = deg2rad(rotation);
    x = center(1) + cos(theta)*u - sin(theta)*v;
    y = center(2) + sin(theta)*u + cos(theta)*v;
    crop = quant4d.internal.sampleImage(image, x, y);
end
end
