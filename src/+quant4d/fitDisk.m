function fit = fitDisk(image, near, radius, options)
%FITDISK Centre a circle on the diffraction disk near a point, for "Snap to Disk".
%   fit = quant4d.fitDisk(image, near, radius) fits a circle to the bright disk near the point
%   NEAR ([x y]; image rows are y, columns are x, and the first pixel is [1 1]) in the stored
%   pattern IMAGE. RADIUS is the expected radius: the transmitted beam's, which every disk
%   shares. Only the pixels around the point are used, so a disk can be orders of magnitude
%   weaker than the beam, and unevenly bright.
%
%   FIT has the fields center ([x y]), radius, score (edge contrast / pixel noise), coverage
%   (share of the visible edge that is brighter inside) and found. Without a disk, found is
%   false and the rest describes the best attempt.
%
%   Adapt=true: RADIUS is only a guess, other radii are tried too. Search: how far from NEAR
%   the centre may be (one radius, at least 3 pixels, by default).
%
%   As the Python version's callbacks/compute/disk_fit.py, step by step; tests/parity compares them.
arguments
    image (:,:) double {mustBeReal}
    near (1,2) double {mustBeReal}
    radius (1,1) double {mustBeReal}
    options.Adapt (1,1) logical = false
    options.Search (1,1) double = NaN
end

RADIUS_TOL = 0.25;
fit = fitOnce(image, near, radius, options.Search);
if ~options.Adapt
    return
end
first = fit;
best = [];
bestFactor = 1;
for factor = [1, 1/1.5, 1.5, 1/2.25, 2.25]
    guess = radius*factor;
    if factor == 1
        candidate = first;
    else
        candidate = fitOnce(image, near, guess, options.Search);
    end
    if ~candidate.found || abs(candidate.radius - guess) >= 0.98*RADIUS_TOL*guess
        continue
    end
    % the guess itself wins unless another radius is clearly better
    if isempty(best) || candidate.score > (1 + 0.5*(bestFactor == 1))*best.score
        best = candidate;
        bestFactor = factor;
    end
end
if isempty(best)
    fit = first;
    fit.found = false;
else
    fit = best;
end
end

function fit = fitOnce(img, near, radius, search)
N_ANGLES = 72;          % directions in which the edge is sampled
RADIUS_TOL = 0.25;      % the fitted radius stays within this fraction of the expected one
MIN_SCORE = 1.2;        % smallest accepted edge contrast, in units of the pixel noise
MIN_COVERAGE = 0.7;     % smallest accepted share of the visible edge that is brighter inside
MIN_HALF = 0.5;         % smallest accepted contrast of the weakest half circle, in units of the noise ...
MIN_BALANCE = 1/3;      % ... and of the whole circle's (a straight edge: up to 0.25, an uneven disk: from 0.4)
MIN_VISIBLE = 0.5;      % share of the edge that has to lie on the detector (0.05 more to be accepted)

fit = struct("center", near, "radius", radius, "score", 0, "coverage", 0, "found", false);
if ~all(isfinite(near)) || ~(radius > 0) || ~isfinite(radius)
    return
end
radius = max(radius, 1);
if isnan(search)
    search = max(radius, 3);
end
h = max(1, 0.12*radius);        % the edge is compared at radius -h and +h

% 1. the cut-out and its usable pixels
m = ceil(search + radius*(1 + RADIUS_TOL) + h + 4);
x0 = floor(near(1) + 0.5);
y0 = floor(near(2) + 0.5);
ys = max(1, y0 - m):min(size(img, 1), y0 + m);
xs = max(1, x0 - m):min(size(img, 2), x0 + m);
if min(numel(ys), numel(xs)) < 3
    return
end
usable = isfinite(img);
img(~usable) = 0;
gaps = detectorGaps(img);
filled = img;
filled(gaps) = 1;
usable = usable & ~gaps & detectorArea(filled);
cut = img(ys, xs);
good = usable(ys, xs);
if nnz(good) < 9
    return
end
cut = cut - min(0, min(cut(good)));     % e.g. dark-subtracted: only differences matter
cut(~good) = 0;

% 2. even out the noise, drop bad pixels, smooth lightly over the gaps
z = sqrt(cut);
good = goodPixels(z, good);
noise = pixelNoise(z, good);
counts = z(good & z > 0);
if noise == 0 && ~isempty(counts)       % mostly zeros (a sparse pattern): the noise of single counts
    p = numel(counts)/nnz(good);
    noise = min(counts)*sqrt(p*(1 - p));
