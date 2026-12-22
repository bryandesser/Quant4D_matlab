function setIf(component, value)
% component.Value = value (clipped to its limits) unless value is empty
if isempty(value)
    return
end
value = double(value);
if isprop(component, "Limits")
    value = min(max(value, component.Limits(1)), component.Limits(2));
end
component.Value = value;
end
