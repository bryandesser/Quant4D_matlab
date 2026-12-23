function rgb = matchDirections(rgb, from, to)
% Flip an image drawn in axes `from` so that it looks the same in axes `to`
if string(from.YDir) ~= string(to.YDir)
    rgb = flip(rgb, 1);
end
if string(from.XDir) ~= string(to.XDir)
    rgb = flip(rgb, 2);
end
end
