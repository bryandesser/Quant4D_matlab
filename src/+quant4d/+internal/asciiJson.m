function out = asciiJson(text)
% JSON text with every non-ASCII character escaped (\uXXXX), for PNG tEXt chunks and TIFF tags
text = char(text);
wide = double(text) > 127;
if ~any(wide)
    out = string(text);
    return
end
parts = num2cell(text);
parts(wide) = arrayfun(@(c) sprintf('\\u%04x', double(c)), text(wide), "UniformOutput", false);
out = string([parts{:}]);
end
