function fit = fitLattice(image, origin, p1, p2, radius)
%FITLATTICE Fit the two lattice vectors of a Grid to all the visible diffraction disks, for "Fit Lattice".
%   fit = quant4d.fitLattice(image, origin, p1, p2, radius) fits the lattice origin + i*a + j*b to
%   the disks of the stored pattern IMAGE (rows are y, columns are x, the first pixel is [1 1]).
%   ORIGIN (the transmitted beam) and the disks P1 and P2 at a and b are [x y] and only have to be
%   roughly right. RADIUS is the disks' radius: the transmitted beam's.
%
%   The disks next to the origin are fitted first (quant4d.fitDisk); the lattice through them says
%   where the next ones should be, and so on outwards, so a disk is never counted as its neighbour.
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
search = min(max(radius, 3), 0.4*shortest);     % around the given points: as Snap to Disk

lattice = [origin; a0; b0];
seen = zeros(0, 2);                             % the indices i, j looked at ...
centers = zeros(0, 2);                          % ... and the disk's centre there, NaN without one
order = 1;
while true
    sites = latticeSites(size(image), lattice, order);
    sites = sites(1:min(end, MAX_DISKS), :);
    new = sites(~ismember(sites, seen, "rows"), :);
    for k = 1:size(new, 1)
        disk = quant4d.fitDisk(image, [1 new(k, :)]*lattice, radius, Search=search, Usable=usable);
        if ~disk.found
            disk.center = [NaN NaN];
        end
        seen(end+1, :) = new(k, :); %#ok<AGROW>
        centers(end+1, :) = disk.center; %#ok<AGROW>
    end
    hit = ~isnan(centers(:, 1));
    ij = seen(hit, :);
    xy = centers(hit, :);
    if spans(ij)
        lattice = robustFit(ij, xy, radius);
    end
    if size(seen, 1) >= MAX_DISKS || (order > 1 && isempty(new))
        break
    end
    order = order + 1;
    search = near;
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
shift = [1 0 0; 1 1 0; 1 0 1]*(lattice - [origin; a0; b0]);     % of the origin and the two given disks
if nnz(any(ij ~= 0, 2)) < MIN_DISKS || nnz(used) < MIN_AGREE*numel(used) || ~fillsLattice(ij) || ...
        rms > max(MAX_RMS*radius, 0.75) || max(hypot(shift(:, 1), shift(:, 2))) > min(max(radius, 3), 0.4*shortest) + near
    return
end
fit.origin = lattice(1, :);
fit.a = lattice(2, :);
fit.b = lattice(3, :);
fit.disks = [ij xy];
fit.rms = rms;
fit.found = true;
end

function ij = latticeSites(shape, lattice, order)
% Lattice indices up to `order` whose place is on the pattern, nearest to the origin first.
[j, i] = ndgrid(-order:order, -order:order);
ij = [i(:) j(:)];
from = ij*lattice(2:3, :);
xy = lattice(1, :) + from;
on = all(xy >= 0.5, 2) & xy(:, 1) <= shape(2) + 0.5 & xy(:, 2) <= shape(1) + 0.5;
[~, nearest] = sort(round(hypot(from(on, 1), from(on, 2))*1e6));
ij = ij(on, :);
ij = ij(nearest, :);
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
