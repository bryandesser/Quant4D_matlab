function v = getfieldOr(s, name, default)
% s.(name) when s is a struct with that field and it is not empty or a lone NaN (null in a
% session's JSON); otherwise `default`
v = default;
if isstruct(s) && isfield(s, name)
    x = s.(name);
    if ~isempty(x) && ~(isnumeric(x) && isscalar(x) && isnan(x))
        v = x;
    end
end
end