end
g = exp(-(-3:3).^2/(2*0.7^2));
g = g/sum(g);
weight = conv2(g, g, double(good), "same");
zs = conv2(g, g, z.*good, "same")./max(weight, 1e-9);
ok = weight > 0.3;
zs(~ok) = 0;
ok = double(ok);
angles = (0:N_ANGLES-1)*2*pi/N_ANGLES;
ca = cos(angles);
sa = sin(angles);

% 3. score every pixel within reach, at several radii
pitch = max(1, radius/12);              % every pixel for a small disk, less often for a large one
reach = floor(search/pitch);
step = pitch*(-reach:reach);
[gy, gx] = ndgrid(step, step);
gx = reshape(gx.', [], 1);              % row by row, as Python: the first of equal scores wins
gy = reshape(gy.', [], 1);
inside = hypot(gx, gy) <= search;
grid = near + [gx(inside), gy(inside)];
best = -Inf;
c = near;
r = radius;
for rr = radius*linspace(1 - RADIUS_TOL, 1 + RADIUS_TOL, 7)
    [s, k] = max(score(grid, rr, h));
    if s > best
        best = s;
        c = grid(k, :);
        r = rr;
    end
end
if ~isfinite(best)
    return
end

% 4. refine: move to the best of the 26 neighbours in (x, y, radius), then halve the step
rmin = radius*(1 - RADIUS_TOL);
rmax = radius*(1 + RADIUS_TOL);
moves = [repelem([-1; 0; 1], 3), repmat([-1; 0; 1], 3, 1)];
[c, r] = refine(c, r, h, 0.5*pitch);
if h > 1.5      % a large disk: the wide comparison finds it, but is flat over several pixels; now a narrow one
    [c1, r1] = refine(c, r, 1.5, 0.5*h);
    if hypot(c1(1) - c(1), c1(2) - c(2)) <= h && abs(r1 - r) <= h      % else it was lost in the noise
        c = c1;
        r = r1;
    end
end

% 5. accept or not (on empty background the refinement drifts away, out of the search area)
d = edge(c, r, h);
seen = ~isnan(d);
fit.center = c;
fit.radius = r;
if any(seen)
    fit.coverage = mean(d(seen) > 0);
end
noise = max([noise, 1e-3*(max(z(good)) - min(z(good))), 1e-12]);
fit.score = score(c, r, h)/noise;
half = Inf;                             % the weakest half circle: beside a straight edge there is one
for start = 0:6:N_ANGLES-1              % without contrast
    part = circshift(d, -start);
    part = part(1:N_ANGLES/2);
    part = part(~isnan(part));
    if numel(part) >= N_ANGLES/4
        half = min(half, mean(part)/noise);
    end
end
% with less of the disk visible the fit is pushed against MIN_VISIBLE, off the disk
fit.found = nnz(seen) >= (MIN_VISIBLE + 0.05)*N_ANGLES && fit.score >= MIN_SCORE && ...
    fit.coverage >= MIN_COVERAGE && half >= max(MIN_HALF, MIN_BALANCE*fit.score) && ...
    hypot(c(1) - near(1), c(2) - near(2)) <= search;

    function [c, r] = refine(c, r, width, len)
        top = score(c, r, width);
        while len > 0.005
            for pass = 1:20
                old = top;
                c0 = c;
                for rr = [r, max(r - len, rmin), min(r + len, rmax)]
                    [s, k] = max(score(c0 + len*moves, rr, width));
                    if s > top + 1e-9*abs(top)
                        top = s;
                        c = c0 + len*moves(k, :);
                        r = rr;
                    end
                end
                if top <= old
                    break
                end
            end
            len = len/2;
        end
    end

    % (a nested function shares every other variable of the same name with the code above)
    function v = sample(centers, rad)
        % the smoothed pattern on circles (one row each), NaN where there is no data
        x = centers(:, 1) - xs(1) + 1 + rad*ca;
        y = centers(:, 2) - ys(1) + 1 + rad*sa;
        w = interp2(ok, x, y, "linear", 0);
        v = interp2(zs, x, y, "linear", 0)./max(w, 1e-9);
        v(w <= 0.5) = NaN;
    end

    function d = edge(centers, rad, width)
        d = sample(centers, rad - width) - sample(centers, rad + width);    % inside minus outside
    end

    function s = score(centers, rad, width)
        % mean contrast over the visible edge, its strongest quarter capped: a bright neighbour
        % or one bright arc cannot decide it
        contrast = sort(edge(centers, rad, width), 2);                          % NaN last
        count = sum(~isnan(contrast), 2);
        last = max(ceil(0.75*count), 1);
        limit = contrast(sub2ind(size(contrast), (1:size(contrast, 1)).', last));
        valid = ~isnan(contrast);
        contrast = min(contrast, limit);
        contrast(~valid) = 0;
        s = sum(contrast, 2)./max(count, 1);
        s(count < MIN_VISIBLE*N_ANGLES) = -Inf;
    end
end

function area = detectorArea(img)
% True where the pattern has data: not in a blank (zero) area that reaches the border, as around
% a round detector. The zeros of a sparse pattern are data: a blank area counts only if most of
% the pixels along its rim are above zero and as bright as those further in (around a thresholded
% disk they rise slowly), and if it is the smaller part of the pattern.
MAX_BLANK = 0.5;        % largest share of the pattern outside a round detector (inscribed: 0.21)
blank = img == 0;
area = true(size(blank));
if ~any(blank(:))
    return
end
outside = false(size(blank));
core = conv2(double(blank), ones(3), "same") > 8.5;                 % opening: without scattered zeros
labels = bwlabel(grow(core, 1), 4);
border = unique([labels(1, :).'; labels(end, :).'; labels(:, 1); labels(:, end)]);
for k = border(border > 0).'
    region = grow(labels == k, 2) & blank;                          % its corners too
    near = grow(region, 2);
    rim = near & ~region;
    inner = grow(near, 3) & ~near;
    if any(rim(:)) && any(inner(:)) && mean(~blank(rim)) > 0.7 && ...
            median(img(rim)) > 0.5*median(img(inner))
        outside = outside | region;
    end
end
if mean(outside(:)) <= MAX_BLANK
    area = ~grow(outside, 1);                                       % nor the half-covered rim
end
end

function gaps = detectorGaps(img)
% True on whole rows or columns with one value (0, -1, the largest integer, ...) between lines with
% data: dead lines and gaps between detector modules. Not the empty lines of a sparse or thresholded
% pattern, whose neighbours are mostly at that value too.
gaps = lines(img) | lines(img.').';

    function g = lines(a)
        MAX_GAP = 16;                   % widest gap between detector modules, pixels
        g = false(size(a));
        n = size(a, 1);
        constant = [min(a, [], 2) == max(a, [], 2); false];
        k = 1;
        while k <= n
            if ~constant(k)
                k = k + 1;
                continue
            end
            first = k;
            while constant(k)
                k = k + 1;
            end
            if first > 1 && k <= n && k - first <= MAX_GAP
                sides = [median(a(first-1, :)), median(a(k, :))];
                rows = first:k-1;
                g(rows(all(a(rows, 1) ~= sides, 2)), :) = true;
            end
        end
    end
end

function out = grow(mask, n)
% dilation by a (2n+1)-pixel square
out = conv2(double(mask), ones(2*n + 1), "same") > 0.5;
end

function noise = pixelNoise(z, good)
% Pixel noise from second differences, which a smooth background hardly changes.
dx = z(:, 3:end) - 2*z(:, 2:end-1) + z(:, 1:end-2);
dy = z(3:end, :) - 2*z(2:end-1, :) + z(1:end-2, :);
dx = dx(good(:, 3:end) & good(:, 2:end-1) & good(:, 1:end-2));
dy = dy(good(3:end, :) & good(2:end-1, :) & good(1:end-2, :));
d = [dx(:); dy(:)];                     % (a single row, indexed, stays a row)
noise = 0;
if ~isempty(d)
    noise = 1.4826*median(abs(d - median(d)))/sqrt(6);
end
end

function good = goodPixels(z, good)
% Without isolated outliers: far below the third-lowest, or above the third-highest, neighbour.
[ny, nx] = size(z);
rows = [1, 1:ny, ny];                   % the border pixels repeat
cols = [1, 1:nx, nx];
lo = z;
lo(~good) = Inf;
hi = z;
hi(~good) = -Inf;
lo = lo(rows, cols);
hi = hi(rows, cols);
low = zeros(ny, nx, 8);
high = low;
k = 0;
for i = 0:2
    for j = 0:2
        if i ~= 1 || j ~= 1
            k = k + 1;
            low(:, :, k) = lo((1:ny) + i, (1:nx) + j);
            high(:, :, k) = hi((1:ny) + i, (1:nx) + j);
        end
    end
end
low = sort(low, 3);
high = sort(high, 3);
margin = max(6*pixelNoise(z, good), 0.05*(max(z(good)) - min(z(good))));
good = good & ~(z < low(:, :, 3) - margin) & ~(z > high(:, :, 6) + margin);
end
