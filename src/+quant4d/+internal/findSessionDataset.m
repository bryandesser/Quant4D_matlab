function target = findSessionDataset(sessionPath, recorded, ask)
% The session's dataset: where it was, beside the session file, or where the user says
target = "";
recorded = string(recorded);
if strlength(recorded) && isfile(recorded)
    target = recorded;
    return
end
folder = fileparts(string(sessionPath));
if strlength(recorded)
    [~, name, ext] = fileparts(recorded);
    beside = fullfile(folder, name + ext);
    if isfile(beside)
        target = string(beside);
        return
    end
end
if ask
    [file, where] = uigetfile("*.*", "Where is " + recorded + "?", folder);
    if ~isequal(file, 0)
        target = string(fullfile(where, file));
    end
end
end
