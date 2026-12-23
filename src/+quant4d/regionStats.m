function s = regionStats(image, mask)
%REGIONSTATS Pixel count, sum, mean, std (N-1), median, min and max of an image in a mask
%   (Python: compute.region_stats). Non-finite pixels are left out; an empty region gives a
%   count of 0 and NaN for the rest.
arguments
    image {mustBeNumeric}
    mask logical
end
values = double(image(mask));
values = values(isfinite(values));
n = numel(values);
if n == 0
    s = struct("pixels", 0, "sum", NaN, "mean", NaN, "std", NaN, "median", NaN, "min", NaN, "max", NaN);
    return
end
sd = 0;
if n > 1
    sd = std(values);
end
s = struct("pixels", n, "sum", sum(values), "mean", mean(values), "std", sd, ...
           "median", median(values), "min", min(values), "max", max(values));
end
