function area = currentWorkArea(position, monitors, primaryArea, workAreas)
% The usable work area ([left bottom width height]) of the monitor that holds the centre of
% `position` (a window's [left bottom width height]); the monitor the window overlaps most when
% its centre is on none; the primary's work area when it is on no monitor at all.
%
% `monitors` are groot's MonitorPositions. Their rows are in no particular order: the primary is
% the one at MATLAB's origin [1 1] (feedback 2026-12-23: a laptop screen left of the primary came
% first, at x = -1919). `workAreas` (optional, one row per monitor) are their work areas, taskbar
% left out (quant4d.screenInfo's work_areas); without them a monitor's work area is its rectangle
% less the primary's taskbar insets (`primaryArea` is the primary's work area).
arguments
    position (1,:) double
    monitors (:,:) double
    primaryArea (1,4) double
    workAreas (:,:) double = zeros(0, 4)
end
area = primaryArea;
if isempty(monitors) || numel(position) < 4
    return
end
if size(workAreas, 1) ~= size(monitors, 1)
    workAreas = quant4d.internal.monitorWorkAreas(monitors, primaryArea);
end
centre = position(1:2) + position(3:4)/2;
inside = centre(1) >= monitors(:, 1) & centre(1) < monitors(:, 1) + monitors(:, 3) & ...
         centre(2) >= monitors(:, 2) & centre(2) < monitors(:, 2) + monitors(:, 4);
k = find(inside, 1);
if isempty(k)
    lo = max(position(1:2), monitors(:, 1:2));
    hi = min(position(1:2) + position(3:4), monitors(:, 1:2) + monitors(:, 3:4));
    overlap = prod(max(0, hi - lo), 2);
    [most, k] = max(overlap);
    if most <= 0
        return
    end
end
area = workAreas(k, :);
end
