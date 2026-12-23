function out = transposeDiffractionState(state)
% `state` (capture_state) for the diffraction axes swapped (x, y -> y, x; a square detector): every
% diffraction-space position and angle transposed with them, as the Python
% state.transpose_diffraction. Positions swap their coordinates; an angle phi from the x axis
% becomes 90 - phi (detector/segment rotation, the virtual aperture's mirror line). The CoM field
% is R(sd)*F^f*c (F flips y); with c's components swapped (c' = S*c, S = R(90)*F) the same
% scan-frame field comes from sd + 90 with the y flip set (sd - 90 with it cleared, if it was
% set). Real space, the display and the windows are unchanged.
out = state;
if isfield(out, "calibration") && isstruct(out.calibration) && isfield(out.calibration, "beam_centre_px")
    out.calibration.beam_centre_px = swap(out.calibration.beam_centre_px);
end
if isfield(out, "annular") && isstruct(out.annular)
    a = out.annular;
    if isfield(a, "rotation_deg") && ~isempty(a.rotation_deg)
        a.rotation_deg = turn(a.rotation_deg);
    end
    if isfield(a, "scan_dir_deg") && ~isempty(a.scan_dir_deg)
        flipped = isfield(a, "scan_y_flip") && ~isempty(a.scan_y_flip) && logical(a.scan_y_flip);
        a.scan_dir_deg = mod(double(a.scan_dir_deg) + 90 - 180*flipped, 360);
        a.scan_y_flip = ~flipped;
    end
    out.annular = a;
end
if isfield(out, "virtual") && isstruct(out.virtual)
    v = out.virtual;
    if isfield(v, "centre_px") && ~isempty(v.centre_px)
        v.centre_px = swap(v.centre_px);
    end
    if isfield(v, "mirror_angle_deg") && ~isempty(v.mirror_angle_deg)
        v.mirror_angle_deg = turn(v.mirror_angle_deg);
    end
    out.virtual = v;
end
if isfield(out, "custom") && isstruct(out.custom) && isfield(out.custom, "masks")
    masks = out.custom.masks;
    wasCell = iscell(masks);
    if ~wasCell
        masks = num2cell(masks);
    end
    for k = 1:numel(masks)
        m = masks{k};
        for key = ["p1" "p2" "vertices" "axis"]
            if isfield(m, key) && ~isempty(m.(key))
                m.(key) = swap(m.(key));
            end
        end
        if isfield(m, "file_mask") && ~isempty(m.file_mask)
            m.file_mask = m.file_mask.';
        end
        masks{k} = m;
    end
    if ~wasCell
        masks = [masks{:}];
    end
    out.custom.masks = masks;
end
end

function p = swap(p)
p = double(p);
if size(p, 2) == 2
    p = p(:, [2 1]);
elseif numel(p) == 2
    p = reshape(p([2 1]), size(p));
end
end

function a = turn(a)
a = mod(90 - double(a), 360);
end
