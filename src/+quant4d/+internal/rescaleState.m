function out = rescaleState(state, mradPerPx, beamCentre)
% An analysis state with its detector geometry moved to a dataset of another diffraction scale.
%
% Radii are kept in mrad (pixels scale by old/new mrad per pixel) and positions are kept relative
% to the beam centre, which becomes `beamCentre` when given.  The same as Python's
% callbacks.state.rescale; positions are in the JSON's 0-based pixels.
%
% Parameters:
%    state (struct) : analysis state (see Quant4D.capture_state)
%    mradPerPx (double) : the new diffraction scale
%    beamCentre (1x2 double) : the new beam centre (pixels); [] keeps the state's
%
% Returns:
%    out (struct) : the rescaled state (the input is unchanged)

arguments
    state struct
    mradPerPx (1,1) double
    beamCentre = []
end

out = state;
if ~isfield(out, "calibration") || isempty(out.calibration)
    return
end
cal = out.calibration;
old = field(cal, "mrad_per_px", 0);
if old <= 0 || mradPerPx <= 0
    return
end
k = old/mradPerPx;
bOld = reshape(double(field(cal, "beam_centre_px", [0 0])), 1, []);
if isempty(beamCentre)
    bNew = bOld;
else
    bNew = reshape(double(beamCentre), 1, []);
end
pos = @(p) bNew + (reshape(double(p), [], 2) - bOld)*k;

cal.beam_centre_px = bNew;
if ~isempty(field(cal, "beam_radius_px", []))
    cal.beam_radius_px = cal.beam_radius_px*k;
    cal.convergence_mrad = cal.beam_radius_px*mradPerPx;
end
cal.mrad_per_px = mradPerPx;
out.calibration = cal;

if isfield(out, "annular") && ~isempty(out.annular)
    out.annular.inner_px = out.annular.inner_px*k;
    out.annular.outer_px = out.annular.outer_px*k;
end
if isfield(out, "virtual") && ~isempty(out.virtual)
    if ~isempty(field(out.virtual, "centre_px", []))
        out.virtual.centre_px = pos(out.virtual.centre_px);
    end
    out.virtual.radius_px = field(out.virtual, "radius_px", 0)*k;
end
if isfield(out, "custom") && isstruct(out.custom) && isfield(out.custom, "masks")
    masks = out.custom.masks;
    for m = 1:numel(masks)
        if iscell(masks)
            mk = masks{m};
        else
            mk = masks(m);
        end
        for name = ["p1" "p2" "axis" "vertices"]
            if isfield(mk, name) && ~isempty(mk.(name)) && all(isfinite(mk.(name)), "all")
                mk.(name) = pos(mk.(name));
            end
        end
        for name = ["r1" "r2"]
            if isfield(mk, name) && ~isempty(mk.(name))
                mk.(name) = mk.(name)*k;
            end
        end
        if iscell(masks)
            masks{m} = mk;
        else
            masks(m) = mk;
        end
    end
    out.custom.masks = masks;
end
end

function v = field(s, name, default)
if isfield(s, name) && ~isempty(s.(name)) && ~(isnumeric(s.(name)) && isscalar(s.(name)) && isnan(s.(name)))
    v = s.(name);
else
    v = default;
end
end
