function h5put(loc, kind, name, value)
%H5PUT  Write an HDF5 attribute or dataset the way h5py does (for py4DSTEM's EMD files).
%   quant4d.internal.h5put(loc, kind, name, value), LOC an open file or group id:
%
%   kind "attr"    attribute NAME on LOC: text as a variable-length UTF-8 string, integers
%                  (int64) and other numbers (double) as scalars
%   kind "string"  scalar dataset, variable-length UTF-8 string (emdfile's type "string")
%   kind "number"  scalar double dataset ("number")
%   kind "bool"    scalar uint8 dataset, 0 or 1 ("bool")
%   kind "array"   double dataset; a vector is 1-D, a MATLAB X x Y array is written (Y, X)
%                  in C order, as h5py would write the (rows, columns) array ("array")
%
%   h5create/h5writeatt cannot write scalar dataspaces or (always) variable-length strings,
%   which py4DSTEM reads as values and str; fixed-length strings come back as bytes.

name = char(name);
switch kind
    case "attr"
        [type, data] = typeOf(value);
        space = H5S.create("H5S_SCALAR");
        if isnumeric(value) && ~isscalar(value)
            H5S.close(space);
            space = H5S.create_simple(1, numel(value), []);
        end
        if H5A.exists(loc, name)
            H5A.delete(loc, name);
        end
        a = H5A.create(loc, name, type, space, "H5P_DEFAULT");
        H5A.write(a, "H5ML_DEFAULT", data);
        H5A.close(a);
        H5S.close(space);
        H5T.close(type);

    case {"string", "number", "bool"}
        switch kind
            case "string", [type, data] = typeOf(string(value));
            case "number", [type, data] = typeOf(double(value));
            case "bool",   [type, data] = typeOf(uint8(logical(value)));
        end
        space = H5S.create("H5S_SCALAR");
        dataset(loc, name, type, space, data);
        H5T.close(type);

    case "array"
        value = double(value);
        if isvector(value)
            space = H5S.create_simple(1, numel(value), []);
        else
            space = H5S.create_simple(ndims(value), fliplr(size(value)), []);
        end
        type = H5T.copy("H5T_NATIVE_DOUBLE");
        dataset(loc, name, type, space, value);
        H5T.close(type);

    otherwise
        error("Quant4D:h5put", "Unknown kind '%s'.", kind)
end
end

function dataset(loc, name, type, space, data)
d = H5D.create(loc, name, type, space, "H5P_DEFAULT");
H5D.write(d, "H5ML_DEFAULT", "H5S_ALL", "H5S_ALL", "H5P_DEFAULT", data);
H5D.close(d);
H5S.close(space);
end

function [type, data] = typeOf(value)
if ischar(value) || isstring(value)
    type = H5T.copy("H5T_C_S1");
    H5T.set_size(type, "H5T_VARIABLE");
    H5T.set_cset(type, H5ML.get_constant_value("H5T_CSET_UTF8"));
    data = {char(value)};
elseif isinteger(value) && ~isa(value, "uint8")
    type = H5T.copy("H5T_STD_I64LE");
    data = int64(value);
elseif isa(value, "uint8")
    type = H5T.copy("H5T_NATIVE_UINT8");
    data = value;
else
    type = H5T.copy("H5T_NATIVE_DOUBLE");
    data = double(value);
end
end
