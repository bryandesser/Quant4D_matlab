function out = recentFiles(action, varargin)
% The File > Open Recent list: the last datasets imported and the settings each was imported with.
%
% The list is kept as JSON in the MATLAB preference ("Quant4D", "RecentFiles"), newest first, at
% most `maxRecent` entries. Each entry is the "dataset" section of the analysis state (see
% Quant4D.capture_state), so it uses the same names as Python Quant4D's recent-files list.
%
% Parameters:
%    action (str) :
%       "list"               -> out (struct array) : the entries, newest first
%       "note", dataset      -> out (struct array) : add or move `dataset` (a struct with path,
%                               size_bytes, mtime and import) to the top of the list
%       "clear"              -> out (struct array) : empty the list
%       "remembered", path   -> out (struct or []) : the entry for `path` if the file still has the
%                               size and modification time it had when it was imported, else []
%       "fileInfo", path     -> out (struct) : size_bytes and mtime of a file ([] if missing)
%
% Example:
%    entries = quant4d.internal.recentFiles("list");

arguments
    action (1,1) string {mustBeMember(action, ["list" "note" "clear" "remembered" "fileInfo"])}
end
arguments (Repeating)
    varargin
end

maxRecent = 10;
switch action
    case "list"
        out = load_list();

    case "note"
        ds = varargin{1};
        entries = load_list();
        keep = true(1, numel(entries));
        for k = 1:numel(entries)
            keep(k) = ~same_path(entries(k).path, ds.path);
        end
        entries = entries(keep);
        entry = struct("path", string(ds.path), "size_bytes", ds.size_bytes, "mtime", ds.mtime, ...
                       "import", ds.import);
        if isempty(entries)
            entries = entry;
        else
            entries = [entry, entries(:)'];
        end
        entries = entries(1:min(end, maxRecent));
        save_list(entries);
        out = entries;

    case "clear"
        save_list(struct("path", {}, "size_bytes", {}, "mtime", {}, "import", {}));
        out = load_list();

    case "remembered"
        path = string(varargin{1});
        out = [];
        info = file_info(path);
        if isempty(info.size_bytes)
            return
        end
        entries = load_list();
        for k = 1:numel(entries)
            e = entries(k);
            if same_path(e.path, path) && isequal(double(e.size_bytes), info.size_bytes) ...
                    && ~isempty(e.mtime) && abs(double(e.mtime) - info.mtime) < 1
                out = e;
                return
            end
        end

    case "fileInfo"
        out = file_info(string(varargin{1}));
end
end


function info = file_info(path)
% Size in bytes and modification time (POSIX seconds) of a file
info = struct("size_bytes", [], "mtime", []);
if ~isfile(path)
    return
end
d = dir(path);
info.size_bytes = d.bytes;
info.mtime = posixtime(datetime(d.datenum, "ConvertFrom", "datenum", "TimeZone", "local"));
end


function tf = same_path(a, b)
% Paths compare case-insensitively on Windows and macOS, exactly elsewhere
a = string(a); b = string(b);
if ispc || ismac
    tf = strcmpi(a, b);
else
    tf = a == b;
end
end


function entries = load_list()
% The stored list, or an empty struct array if there is none (or it cannot be read)
entries = struct("path", {}, "size_bytes", {}, "mtime", {}, "import", {});
if ~ispref("Quant4D", "RecentFiles")
    return
end
try
    raw = jsondecode(char(getpref("Quant4D", "RecentFiles")));
catch
    return
end
if isempty(raw)
    return
end
if iscell(raw)
    items = raw;
else
    items = num2cell(raw);
end
for k = 1:numel(items)
    r = items{k};
    if ~isstruct(r) || ~isfield(r, "path")
        continue
    end
    e = struct("path", string(r.path), ...
               "size_bytes", field_or(r, "size_bytes", []), ...
               "mtime", field_or(r, "mtime", []), ...
               "import", field_or(r, "import", struct()));
    entries(end+1) = e; %#ok<AGROW>
end
end


function save_list(entries)
if isempty(entries)
    txt = "[]";
else
    txt = string(jsonencode(num2cell(entries)));
end
setpref("Quant4D", "RecentFiles", char(txt));
end


function v = field_or(s, name, default)
if isfield(s, name)
    v = s.(name);
else
    v = default;
end
end
