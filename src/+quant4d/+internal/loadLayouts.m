function layouts = loadLayouts()
% The saved window layouts (MATLAB preference "Quant4D"/"Layouts")
layouts = struct();
if ispref("Quant4D", "Layouts")
    try
        layouts = jsondecode(char(getpref("Quant4D", "Layouts")));
    catch
        layouts = struct();
    end
end
if ~isstruct(layouts) || isempty(layouts)
    layouts = struct();
end
end
