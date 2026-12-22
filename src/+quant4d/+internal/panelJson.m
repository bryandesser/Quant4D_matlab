function s = panelJson(spec)
% A panel spec with Python's image names, for files and preferences shared with Python Quant4D
s = spec;
ids = s.ids;
for k = 1:numel(ids)
    ids(k) = quant4d.internal.stateNames("image", "toJson", ids(k));
end
s.ids = cellstr(ids);
end
