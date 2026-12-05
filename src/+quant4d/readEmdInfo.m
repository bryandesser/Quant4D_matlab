function info = readEmdInfo(file)
%READEMDINFO The first py4DSTEM DataCube of an EMD 1.0 file and its calibration.
%
%   info = quant4d.readEmdInfo(file)   % [] if the file is not EMD or has no DataCube
%
%   info fields:
%   dataset            : HDF5 path of the 4-D data
%   shape              : [ry rx py px] (py4DSTEM's order)
%   calibration        : see quant4d.calibration, in Quant4D's (x, y) order
%   images             : HDF5 paths of the arrays stored under the DataCube
%   authoring_program  : the file's authoring_program attribute
%   origin_spread_px   : how far the origin maps vary over the scan
%   accelerating_voltage_kV : from Quant4D's session record, or []
%
%   Mirrors read_emd_info in the Python version (callbacks/io/emd.py).

    arguments
        file {mustBeTextScalar}
    end
    info = [];
    try
        h = h5info(file, "/");
    catch
        return
    end
    if attr(h, "emd_group_type") ~= "file"
        return
    end
    for root = reshape(h.Groups, 1, [])
        cube = [];
        for g = reshape(root.Groups, 1, [])
            if isDataCube(g)
                cube = g;
                break
            end
        end
        if isempty(cube)
            continue
        end

        cal = quant4d.calibration();
        spread = 0;
        cpath = root.Name + "/metadatabundle/calibration";
        cg = groupAt(file, cpath);
        if ~isempty(cg)
            names = string({cg.Datasets.Name});
            val = @(key, default) readValue(file, cpath, names, key, default);
            cal.q_pixel_size = double(val("Q_pixel_size", 1));
            cal.q_units = string(val("Q_pixel_units", "pixels"));
            cal.r_pixel_size = double(val("R_pixel_size", 1));
            cal.r_units = string(val("R_pixel_units", "pixels"));
            qx0 = val("qx0_mean", []);
            qy0 = val("qy0_mean", []);
            if ismember("qx0", names) && ismember("qy0", names)
                maps = {double(val("qx0", [])), double(val("qy0", []))};
                if all(cellfun(@(m) ~isempty(m) && any(isfinite(m(:))), maps))
                    spread = max(cellfun(@(m) max(m(:)) - min(m(:)), maps));
                    if isempty(qx0)                     % maps but no means
                        qx0 = mean(maps{1}(:), "omitnan");
                        qy0 = mean(maps{2}(:), "omitnan");
                    end
                end
            end
            if ~isempty(qx0) && ~isempty(qy0)
                cal.beam_xy = double([qy0 qx0]);        % py4DSTEM's qx is the row: back to (x, y)
            end
            cal.probe_semiangle_mrad = double(val("convergence_semiangle_mrad", []));
            cal.probe_radius_px = double(val("probe_semiangle", []));   % pixels in py4DSTEM
        end

        images = strings(1, 0);
        for g = reshape(cube.Groups, 1, [])
            if attr(g, "emd_group_type") == "array"
                images(end+1) = string(g.Name); %#ok<AGROW>
            end
        end
        data = cube.Datasets(string({cube.Datasets.Name}) == "data");
        info = struct( ...
            "dataset", string(cube.Name) + "/data", ...
            "shape", fliplr(double(data.Dataspace.Size)), ...
            "calibration", cal, ...
            "images", images, ...
            "authoring_program", attr(h, "authoring_program"), ...
            "origin_spread_px", spread, ...
            "accelerating_voltage_kV", sessionVoltage(file, root.Name));
        return
    end
end

function v = attr(node, name)
    % A string attribute of an h5info node, or "" if absent
    v = "";
    if isempty(node.Attributes)
        return
    end
    k = find(string({node.Attributes.Name}) == name, 1);
    if ~isempty(k)
        v = string(node.Attributes(k).Value);
        if numel(v) > 1, v = v(1); end
        v = strtrim(v);
    end
end

function tf = isDataCube(g)
    % An EMD DataCube group: tagged so, with a 4-D "data" dataset
    tf = false;
    if attr(g, "python_class") ~= "DataCube" || isempty(g.Datasets)
        return
    end
    k = find(string({g.Datasets.Name}) == "data", 1);
    tf = ~isempty(k) && numel(g.Datasets(k).Dataspace.Size) == 4;
end

function g = groupAt(file, path)
    try
        g = h5info(file, path);
        if isempty(g.Datasets), g = []; end
    catch
        g = [];
    end
end

function v = readValue(file, group, names, key, default)
    if ~ismember(key, names)
        v = default;
        return
    end
    v = h5read(file, group + "/" + key);
    if iscell(v), v = string(v); end
    if ischar(v), v = string(v); end
    if isstring(v), v = strtrim(v(1)); end
end

function kv = sessionVoltage(file, rootName)
    % The accelerating voltage Quant4D recorded with an export, if any
    kv = [];
    try
        v = double(h5read(file, rootName + "/metadatabundle/quant4d/accelerating_voltage_kV"));
        if isscalar(v) && v > 0
            kv = v;
        end
    catch
    end
end
