function [result, cpuFallback] = projectWeights(weights, data)
% Project detector weights, retrying only GPU allocation failures.
cpuFallback = false;
try
    result = quant4d.internal.gather(weights*data);
catch failure
    if ~isa(data, "gpuArray") || ~allocationFailure(failure)
        rethrow(failure)
    end
    nWeights = size(weights, 1);
    if nWeights > 1
        midpoint = floor(nWeights/2);
        [first, useCpu1] = quant4d.internal.projectWeights(weights(1:midpoint, :), data);
        [second, useCpu2] = quant4d.internal.projectWeights(weights(midpoint+1:end, :), data);
        result = [first; second];
        cpuFallback = useCpu1 || useCpu2;
    else
        type = quant4d.internal.dataClass(data);
        frameCount = size(data, 2);
        framesPerRead = max(1, floor(16*1024^2/(size(data, 1)*quant4d.internal.byteSize(type))));
        result = zeros(1, frameCount, type);
        for firstFrame = 1:framesPerRead:frameCount
            k = firstFrame:min(firstFrame+framesPerRead-1, frameCount);
            result(k) = weights*gather(data(:, k));
        end
        cpuFallback = true;
    end
end
end

function yes = allocationFailure(failure)
id = lower(string(failure.identifier));
message = lower(string(failure.message));
yes = (contains(id, "gpu") || contains(id, "cuda")) && ...
    (contains(id, ["outofmemory", "oom", "memoryallocation"]) || ...
    contains(message, ["out of memory", "cuda_error_out_of_memory", "cudaerrormemoryallocation"]));
end
