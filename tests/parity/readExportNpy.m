function values = readExportNpy(path)
% Read the deliberately small NPY v1.0 subset emitted by exportAnalysis.
fid = fopen(path, "r", "ieee-le");
assert(fid >= 0)
cleanup = onCleanup(@() fclose(fid)); %#ok<NASGU>
assert(isequal(fread(fid, 8, "*uint8").', [uint8(147) uint8('NUMPY') uint8([1 0])]))
length = fread(fid, 1, "uint16");
header = char(fread(fid, length, "*char").');
assert(contains(header, "'fortran_order': True"))
shape = regexp(header, "'shape': \(([^)]+)\)", "tokens", "once");
dims = str2double(regexp(shape{1}, "\d+", "match"));
if isscalar(dims)
    dims = [dims 1];
end
if contains(header, "'descr': '<c16'")
    part = fread(fid, [2 prod(dims)], "double");
    values = complex(part(1,:), part(2,:));
else
    assert(contains(header, "'descr': '<f8'"))
    values = fread(fid, prod(dims), "double");
end
values = reshape(values, dims);
end
