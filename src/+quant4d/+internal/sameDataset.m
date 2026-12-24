function same = sameDataset(path, recorded)
% Whether `path` is the file of a session's dataset section `recorded`: the recorded path, or the
% same name elsewhere once that path is gone (a moved file), with the recorded size and
% modification time.
same = false;
name = string(quant4d.internal.getfieldOr(recorded, "path", ""));
info = dir(char(path));
if strlength(name) == 0 || ~isscalar(info)
    return
end
bytes = quant4d.internal.getfieldOr(recorded, "size_bytes", []);
if ~isempty(bytes) && double(bytes) ~= info.bytes
    return
end
mtime = quant4d.internal.getfieldOr(recorded, "mtime", []);
if ~isempty(mtime) && ~(abs(double(mtime) - quant4d.internal.recentFiles("fileInfo", string(path)).mtime) < 1)
    return
end
there = dir(char(name));
if isscalar(there)
    same = strcmp(fullfile(there.folder, there.name), fullfile(info.folder, info.name));
else
    parts = split(name, ["/" "\"]);         % the session may come from another system
    same = strcmp(parts(end), info.name);
end
end
