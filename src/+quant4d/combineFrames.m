function pattern = combineFrames(data, weights, mode)
%COMBINEFRAMES Combine selected, weighted diffraction frames.
% Columns are scan frames; detector pixels are rows.
arguments
    data (:,:) {mustBeNumeric}
    weights {mustBeNumericOrLogical}
    mode (1,1) string {mustBeMember(mode, ["mean", "sum", "median", "max", "min", "std", "sqrt", "ln", "log10"])} = "mean"
end
weights = weights(:);
if numel(weights) ~= size(data, 2)
    error("quant4d:combineFrames:WeightCount", "Each frame must have one weight.")
end
selected = find(weights ~= 0);
dataType = quant4d.internal.dataClass(data);
nPixels = size(data, 1);
pattern = zeros(nPixels, 1, dataType);
if isempty(selected) || (mode == "std" && isscalar(selected))
    return
end
% Bound the selected-frame and weighted temporaries. A single long frame
% is the minimum transfer. Whole-dataset weighted sums need no data slice.
nSelected = numel(selected);
blockFrames = max(1, floor(32*1024^2/(nPixels*quant4d.internal.byteSize(dataType))));
allSelected = nSelected == numel(weights);
unitWeights = all(weights(selected) == 1);
if mode == "max"
    if allSelected && unitWeights
        pattern = quant4d.internal.gather(max(data, [], 2, "includemissing"));
    else
        pattern(:) = -Inf;
        for blockStart = 1:blockFrames:nSelected
            part = max(readBlock(blockStart), [], 2, "includemissing");
            pattern = max(pattern, quant4d.internal.gather(part), "includemissing");
        end
    end
    return
end
if mode == "min"
    pattern(:) = Inf;
    for blockStart = 1:blockFrames:nSelected
        part = min(readBlock(blockStart), [], 2, "includemissing");
        pattern = min(pattern, quant4d.internal.gather(part), "includemissing");
    end
    return
end
if mode == "median"
    % Every selected frame is needed at once for a pixel: take the detector pixels a block of
    % rows at a time (at most 256 MiB of frames), as the Python version
    blockRows = max(1, floor(256*1024^2/(nSelected*quant4d.internal.byteSize(dataType))));
    w = cast(weights(selected).', dataType);
    for r0 = 1:blockRows:nPixels
        rows = r0:min(nPixels, r0+blockRows-1);
        part = data(rows, selected);
        if ~unitWeights
            part = part.*w;
        end
        pattern(rows) = quant4d.internal.gather(median(part, 2));
    end
    return
end
if mode == "std"
    % Two passes keep a stable sample variance even for large offsets.
    average = sumSelected()/nSelected;
    m2 = zeros(nPixels, 1);
    for blockStart = 1:blockFrames:nSelected
        deviations = double(readBlock(blockStart)) - average;
        m2 = m2 + quant4d.internal.gather(sum(deviations.^2, 2));
    end
    pattern = cast(sqrt(m2/(nSelected-1)), dataType);
    return
end
if allSelected
    pattern = quant4d.internal.gather(data*cast(weights, dataType));
elseif nSelected <= blockFrames
    pattern = quant4d.internal.gather(sum(readBlock(1), 2));
else
    pattern = cast(sumSelected(), dataType);
end
switch mode
    case "mean"
        pattern = pattern / max(sum(double(weights)), double(eps("single")));
    case "sqrt"
        pattern = sqrt(max(pattern, 0, "includemissing"));
    case "ln"
        pattern = max(log(abs(pattern)), 0, "includemissing");
    case "log10"
        pattern = max(log10(abs(pattern)), 0, "includemissing");
end

    function block = readBlock(start)
        indices = selected(start:min(start+blockFrames-1, nSelected));
        block = data(:, indices);
        if ~unitWeights
            block = block.*cast(weights(indices).', dataType);
        end
    end

    function result = sumSelected()
        result = zeros(nPixels, 1);
        for offset = 1:blockFrames:nSelected
            result = result + quant4d.internal.gather(sum(readBlock(offset), 2, "double"));
        end
    end
end
