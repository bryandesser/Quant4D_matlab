function out = formatLabel(template, fields)
%FORMATLABEL Fill in the {fields} of an image label template.
%
%   out = quant4d.formatLabel("{mode} {inner}-{outer} {unit}", fields)
%
%   template : text with {name} placeholders
%   fields   : struct of the values (text or numbers); a placeholder with no field of that name is
%              left as it is written, so a typo shows in the label instead of failing the save
%
%   The same rule as Python Quant4D's callbacks.figure_export.formatLabel.
%
%   Example:
%      quant4d.formatLabel("{mode} at {voltage} kV", struct("mode", "Annular", "voltage", 300))
%      % "Annular at 300 kV"

    arguments
        template {mustBeTextScalar}
        fields (1,1) struct
    end
    out = string(template);
    names = regexp(out, "\{([A-Za-z_]\w*)\}", "tokens");
    for k = 1:numel(names)
        name = names{k}{1};
        if isfield(fields, name)
            value = fields.(name);
            if isnumeric(value) || islogical(value)
                value = string(num2str(value, "%g"));
            end
            out = replace(out, "{" + name + "}", string(value));
        end
    end
end
