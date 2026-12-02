function n = openFileCount()
%OPENFILECOUNT  Number of files MATLAB has open, for file-handle leak tests.
%   openedFiles() from R2026b, where fopen("all") is being removed; fopen("all") before.
if exist("openedFiles") > 0 %#ok<EXIST>
    n = numel(openedFiles());
else
    n = numel(fopen("all"));
end
end
