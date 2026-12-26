function fit = fitLattice(image, origin, p1, p2, radius)
%FITLATTICE Fit the two lattice vectors of a Grid to all the visible diffraction disks, for "Fit Lattice".
%   fit = quant4d.fitLattice(image, origin, p1, p2, radius) fits the lattice origin + i*a + j*b to
%   the disks of the stored pattern IMAGE (rows are y, columns are x, the first pixel is [1 1]).
%   ORIGIN (the transmitted beam) and the disks P1 and P2 at a and b are [x y] and only have to be
%   roughly right. RADIUS is the disks' radius: the transmitted beam's.
%
%   The disks at the three given points are fitted first (quant4d.fitDisk); the lattice through them
%   says where the next ones should be, and so on outwards, so a disk is never counted as its neighbour.
%   Weak disks are looked for only where one is expected, those that do not fit in with the others
%   are left out, and disks that are absent do no harm.
%
%   FIT has the fields origin, a, b ([x y]), disks (one row [i j x y] for each disk used), looked
%   (number of places looked at), rms (scatter of the disks about the lattice, pixels) and found.
%   Without a lattice, found is false and origin, a and b are those given.
%
%   As the Python version's callbacks/compute/lattice_fit.py; tests/parity compares them.
arguments
    image (:,:) double {mustBeReal}
    origin (1,2) double {mustBeReal}
    p1 (1,2) double {mustBeReal}
    p2 (1,2) double {mustBeReal}
    radius (1,1) double {mustBeReal}
end

MAX_DISKS = 200;        % disks looked for, nearest first
MIN_DISKS = 4;          % smallest number of disks (without the transmitted beam) for a lattice
MIN_AGREE = 0.7;        % smallest share of the disks found that has to lie on the lattice
MAX_RMS = 0.2;          % largest accepted scatter of the disks about the lattice, in radii (at least 0.75 px)
MANY = 12;              % with fewer disks than this only half of it: chance finds on a diffuse ring scatter more
MAX_SPREAD = 0.04;      % largest accepted spread of the disks' radii, in radii (at least 0.3 px): disks share
                        % one radius (to 0.02, weak ones), chance finds do not (from 0.04, mostly 0.1)
REACH = 0.5;            % how far a disk may be from its predicted place, in radii (at least 2 px)

a0 = p1 - origin;
b0 = p2 - origin;
fit = struct("origin", origin, "a", a0, "b", b0, "disks", zeros(0, 4), "looked", 0, "rms", 0, "found", false);
if ~all(isfinite([origin a0 b0 radius])) || radius <= 0
    return
end
% the distance between neighbours; closer than a radius (or on one line) is no lattice of these disks
shortest = min([norm(a0), norm(b0), norm(a0 + b0), norm(a0 - b0)]);
if shortest < max(radius, 2) || abs(a0(1)*b0(2) - a0(2)*b0(1)) < 0.2*norm(a0)*norm(b0)
    return
end
[image, usable] = quant4d.internal.usablePixels(image);
near = min(max(REACH*radius, 2), 0.4*shortest);
first = min(max(radius, 3), 0.5*shortest);      % around the given points: as Snap to Disk

% the given points themselves
seen = [0 0; 1 0; 0 1];                         % the indices i, j looked at ...
places = [origin; origin + a0; origin + b0];    % ... where they were expected ...
found = NaN(3, 3);                              % ... and the disk there: x, y, radius, NaN without one
for k = 1:3
    found(k, :) = lookFor(places(k, :), first);
end
spanned = ~any(isnan(found(:)));
points = places;
hit = ~isnan(found(:, 1));
points(hit, :) = found(hit, 1:2);
lattice = [points(1, :); points(2, :) - points(1, :); points(3, :) - points(1, :)];
% the places around them, further out each time; a missed one again once its place has changed
for order = 1:50
    [sites, xy] = latticeSites(size(image), lattice, order);
    [again, row] = ismember(sites, seen, "rows");
    looked = 0;
    for k = 1:min(size(sites, 1), MAX_DISKS)
        n = row(k);
        if again(k) && (~isnan(found(n, 1)) || hypot(xy(k, 1) - places(n, 1), xy(k, 2) - places(n, 2)) <= near/2)
            continue
        elseif ~again(k)
            n = size(seen, 1) + 1;
        end
        if spanned
            disk = lookFor(xy(k, :), near);
        else
            disk = lookFor(xy(k, :), 0.8*first);
        end
        seen(n, :) = sites(k, :);
        places(n, :) = xy(k, :);
        found(n, :) = disk;
        looked = looked + 1;
    end
    hit = ~isnan(found(:, 1));
    ij = seen(hit, :);
    xy = found(hit, 1:2);
    radii = found(hit, 3);
    spanned = spans(ij);
    if spanned
        lattice = robustFit(ij, xy, radius);
    end
    if order > 1 && looked == 0
        break
    end
