function emdFinish(file, cal, scanCount, images, metadata)
%EMDFINISH  Complete an EMD file started by quant4d.emdCreate, once its data is written.
%   quant4d.emdFinish(file, cal, scanCount, images, metadata) adds:
%
%   * the DataCube's dim0..dim3 (Rx, Ry, Qx, Qy) from CAL (see quant4d.calibration: it must
%     describe the exported, cropped/binned pixels; beam_xy is 0-based [x y]);
%   * IMAGES, a struct array (name, data, space) of derived images stored as children of
%     the DataCube: data already cropped/sampled/binned like the dataset, MATLAB X x Y;
%     space "real" (a VirtualImage) or "dfrn" (a DiffractionSlice);
%   * the calibration in py4DSTEM's names and (row, column) order: py4DSTEM's Qx is the row,
%     so its qx0 is Quant4D's beam y; constant origin maps over the SCANCOUNT [nx ny] scan;
%   * METADATA, Quant4D's record of the session (the HDF5 export's /metadata), as a
%     py4DSTEM Metadata group.
%
%   Mirrors write_emd in the Python version (callbacks/io/emd.py).

arguments
    file {mustBeTextScalar}
    cal (1,1) struct
    scanCount (1,2) double
    images struct = struct("name", {}, "data", {}, "space", {})
    metadata (1,1) struct = struct()
end

put = @quant4d.internal.h5put;
fid = H5F.open(char(file), "H5F_ACC_RDWR", "H5P_DEFAULT");
closeFile = onCleanup(@() H5F.close(fid));

% DataCube calibration vectors
cube = H5G.open(fid, "/quant4d_root/datacube");
realSpec = {"Rx", cal.r_units, cal.r_pixel_size; "Ry", cal.r_units, cal.r_pixel_size};
detectorSpec = {"Qx", cal.q_units, cal.q_pixel_size; "Qy", cal.q_units, cal.q_pixel_size};
dims(cube, [realSpec; detectorSpec]);

% Derived images
for im = reshape(images, 1, [])
    g = H5G.create(cube, char(im.name), "H5P_DEFAULT", "H5P_DEFAULT", "H5P_DEFAULT");
    put(g, "attr", "emd_group_type", "array");
    if im.space == "dfrn"
        put(g, "attr", "python_class", "DiffractionSlice");
        spec = detectorSpec;
    else
        put(g, "attr", "python_class", "VirtualImage");
        spec = realSpec;
    end
    data = single(im.data);
    type = H5T.copy("H5T_NATIVE_FLOAT");
    space = H5S.create_simple(2, fliplr(size(data)), []);
    d = H5D.create(g, "data", type, space, "H5P_DEFAULT");
    H5D.write(d, "H5ML_DEFAULT", "H5S_ALL", "H5S_ALL", "H5P_DEFAULT", data);
    put(d, "attr", "units", "intensity");
    H5D.close(d);
    H5S.close(space);
    H5T.close(type);
    dims(g, spec);
    H5G.close(g);
end
H5G.close(cube);

% Calibration
root = H5G.open(fid, "/quant4d_root");
bundle = H5G.create(root, "metadatabundle", "H5P_DEFAULT", "H5P_DEFAULT", "H5P_DEFAULT");
put(bundle, "attr", "emd_group_type", "metadatabundle");
c = H5G.create(bundle, "calibration", "H5P_DEFAULT", "H5P_DEFAULT", "H5P_DEFAULT");
put(c, "attr", "emd_group_type", "metadata");
put(c, "attr", "python_class", "Calibration");
tagged(c, "Q_pixel_size", cal.q_pixel_size, "number");
tagged(c, "Q_pixel_units", cal.q_units, "string");
tagged(c, "R_pixel_size", cal.r_pixel_size, "number");
tagged(c, "R_pixel_units", cal.r_units, "string");
tagged(c, "QR_flip", false, "bool");
tagged(c, "_root_treepath", "", "string");
targets = H5G.create(c, "_target_paths", "H5P_DEFAULT", "H5P_DEFAULT", "H5P_DEFAULT");
put(targets, "attr", "length", int64(1));
put(targets, "attr", "type", "list_of_strings");
put(targets, "string", "0", "/datacube");
H5G.close(targets);
if ~isempty(cal.beam_xy)
    bx = cal.beam_xy(1);
    by = cal.beam_xy(2);
    tagged(c, "qx0_mean", by, "number");                 % py4DSTEM Qx = rows = Quant4D y
    tagged(c, "qy0_mean", bx, "number");
    % constant maps over the scan (X x Y here, written (ry, rx)) until per-position
    % centres are measured (#descan)
    tagged(c, "qx0", repmat(by, scanCount), "array");
    tagged(c, "qy0", repmat(bx, scanCount), "array");
    tagged(c, "qx0_shift", zeros(scanCount), "array");
    tagged(c, "qy0_shift", zeros(scanCount), "array");
end
% py4DSTEM: probe_semiangle is the disk radius in pixels, the angle convergence_semiangle_mrad
if ~isempty(cal.probe_semiangle_mrad)
    tagged(c, "convergence_semiangle_mrad", cal.probe_semiangle_mrad, "number");
end
radius = cal.probe_radius_px;
if isempty(radius) && ~isempty(cal.probe_semiangle_mrad) && cal.q_units == "mrad" && cal.q_pixel_size > 0
    radius = cal.probe_semiangle_mrad/cal.q_pixel_size;
end
if ~isempty(radius)
    tagged(c, "probe_semiangle", radius, "number");
end
H5G.close(c);

% Quant4D's record of the session
fields = string(fieldnames(metadata))';
if ~isempty(fields)
    m = H5G.create(bundle, "quant4d", "H5P_DEFAULT", "H5P_DEFAULT", "H5P_DEFAULT");
    put(m, "attr", "emd_group_type", "metadata");
    put(m, "attr", "python_class", "Metadata");
    for k = fields
        v = metadata.(k);
        if isempty(v)
            continue
        elseif islogical(v) && isscalar(v)
            tagged(m, k, v, "bool");
        elseif ischar(v) || isstring(v) || iscellstr(v)
            tagged(m, k, strjoin(string(v), newline), "string");
        elseif isscalar(v)
            tagged(m, k, v, "number");
        else
            tagged(m, k, v, "array");
        end
    end
    H5G.close(m);
end
H5G.close(bundle);
H5G.close(root);
end

function tagged(group, name, value, kind)
% One calibration/metadata item, tagged the way emdfile tags it
put = @quant4d.internal.h5put;
put(group, kind, char(name), value);
d = H5D.open(group, char(name));
put(d, "attr", "type", kind);
H5D.close(d);
end

function dims(group, spec)
% Two-point calibration vectors dim0, dim1, ... with their name and units
put = @quant4d.internal.h5put;
for i = 1:size(spec, 1)
    name = "dim" + (i - 1);
    put(group, "array", char(name), [0 double(spec{i, 3})]);
    d = H5D.open(group, char(name));
    put(d, "attr", "name", spec{i, 1});
    put(d, "attr", "units", string(spec{i, 2}));
    H5D.close(d);
end
end
