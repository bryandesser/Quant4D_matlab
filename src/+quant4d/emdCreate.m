function [fid, dataPath] = emdCreate(file)
%EMDCREATE  Start a py4DSTEM-compatible EMD 1.0 file: its groups and tags.
%   [fid, dataPath] = quant4d.emdCreate(file) creates FILE (which must not exist) with the
%   groups of a py4DSTEM DataCube and returns the open file id and the HDF5 path where the
%   caller creates the 4-D dataset (ry, rx, py, px), contiguous, so Quant4D can import the
%   file again by offset. quant4d.emdFinish adds the rest once the data is written.
%
%   Layout (emdfile 0.0.x / EMD 1.0, as written by py4DSTEM 0.14 and the Python version of
%   Quant4D, callbacks/io/emd.py)::
%
%     /                            emd_group_type=file, version 1.0
%     /quant4d_root                emd_group_type=root
%     /quant4d_root/datacube       emd_group_type=array, python_class=DataCube
%         data, dim0 .. dim3, <images>
%     /quant4d_root/metadatabundle/calibration   python_class=Calibration
%     /quant4d_root/metadatabundle/quant4d       python_class=Metadata

arguments
    file {mustBeTextScalar}
end

put = @quant4d.internal.h5put;
fid = H5F.create(char(file), "H5F_ACC_EXCL", "H5P_DEFAULT", "H5P_DEFAULT");
try
    put(fid, "attr", "UUID", newUuid());
    put(fid, "attr", "authoring_program", "Quant4D");
    put(fid, "attr", "authoring_user", "");
    put(fid, "attr", "emd_group_type", "file");
    put(fid, "attr", "version_major", int64(1));
    put(fid, "attr", "version_minor", int64(0));

    root = H5G.create(fid, "quant4d_root", "H5P_DEFAULT", "H5P_DEFAULT", "H5P_DEFAULT");
    put(root, "attr", "emd_group_type", "root");
    put(root, "attr", "python_class", "Root");
    cube = H5G.create(root, "datacube", "H5P_DEFAULT", "H5P_DEFAULT", "H5P_DEFAULT");
    put(cube, "attr", "emd_group_type", "array");
    put(cube, "attr", "python_class", "DataCube");
    H5G.close(cube);
    H5G.close(root);
catch err
    H5F.close(fid);
    delete(char(file));
    rethrow(err)
end
dataPath = "/quant4d_root/datacube/data";
end

function id = newUuid()
try
    id = char(java.util.UUID.randomUUID().toString());
catch
    h = dec2hex(randi([0 15], 1, 32))';
    id = sprintf("%s-%s-4%s-%s-%s", h(1:8), h(9:12), h(14:16), h(17:20), h(21:32));
end
end
