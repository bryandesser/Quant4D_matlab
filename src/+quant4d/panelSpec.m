function spec = panelSpec(spec)
%PANELSPEC A complete figure-panel description, with the defaults filled in.
%
%   spec = quant4d.panelSpec(struct("ids", ["Real" "CoMPh"], "columns", 2))
%
%   Fields (the same as Python Quant4D's callbacks.figure_export.panelSpec):
%      ids     : image windows to tile, in order (the same names as in Python Quant4D)
%      columns : tiles per row (3)
%      labels  : a, b, c in the corner of each tile (true)
%      titles  : the image name above each tile (true)
%      dpi     : resolution of PNG and TIFF output (300)
%   Other fields are dropped.

    arguments
        spec = struct()
    end
    if isempty(spec)
        spec = struct();
    end
    defaults = struct("ids", strings(1, 0), "columns", 3, "labels", true, "titles", true, "dpi", 300);
    for name = string(fieldnames(defaults))'
        if isfield(spec, name)
            defaults.(name) = spec.(name);
        end
    end
    spec = defaults;
    spec.ids = reshape(string(spec.ids), 1, []);
    spec.columns = max(1, round(double(spec.columns)));
    spec.labels = logical(spec.labels);
    spec.titles = logical(spec.titles);
    spec.dpi = max(1, round(double(spec.dpi)));
end
