function writeAnalysisExports(folder)
% Generate a small asymmetric interoperability case for the Python checker.
arguments
    folder (1,1) string
end
if ~isfolder(folder)
    mkdir(folder)
end
meta = struct("provenance", struct("source_image", "test"));
profile = struct("distance", [0.625 1.875], "intensity", [3 NaN], "metadata", meta);
spectrum = complex([1 2 3; 4 5 6], [5 6 7; 8 9 10]);
fft = struct("spectrum", spectrum, "kx", [-0.25 0 0.25], "ky", [-0.5 0], "metadata", meta);
for extension = [".csv" ".mat" ".npy"]
    quant4d.exportAnalysis(fullfile(folder, "profile" + extension), profile)
    quant4d.exportAnalysis(fullfile(folder, "fft" + extension), fft)
end
end
