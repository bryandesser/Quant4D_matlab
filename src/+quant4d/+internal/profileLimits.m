function full = profileLimits(distance, intensity)
    % The limits [x x y y] that show a whole line profile, 5 % clear above and below (as the
    % Python version).
    distance = double(distance(:));
    if numel(distance) < 2
        x = distance(1) + [-0.5 0.5];
    else
        x = [min(distance) max(distance)];
    end
    finite = double(intensity(isfinite(intensity)));
    y = [0 1];
    if ~isempty(finite)
        y = [min(finite(:)) max(finite(:))];
        pad = 0.05*diff(y);
        if pad == 0
            pad = max(0.05*abs(y(2)), 0.5);
        end
        y = y + [-pad pad];
    end
    full = [x y];
end
