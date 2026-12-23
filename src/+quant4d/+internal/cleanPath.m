function p = cleanPath(p)
% A folder path with one kind of separator (the platform's) and no trailing one, except for a
% root ("C:\", "/"): "C:/data/run1\" -> "C:\data\run1" on Windows (feedback 2026-12-22).
p = string(p);
if strlength(p) == 0
    return
end
p = replace(p, ["/" "\"], filesep);
p = regexprep(p, "(?<!^)" + regexptranslate("escape", filesep) + "+", filesep);   % no doubled separators
while strlength(p) > 1 && endsWith(p, filesep) && ~endsWith(p, ":" + filesep)
    p = extractBefore(p, strlength(p));
end
end
