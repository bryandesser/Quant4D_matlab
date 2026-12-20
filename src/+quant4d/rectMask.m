function mask = rectMask(shape, center, sz, rotation)
%RECTMASK Pixels of an image whose centres are inside a (turned) rectangle (Python: compute.rect_mask).
%
%   mask = quant4d.rectMask([ny nx], center, size, rotation)
%
%   Image rows are y and columns are x; center [x y] uses zero-based pixel centres, size is
%   [width height] and rotation is in degrees from +x towards +y. Along each of the rectangle's
%   axes the start edge is inside and the end edge outside, so a rectangle n pixels wide takes n
%   pixel centres.
arguments
    shape (1,2) double
    center (1,2) double
    sz (1,2) double
    rotation (1,1) double = 0
end
[x, y] = meshgrid(0:shape(2)-1, 0:shape(1)-1);
c = cosd(rotation); s = sind(rotation);
u = c*(x - center(1)) + s*(y - center(2));
v = -s*(x - center(1)) + c*(y - center(2));
w = abs(sz(1)); h = abs(sz(2));
tol = 1e-9;
mask = u >= -w/2 - tol & u < w/2 - tol & v >= -h/2 - tol & v < h/2 - tol;
end
