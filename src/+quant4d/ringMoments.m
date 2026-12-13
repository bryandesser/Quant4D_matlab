function [moments, cpuFallback] = ringMoments(data, ring, nRings, nPixels, center, opts)
%RINGMOMENTS Zeroth and optional first moments of each detector ring.
% Each field holds frames by rings. First moments remain in detector coordinates.
arguments
    data (:,:) {mustBeNumeric}
    ring (:,1) double {mustBePositive, mustBeInteger}
    nRings (1,1) double {mustBePositive, mustBeInteger}
    nPixels (1,2) double {mustBePositive, mustBeInteger}
    center (1,2) double
    opts.FirstMoments (1,1) logical = true
    opts.WorkBytes (1,1) double {mustBePositive} = 32*1024^2
end
if numel(ring) ~= size(data, 1) || numel(ring) ~= prod(nPixels)
    error("quant4d:ringMoments:DetectorSize", "The ring layout must describe the detector pixels.")
end
type = quant4d.internal.dataClass(data);
nFrames = size(data, 2);
moments = struct("intensity", zeros(nFrames, nRings, type));
nFields = 1;
if opts.FirstMoments
    [x, y] = ndgrid((1:nPixels(1))-center(1), (1:nPixels(2))-center(2));
    coords = cast([x(:).'; y(:).'], type);
    moments.x = zeros(nFrames, nRings, type);
    moments.y = zeros(nFrames, nRings, type);
    nFields = 3;
end
bytesPerWeight = quant4d.internal.byteSize(type);
step = max(1, floor(opts.WorkBytes/(bytesPerWeight*nFields*(numel(ring)+nFrames))));
cpuFallback = false;
for first = 1:step:nRings
    rings = first:min(first+step-1, nRings);
    count = numel(rings);
    baseWeight = cast(ring.' == rings.', type);
    if opts.FirstMoments
        weight = [baseWeight; baseWeight.*coords(1,:); baseWeight.*coords(2,:)];
    else
        weight = baseWeight;
    end
    [block, usedCpu] = quant4d.internal.projectWeights(weight, data);
    moments.intensity(:, rings) = block(1:count, :).';
    if opts.FirstMoments
        moments.x(:, rings) = block(count+1:2*count, :).';
        moments.y(:, rings) = block(2*count+1:end, :).';
    end
    cpuFallback = cpuFallback || usedCpu;
end
end
