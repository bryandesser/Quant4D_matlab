function same = sameImport(loaded, recorded)
% Whether a session's recorded import settings give the dataset as it is loaded now: the same
% detector and scan sizes, detector/scan parts, sub-image and axis order (feedback 2026-12-22:
% a session of another import of the same file is imported again, not applied to this one).
% Settings the session did not record count as the same. As the Python session._sameImport.
same = true;
if ~isstruct(recorded) || ~isstruct(loaded)
    return
end
for key = ["detector" "scan" "detector_part" "scan_part" "sub_image" "axis_order"]
    if ~isfield(recorded, key)
        continue
    end
    a = normalise(quant4d.internal.getfieldOr(loaded, key, []));
    b = normalise(recorded.(key));
    if ~isequaln(a, b)
        same = false;
        return
    end
end
end

function v = normalise(v)
% JSON round trips: numbers as row doubles, text as strings, empty/null/"" as []
if isstruct(v)
    for f = string(fieldnames(v))'
        v.(f) = normalise(v.(f));
    end
    v = orderfields(v);
elseif isnumeric(v) || islogical(v)
    v = reshape(double(v), 1, []);
    if isempty(v) || (isscalar(v) && isnan(v))
        v = [];
    end
elseif ischar(v) || isstring(v) || iscellstr(v)
    v = string(v);
    if isempty(v) || all(strlength(v) == 0)
        v = [];
    end
end
end
