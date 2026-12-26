function [img, usable] = usablePixels(img)
%USABLEPIXELS  A diffraction pattern with 0 for non-finite values, and which of its pixels have data:
%   not gaps between detector modules, dead lines or the blank area outside a round detector
%   (for quant4d.fitDisk and quant4d.fitLattice, which use the whole pattern for this).
usable = isfinite(img);
img(~usable) = 0;
gaps = detectorGaps(img);
filled = img;
filled(gaps) = 1;
usable = usable & ~gaps & detectorArea(filled);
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
