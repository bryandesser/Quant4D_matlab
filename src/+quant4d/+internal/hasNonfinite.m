function invalid = hasNonfinite(data)
% Keep the temporary validity mask bounded, including for GPU inputs.
step = 2^20;
invalid = false;
for first = 1:step:numel(data)
    last = min(first+step-1, numel(data));
    if quant4d.internal.gather(any(~isfinite(data(first:last))))
        invalid = true;
        return
    end
end
end
