function name = changedSection(a, b)
% The first analysis section that differs between undo snapshots a and b
labels = dictionary(["calibration" "mode" "annular" "virtual" "custom" "roi"], ...
    ["Calibration" "Detector Mode" "Annular Detector" "Virtual Aperture" "Custom Detectors" "Real-space ROI"]);
name = "";
try
    sa = jsondecode(char(a)); sb = jsondecode(char(b));
catch
    return
end
for key = keys(labels)'
    if ~isequaln(quant4d.internal.getfieldOr(sa, key, []), quant4d.internal.getfieldOr(sb, key, []))
        name = labels(key);
        return
    end
end
end
