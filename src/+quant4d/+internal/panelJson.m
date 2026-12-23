function s = panelJson(spec)
% A panel spec for files and preferences shared with Python Quant4D (the image names are the same)
s = spec;
s.ids = cellstr(string(s.ids));
end
