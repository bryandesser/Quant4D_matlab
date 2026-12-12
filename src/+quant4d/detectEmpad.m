function [layout, note] = detectEmpad(filename, fileBytes)
%DETECTEMPAD Infer EMPAD v1/v2 framing from exact record sizes and scan hints.
arguments
    filename (1,1) string
    fileBytes (1,1) double {mustBeInteger, mustBeNonnegative}
end
layout = [];
[~, name] = fileparts(filename);
pairs = regexp(name, '_x(\d+)_y(\d+)', 'tokens', 'once');
if isempty(pairs)
    dims = quant4d.parseDimsFromName(filename);
    if ~isempty(dims)
        if any(dims(1:2) ~= 128)
            note = "Filename dimensions describe a custom detector. Review the RAW settings.";
            return
        end
        pairs = string(dims(3:4));
    end
end
named = str2double(pairs);
footers = [1024 0];
frames = fileBytes./(128*128*4 + footers);
fits = find(frames >= 1 & frames == fix(frames));
if isempty(fits)
    note = "File size does not match an EMPAD v1 or v2 layout. Check for truncation or enter custom RAW settings.";
    return
end
match = fits(prod(named) == frames(fits) & ~isempty(named));
if ~isempty(match)
    selected = match(1);
    scan = reshape(named, 1, 2);
    note = "Scan dimensions came from the filename.";
else
    square = fits(sqrt(frames(fits)) == fix(sqrt(frames(fits))));
    candidates = [square fits];
    selected = candidates(1);
    scan = flip(quant4d.guessScanShape(frames(selected)));
    note = "Review the inferred scan dimensions before importing.";
    if ~isempty(named)
        note = "Filename scan dimensions do not match the file size. " + note;
    elseif numel(fits) > 1
        note = "Both EMPAD layouts match the file size. " + note;
    end
end
layout = struct("version", selected, "footer", footers(selected), ...
    "scan", scan, "frame_count", frames(selected));
end
