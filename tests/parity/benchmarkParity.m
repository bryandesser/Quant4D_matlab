function results = benchmarkParity(source, output)
%BENCHMARKPARITY Repeatable cold/warm reader and reduction checks.
% Supply an absolute source directory containing the +quant4d package.
arguments
    source (1,1) string
    output (1,1) string
end
addpath(source, "-begin")
cleanup = onCleanup(@() rmpath(source)); %#ok<NASGU>
folder = fileparts(output);
if ~isfolder(folder)
    mkdir(folder)
end
[~, label] = fileparts(output);
raw = fullfile(folder, label + ".raw");
h5 = fullfile(folder, label + ".h5");

rng(8)
dims = [64 64 64 48];
data = reshape(uint16(randi([0 8191], dims)), dims);
fid = fopen(raw, "w", "ieee-le");
fwrite(fid, data, "uint16");
fclose(fid);
% Use a non-full pattern chunk and multiple adjacent scan frames.
h5create(h5, "/data", dims, Datatype="uint16", ChunkSize=[32 32 8 1], Deflate=1)
h5write(h5, "/data", data)

readRaw = @() quant4d.readRaw(raw, dims, DataType="uint16");
readHDF5 = @() quant4d.readHDF5(h5, "/data");
[results.raw, a] = measure(readRaw);
[results.hdf5, b] = measure(readHDF5);
assert(isequal(a, single(data), b))
a = reshape(a, prod(dims(1:2)), []);
clear b data
nFrames = size(a, 2);
weights = ones(nFrames, 1, "single");
[results.fullPattern, average] = measure(@() a*weights/nFrames);
hasCache = any(contains(string(methods("quant4d.Session")), "diffractionPattern"));
if hasCache
    core = quant4d.Session;
    core.data = a;
    [results.cachedFullPattern, cached] = measure(@() core.diffractionPattern(weights, "mean", true));
    assert(max(abs(average-cached), [], "all") <= 1e-3)
end
if contains(string(which("quant4d.lineProfile")), source)
    image = reshape(1:512^2, 512, []);
    results.profile = measure(@() quant4d.lineProfile(image, [5 10], [498 473], 21));
    results.fft = measure(@() quant4d.regionFFT(image));
end
results.matlab = version;
results.architecture = computer;
results.logical_processors = str2double(getenv("NUMBER_OF_PROCESSORS"));
results.shape = dims;
results.file_dtype = "uint16";
results.file_bytes = prod(dims)*2;
results.loaded_bytes = prod(dims)*4;
results.hdf5_chunk = [32 32 8 1];
results.hdf5_deflate = 1;
if contains(string(which("quant4d.ringMoments")), source)
    [ring, edges] = quant4d.internal.ringIndex(dims(1:2), [32.25 31.75], 1, 46);
    [results.ringBuild, moments] = measure(@() quant4d.ringMoments( ...
        a, ring, numel(edges)-1, dims(1:2), [32.25 31.75]));
    results.momentSelection = measure(@() sum(moments.x(:, 4:16), 2));
end
if ispc
    [stats, system] = memory;
    results.matlab_memory_snapshot_bytes = stats.MemUsedMATLAB;
    results.physical_ram_bytes = system.PhysicalMemory.Total;
end
if canUseGPU()
    device = gpuDevice;
    results.gpu = device.Name;
    results.gpu_bytes = device.TotalMemory;
end
fid = fopen(output, "w");
assert(fid > 0)
fprintf(fid, '%s\n', jsonencode(results, PrettyPrint=true));
fclose(fid);
delete(raw)
delete(h5)
end

function [result, last] = measure(operation)
clock = tic;
last = operation();
result.first_call_seconds = toc(clock);
repeated = zeros(1, 3);
for i = 1:numel(repeated)
    clear last
    clock = tic;
    last = operation();
    repeated(i) = toc(clock);
end
result.warm_seconds = repeated;
result.median_warm_seconds = median(repeated);
end
