function area = currentWorkArea(position, monitors, primaryArea)
% The usable work area ([left bottom width height]) of the monitor that holds the centre of
% `position` (a window's [left bottom width height]): `primaryArea` (taskbar excluded) on the
% primary monitor (the first row of `monitors`, groot's MonitorPositions), and on another monitor
% its own rectangle less the primary's taskbar insets. The primary's area when the centre is on
% no monitor.
area = primaryArea;
if isempty(monitors) || numel(position) < 4
    return
end
centre = position(1:2) + position(3:4)/2;
inside = centre(1) >= monitors(:, 1) & centre(1) < monitors(:, 1) + monitors(:, 3) & ...
         centre(2) >= monitors(:, 2) & centre(2) < monitors(:, 2) + monitors(:, 4);
k = find(inside, 1);
if isempty(k) || k == 1
    return
end
primary = monitors(1, :);
low = primaryArea(1:2) - primary(1:2);                                   % left, bottom insets
high = (primary(1:2) + primary(3:4)) - (primaryArea(1:2) + primaryArea(3:4));   % right, top
m = monitors(k, :);
area = [m(1:2) + low, m(3:4) - low - high];
end
