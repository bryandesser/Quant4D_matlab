function exportAnalysis(path, result)
%EXPORTANALYSIS Save a profile or the full, centred complex FFT.
% Numeric CSV/NPY exports have a JSON metadata companion. MAT stores metadata
% alongside the data. FFT coordinates describe the unbinned complex array.
arguments
    path (1,1) string
    result (1,1) struct
end
[folder, name, extension] = fileparts(path);
extension = lower(extension);
result.metadata.schema_version = 1;
result.metadata.python_reference = "2da8796aad1de616646722c20ba459b4a17fa12f";
result.metadata.pixel_coordinate_origin = 0;
if extension == ".mat"
    result.metadata_json = char(jsonencode(result.metadata));
    save(path, "-struct", "result", "-v7")
    return
end
if ~ismember(extension, [".csv", ".npy"])
    error("quant4d:exportAnalysis:Extension", "Choose a CSV, MAT, or NPY file.")
end
metadata = result.metadata;
if isfield(result, "spectrum")
    metadata.kx = result.kx;
    metadata.ky = result.ky;
    if extension == ".csv"
        [x, y] = meshgrid(result.kx, result.ky);
        spectrum = result.spectrum.';
        [column, row] = ndgrid(0:size(spectrum, 1)-1, 0:size(spectrum, 2)-1);
        writetable(table(row(:), column(:), reshape(x.', [], 1), reshape(y.', [], 1), ...
            real(spectrum(:)), imag(spectrum(:)), ...
            VariableNames=["row", "column", "kx", "ky", "real", "imaginary"]), path)
        metadata.array_roles = struct("columns", ["row", "column", "kx", "ky", "real", "imaginary"]);
    else
        quant4d.internal.writeNpy(path, complex(result.spectrum))
        kxName = name + "_kx.npy";
        kyName = name + "_ky.npy";
        quant4d.internal.writeNpy(fullfile(folder, kxName), result.kx, true)
        quant4d.internal.writeNpy(fullfile(folder, kyName), result.ky, true)
        metadata.array_roles = struct("spectrum", name + extension, "kx", kxName, "ky", kyName);
    end
else
    metadata.array_roles = struct("columns", ["distance", "intensity"]);
    if extension == ".csv"
        writetable(table(result.distance(:), result.intensity(:), ...
            VariableNames=["distance", "intensity"]), path)
    else
        quant4d.internal.writeNpy(path, [result.distance(:), result.intensity(:)])
    end
end
metaPath = fullfile(folder, name + extension + ".json");
[fid, message] = fopen(metaPath, 'w', 'n', 'UTF-8');
if fid < 0
    error("quant4d:exportAnalysis:OpenFailed", "%s", message)
end
cleanup = onCleanup(@() fclose(fid)); %#ok<NASGU>
fprintf(fid, '%s\n', jsonencode(metadata, PrettyPrint=true));
end
