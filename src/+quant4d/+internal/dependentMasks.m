function order = dependentMasks(ids, formulas, changed)
% The Math masks to evaluate again after masks `changed` changed, each after the ones it uses.
%
% Parameters:
%    ids (string) : mask IDs
%    formulas (string) : the formula of each mask, "" for a mask that is not a Math mask
%    changed (string) : IDs of the masks that changed
%
% Returns:
%    order (string) : IDs, without those in `changed`. Masks that refer to each other in a circle
%        come once each, in the order of the list
ids = reshape(string(ids), 1, []);
changed = reshape(string(changed), 1, []);
uses = cell(1, numel(ids));
for k = 1:numel(ids)
    uses{k} = string(regexp(char(formulas(k)), '\<[A-Z]+\>', 'match'));
end
affected = ismember(ids, changed);
found = true;
while found
    found = false;
    for k = find(~affected)
        if any(ismember(uses{k}, [changed ids(affected)]))
            affected(k) = true;
            found = true;
        end
    end
end

pending = find(affected & ~ismember(ids, changed));
order = strings(1, 0);
while ~isempty(pending)
    next = 1;
    for k = 1:numel(pending)
        others = ids(pending([1:k-1 k+1:end]));
        if ~any(ismember(uses{pending(k)}, others))
            next = k;
            break
        end
    end
    order(end+1) = ids(pending(next)); %#ok<AGROW>
    pending(next) = [];
end
end