end
fit.looked = size(seen, 1);
if ~spans(ij)
    return
end
[lattice, used] = robustFit(ij, xy, radius);
ij = ij(used, :);
xy = xy(used, :);
off = xy - [ones(size(ij, 1), 1) ij]*lattice;
rms = sqrt(mean(sum(off.^2, 2)));
n = size(ij, 1);
scatter_xy = rms*sqrt(n/max(n - 3, 1));         % three disks fit any lattice
spread = std(radii(used), 1);
limit = MAX_RMS;
if n < MANY
    limit = MAX_RMS/2;
end
shift = [1 0 0; 1 1 0; 1 0 1]*(lattice - [origin; a0; b0]);     % of the origin and the two given disks
if nnz(any(ij ~= 0, 2)) < MIN_DISKS || n < MIN_AGREE*numel(used) || ~fillsLattice(ij) || ...
        scatter_xy > max(limit*radius, 0.75) || spread > max(MAX_SPREAD*radius, 0.3) || ...
        max(hypot(shift(:, 1), shift(:, 2))) > 1.25*max(radius, 3)
    return
end
fit.origin = lattice(1, :);
fit.a = lattice(2, :);
fit.b = lattice(3, :);
fit.disks = [ij xy];
fit.rms = rms;
fit.found = true;

    function out = lookFor(place, reach)
        % the disk within `reach` of a place: [x y radius], NaN without one
        one = quant4d.fitDisk(image, place, radius, Search=reach, Usable=usable);
        out = NaN(1, 3);
        if one.found
            out = [one.center one.radius];
        end
    end
end

function [ij, xy] = latticeSites(shape, lattice, order)
% Lattice indices up to `order` whose place is on the pattern, with that place; nearest to the origin first.
[j, i] = ndgrid(-order:order, -order:order);
ij = [i(:) j(:)];
from = ij*lattice(2:3, :);
xy = lattice(1, :) + from;
on = all(xy >= 0.5, 2) & xy(:, 1) <= shape(2) + 0.5 & xy(:, 2) <= shape(1) + 0.5;
[~, nearest] = sort(round(hypot(from(on, 1), from(on, 2))*1e6));
ij = ij(on, :);
ij = ij(nearest, :);
xy = xy(on, :);
xy = xy(nearest, :);
end

function areas = cellAreas(ij)
% The areas, in unit cells, spanned by every pair of disks as seen from the first one.
d = ij - ij(1, :);
areas = abs(d(:, 1)*d(:, 2).' - d(:, 2)*d(:, 1).');
end

function tf = spans(ij)
% Whether the disks fix the origin and both vectors: at least three, not on one line.
tf = size(ij, 1) > 2 && any(cellAreas(ij) > 0, "all");
end

function tf = fillsLattice(ij)
% Whether the disks need every site of the lattice: not only, say, every second or third one, as
% when the vectors are a fraction of the true ones.
common = 0;
for area = reshape(unique(cellAreas(ij)), 1, [])
    common = gcd(common, area);
end
tf = common == 1;
end

function [lattice, used] = robustFit(ij, xy, radius)
% Least squares ([origin; a; b]) without the disks that do not fit in with the others.
m = [ones(size(ij, 1), 1) ij];
used = true(size(ij, 1), 1);
lattice = m\xy;
for pass = 1:20
    off = xy - m*lattice;
    off = hypot(off(:, 1), off(:, 2));
    keep = off <= max([3*1.4826*median(off(used)), 0.1*radius, 0.5]);
    if ~spans(ij(keep, :)) || isequal(keep, used)
        break
    end
    used = keep;
    lattice = m(used, :)\xy(used, :);
end
end
