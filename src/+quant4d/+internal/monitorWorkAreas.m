function areas = monitorWorkAreas(monitors, primaryArea)
% Work areas ([left bottom width height], one row per row of `monitors`, groot's MonitorPositions)
% estimated from the primary's: the primary (the monitor at MATLAB's origin [1 1], else the first)
% gets `primaryArea`, every other monitor its own rectangle less the primary's taskbar insets.
areas = monitors;
if isempty(monitors)
    return
end
p = find(all(abs(monitors(:, 1:2) - 1) < 1, 2), 1);
if isempty(p)
    p = 1;
end
primary = monitors(p, :);
low = primaryArea(1:2) - primary(1:2);                                          % left, bottom insets
high = (primary(1:2) + primary(3:4)) - (primaryArea(1:2) + primaryArea(3:4));  % right, top
low = max(low, 0);
high = max(high, 0);
for k = 1:size(monitors, 1)
    if k == p
        areas(k, :) = primaryArea;
    else
        m = monitors(k, :);
        areas(k, :) = [m(1:2) + low, m(3:4) - low - high];
    end
end
end
