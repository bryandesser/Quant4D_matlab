function ids = axisFormulas(ids, formulas, masks)
% The Math masks whose formula gives something else once the diffraction axes are swapped, such as
% A(1:3,:) or fliplr(A): their formula has to be checked then. As the Python _axisFormulas.
%
% Parameters:
%    ids (string) : the IDs of the Math masks
%    formulas (string) : their formulas
%    masks (struct) : the custom masks by ID, [kx ky]
%
% Returns:
%    ids (string) : those that depend on the axes
found = false(size(ids));
for k = 1:numel(ids)
    others = masks;
    if isfield(others, ids(k))
        others = rmfield(others, ids(k));
    end
    try
        now = double(quant4d.evalMaskFormula(formulas(k), others));
        swapped = double(quant4d.evalMaskFormula(formulas(k), structfun(@transpose, others, "UniformOutput", false)));
    catch
        continue                    % fails anyway, and says so where it is used
    end
    found(k) = ~isequal(size(swapped.'), size(now)) || ...
        ~all(abs(swapped.' - now) <= 1e-6*max(1, abs(now)) | (isnan(now) & isnan(swapped.')) | swapped.' == now, "all");
end
ids = ids(found);
end
