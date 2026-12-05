function [code, text] = scanUnits(units)
%SCANUNITS Stored code and displayed text of a scan-step unit.
%
%   [code, text] = quant4d.scanUnits(units)
%   quant4d.scanUnits()  % lists all codes (first output) and texts (second)
%
%   Codes are py4DSTEM's spellings ("A" for Å); "pixels" means uncalibrated:
%   one probe position of the file. Unknown units are kept as given.

    codes = ["pixels" "pm" "A" "nm" "um"];
    texts = ["px" "pm" "Å" "nm" "µm"];
    if nargin == 0
        code = codes;
        text = texts;
        return
    end
    aliases = dictionary( ...
        ["pixels" "pixel" "px" "" "pm" "a" "å" "angstrom" "angstroms" "nm" "um" "µm" "μm" "micron"], ...
        ["pixels" "pixels" "pixels" "pixels" "pm" "A" "A" "A" "A" "nm" "um" "um" "um" "um"]);
    u = strtrim(string(units));
    if isKey(aliases, lower(u))
        code = aliases(lower(u));
    else
        code = u;
    end
    k = find(codes == code, 1);
    if isempty(k)
        text = code;
    else
        text = texts(k);
    end
end
