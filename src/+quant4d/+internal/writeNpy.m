function writeNpy(path, values, vector)
% Write a little-endian NumPy v1.0 array in MATLAB's column order.
arguments
    path
    values
    vector (1,1) logical = false
end
values = double(values);
if isreal(values)
    dtype = '<f8';
else
    dtype = '<c16';
end
shape = strjoin(string(size(values)), ", ");
if vector
    shape = string(numel(values)) + ",";
end
header = sprintf("{'descr': '%s', 'fortran_order': True, 'shape': (%s), }", dtype, shape);
padding = mod(-10 - strlength(header) - 1, 64);
header = [char(header), repmat(' ', 1, padding), newline];
[fid, message] = fopen(path, 'w', 'ieee-le');
if fid < 0
    error("quant4d:writeNpy:OpenFailed", "%s", message)
end
cleanup = onCleanup(@() fclose(fid));
write([147 uint8('NUMPY') 1 0], 'uint8')
write(numel(header), 'uint16')
write(uint8(header), 'uint8')
if isreal(values)
    write(values, 'double')
else
    for first = 1:65536:numel(values)
        block = reshape(values(first:min(first+65535, end)), 1, []);
        write([real(block); imag(block)], 'double')
    end
end

    function write(block, precision)
        if fwrite(fid, block, precision) ~= numel(block)
            error("quant4d:writeNpy:WriteFailed", "Could not write %s.", path)
        end
    end
end
