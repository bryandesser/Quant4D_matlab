function out = stateJson(direction, value)
% Write an analysis state as JSON text, or read one (the format shared with Python Quant4D).
%
% Writing: empty values ([] or "") are written as null, as Python writes None.
% Reading: null becomes [] (MATLAB's jsondecode), a base64 ".npy" array that Python wrote for a
% large mask ({"__npy__": "..."}) becomes a matrix, and the state is checked by
% quant4d.internal.migrateState.
%
% Parameters:
%    direction (str) : "encode" (struct -> text) or "decode" (text -> struct)
%    value : the state struct, or the JSON text
%
% Returns:
%    out : the JSON text, or the state struct
%
% Example:
%    text = quant4d.internal.stateJson("encode", state);
%    state = quant4d.internal.stateJson("decode", fileread("analysis.q4d.json"));

arguments
    direction (1,1) string {mustBeMember(direction, ["encode" "decode"])}
    value
end

if direction == "encode"
    out = string(jsonencode(nullify(value), "PrettyPrint", true, "ConvertInfAndNaN", true));
else
    out = quant4d.internal.migrateState(unpack(jsondecode(char(value))));
end
end

function v = nullify(v)
% [] and "" -> NaN, which jsonencode writes as null; recurse into structs and cells
if isstruct(v)
    if isempty(v)
        v = {};                                    % an empty list (e.g. no custom masks): []
        return
    end
    for k = 1:numel(v)
        f = fieldnames(v(k));
        for j = 1:numel(f)
            v(k).(f{j}) = nullify(v(k).(f{j}));
        end
    end
elseif iscell(v)
    for k = 1:numel(v)
        v{k} = nullify(v{k});
    end
elseif isempty(v) && ~iscell(v)
    v = NaN;
elseif (isstring(v) && isscalar(v) && v == "")
    v = NaN;
end
end

function v = unpack(v)
% {"__npy__": base64} -> matrix; recurse
if isstruct(v)
    if isscalar(v) && isequal(fieldnames(v), {'x__npy__'})   % jsondecode renames "__npy__"
        v = readNpy(matlab.net.base64decode(v.x__npy__));
        return
    end
    for k = 1:numel(v)
        f = fieldnames(v(k));
        for j = 1:numel(f)
            v(k).(f{j}) = unpack(v(k).(f{j}));
        end
    end
elseif iscell(v)
    for k = 1:numel(v)
        v{k} = unpack(v{k});
    end
end
end

function a = readNpy(bytes)
% NPY version 1/2 (little-endian numeric, C order) from bytes
bytes = uint8(bytes(:)).';
assert(isequal(bytes(1:6), [uint8(147) uint8('NUMPY')]), "Quant4D:state", "Not an .npy array")
major = bytes(7);
if major == 1
    hlen = double(typecast(bytes(9:10), "uint16"));
    start = 11;
else
    hlen = double(typecast(bytes(9:12), "uint32"));
    start = 13;
end
header = char(bytes(start:start+hlen-1));
body = bytes(start+hlen:end);
descr = string(regexp(header, "'descr':\s*'([^']+)'", "tokens", "once"));
fortran = contains(header, "'fortran_order': True");
shape = str2double(regexp(char(regexp(header, "'shape':\s*\(([^)]*)\)", "tokens", "once")), "\d+", "match"));
if isempty(shape)
    shape = 1;
end
types = dictionary(["<f4" "<f8" "|u1" "|b1" "<i2" "<u2" "<i4" "<u4" "<i8" "<u8" "|i1"], ...
                   ["single" "double" "uint8" "uint8" "int16" "uint16" "int32" "uint32" "int64" "uint64" "int8"]);
assert(isKey(types, descr), "Quant4D:state", "Unsupported .npy type " + descr)
a = double(typecast(body, types(descr)));
if isscalar(shape)
    a = reshape(a, 1, shape);
elseif fortran
    a = reshape(a, shape);
else
    a = permute(reshape(a, fliplr(shape)), numel(shape):-1:1);   % C order -> MATLAB
end
if descr == "|b1"
    a = logical(a);
end
end
