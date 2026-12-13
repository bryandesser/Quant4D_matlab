function [distance, values] = lineProfile(image, start, finish, width)
%LINEPROFILE Mean of equally spaced parallel lines through a numerical image.
% Image rows are y and columns are x. Endpoints use zero-based pixel centres.
arguments
    image (:,:) double {mustBeReal, mustBeNonempty}
    start (1,2) double {mustBeFinite, mustBeReal}
    finish (1,2) double {mustBeFinite, mustBeReal}
    width (1,1) double {mustBeFinite, mustBeReal} = 1
end
delta = finish - start;
lengthPx = hypot(delta(1), delta(2));
n = max(1, quant4d.internal.roundEven(lengthPx));
w = max(1, quant4d.internal.roundEven(width));
segments = (0:n-1) + 0.5;
distance = segments * lengthPx / n;
t = segments / n;
normal = [0 1];
if lengthPx > 0
    normal = [-delta(2), delta(1)] / lengthPx;
end
alongX = start(1) + t*delta(1);
alongY = start(2) + t*delta(2);
% Samples whose offsets lie outside the padded image are valid zeros.
[ny, nx] = size(image);
corners = [-1 -1; nx -1; nx ny; -1 ny];
projection = (corners-start)*normal.';
halfWidth = (w-1)/2;
% Keep one guard line at either end for floating-point geometry.
firstOffset = max(0, floor(min(projection)+halfWidth)-1);
lastOffset = min(w-1, ceil(max(projection)+halfWidth)+1);
candidateCount = max(0, lastOffset-firstOffset+1);
valueSum = zeros(1, n);
validCount = ones(1, n)*(w-candidateCount);
widthPerBlock = max(1, floor(2^18/n));
for first = firstOffset:widthPerBlock:lastOffset
    offsets = (first:min(first+widthPerBlock-1, lastOffset))' - halfWidth;
    x = alongX + offsets*normal(1);
    y = alongY + offsets*normal(2);
    samples = quant4d.internal.sampleImage(image, x, y);
    valueSum = valueSum + sum(samples, 1, "omitnan");
    validCount = validCount + sum(~isnan(samples), 1);
end
values = valueSum./validCount;
end
