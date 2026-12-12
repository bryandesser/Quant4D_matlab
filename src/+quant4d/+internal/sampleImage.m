function values = sampleImage(image, x, y)
% Sample zero-based pixel centres on a one-pixel zero-padded image.
[ny, nx] = size(image);
padded = zeros(ny + 2, nx + 2);
padded(2:end-1, 2:end-1) = image;
inside = x >= -1 & x <= nx & y >= -1 & y <= ny;
values = zeros(size(x));
x = x(inside) + 2;
y = y(inside) + 2;
x0 = floor(x);
y0 = floor(y);
x1 = x0 + 1;
y1 = y0 + 1;
% SciPy reflects the interpolation stencil at the last padded centre.
x1(x0 == nx + 2) = nx + 1;
y1(y0 == ny + 2) = ny + 1;
dx = x - x0;
dy = y - y0;
i00 = sub2ind(size(padded), y0, x0);
i10 = sub2ind(size(padded), y0, x1);
i01 = sub2ind(size(padded), y1, x0);
i11 = sub2ind(size(padded), y1, x1);
samples = (1-dy).*((1-dx).*padded(i00) + dx.*padded(i10)) + ...
           dy.*((1-dx).*padded(i01) + dx.*padded(i11));
values(inside) = samples;
end
