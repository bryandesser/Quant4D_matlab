function lim = zoomLimits(lim, full, centre, factor)
    % One axis' limits zoomed in by `factor` (> 1; < 1 out) about `centre`, kept inside `full`
    % (as the Python version's plot_zoom).
    lim = centre + (lim - centre)/factor;
    span = min(diff(lim), diff(full));
    low = min(max(lim(1), full(1)), full(2) - span);
    lim = [low, low + span];
end
