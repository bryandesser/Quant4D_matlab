function stems = batchNames(files, out, protected)
% The start of the output names of each file of a batch run, no two the same.
%
% It is the file's name; files of the same name get their folder's name in front (day1_scan,
% day2_scan), and a number if that is still taken. The same is done with a name whose outputs would
% replace a protected file (the session of the run, a dataset). As the Python version's outputStems.
%
% Parameters:
%    files (string) : the datasets
%    out (str) : the output folder
%    protected (string) : files that must not be written over
%
% Returns:
%    stems (string) : one per file, without folder and extension
files = reshape(string(files), 1, []);
stems = strings(1, numel(files));
folders = strings(1, numel(files));
for k = 1:numel(files)
    [folder, name] = fileparts(fullPath(files(k)));
    [~, parent, ext] = fileparts(folder);
    stems(k) = name;
    folders(k) = parent + ext;
end
names = lower(stems);                         % (some file systems ignore case)
keep = strings(1, 0);
for p = reshape(string(protected), 1, [])
    keep(end+1) = lower(fullPath(p)); %#ok<AGROW>
end
free = @(name, taken) ~any(taken == lower(name)) && ~replaces(lower(fullfile(fullPath(out), name)), keep);

% first the names that are used once and can stay as they are
taken = strings(1, 0);
done = false(1, numel(files));
for k = 1:numel(files)
    if nnz(names == names(k)) == 1 && free(stems(k), taken)
        done(k) = true;
        taken(end+1) = names(k); %#ok<AGROW>
    end
end
for k = find(~done)
    base = stems(k);
    if strlength(folders(k)) > 0
        base = folders(k) + "_" + base;
    end
    name = base;
    n = 1;
    while ~free(name, taken)
        n = n + 1;
        name = base + "_" + n;
    end
    stems(k) = name;
    taken(end+1) = lower(name); %#ok<AGROW>
end
end

function tf = replaces(base, keep)
% Whether <base>.q4d.json or an image <base>_*.tif/.png is one of the files to keep
tf = any(keep == base + ".q4d.json") || ...
    any(startsWith(keep, base + "_") & endsWith(keep, [".tif" ".png"]));
end

function path = fullPath(path)
% With its folder's full path, when it exists
path = string(path);
info = dir(char(path));
if isempty(info)
    return
end
if isfolder(path)
    path = string(info(1).folder);            % the entry "." of the folder
else
    path = string(fullfile(info(1).folder, info(1).name));
end
end
