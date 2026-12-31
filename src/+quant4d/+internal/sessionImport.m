function out = sessionImport(imp, header, own)
% The import settings to use for a file opened with those of a session, Open Recent or a batch run.
%
% The session's own file gets every setting back. For another file, what its own header states
% (data offset, type, byte order, sizes, voltage, scan step) is kept, because it differs from
% file to file, and only the user's choices (axis order, sub-image, parts, binning, memory) come
% from the session. A file without a header takes everything from the session.
%
% Parameters:
%    imp (struct) : the "import" part of the analysis state's dataset section
%    header (struct) : the same fields as the file's header gives them, [] for a file without one.
%        kV and scan_step are [] where the header has none (the session's are used then).
%        frame_count is the number of frames of a header that does not state the scan's
%        shape, else 0: a session's scan of as many frames is used.
%        detector and scan are dimensions 1-2 and 3-4 of the file, whatever the axis order;
%        ordered (default true) says whether the reader applies the axis order to them (it
%        does not to HDF5)
%    own (logical) : the file is the one the settings were recorded for
%
% Returns:
%    out (struct) : the settings to fill in
out = imp;
if isempty(header)
    return
end
if own
    % MATLAB versions up to 3.8 recorded the type of the data in memory, a float, for files of
    % integers: such a type does not replace the header's
    recorded = string(quant4d.internal.getfieldOr(imp, "data_type", ""));
    if any(recorded == ["f4" "f8"]) && any(startsWith(string(header.data_type), ["i" "u"])) ...
            && header.data_type ~= "unknown"
        out.data_type = header.data_type;
    end
    % They also recorded offset 1024 for every MRC file; where the file has an extended header,
    % the data start after it
    if isequal(double(quant4d.internal.getfieldOr(imp, "offset", 0)), 1024) && header.offset > 1024
        out.offset = header.offset;
    end
    return
end
for name = ["data_type" "byte_order" "offset" "frame_header" "frame_footer"]
    out.(name) = header.(name);
end

% The sizes: file dimension perm(i) is logical dimension i of [kx ky rx ry]
order = string(quant4d.internal.getfieldOr(imp, "axis_order", "kr"));
if ~quant4d.internal.getfieldOr(header, "ordered", true)
    order = "kr";
end
perm = quant4d.internal.axisPermutation(order);
stored = [reshape(double(header.detector), 1, 2) reshape(double(header.scan), 1, 2)];
wanted = [reshape(double(quant4d.internal.getfieldOr(imp, "detector", [])), 1, []) ...
    reshape(double(quant4d.internal.getfieldOr(imp, "scan", [])), 1, [])];
if numel(wanted) == 4
    wanted(perm) = wanted;                      % as they would be in the file
    if prod(wanted(3:4)) == header.frame_count
        stored(3:4) = wanted(3:4);
    end
end
sizes = stored(perm);
out.detector = sizes(1:2);
out.scan = sizes(3:4);
if ~isempty(header.kV)
    out.kV = header.kV;
end
if ~isempty(header.scan_step) && ~startsWith(order, "rk")      % (else the header's dimensions 3-4 are not the scan)
    out.scan_step = header.scan_step;
    out.scan_units = header.scan_units;
end
end
