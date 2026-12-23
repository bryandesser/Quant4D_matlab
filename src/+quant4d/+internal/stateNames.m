function out = stateNames(kind, direction, value)
% Translate a name between this app and the analysis-state JSON shared with Python Quant4D.
%
% The JSON uses the Python app's names (it was written first); MATLAB's differ for the detector
% mode and the data type. Image window names are the same in both (Python's "Dfrn" became
% "Diffraction").
%
% Parameters:
%    kind (str) : "mode" or "dtype"
%    direction (str) : "toJson" (MATLAB name -> JSON name) or "fromJson"
%    value (str) : the name to translate; names without a translation are returned unchanged
%
% Returns:
%    out (string) : the translated name
%
% Example:
%    quant4d.internal.stateNames("mode", "toJson", "Annular")     % "AnnMod"

arguments
    kind (1,1) string {mustBeMember(kind, ["mode" "dtype"])}
    direction (1,1) string {mustBeMember(direction, ["toJson" "fromJson"])}
    value (1,1) string
end

switch kind
    case "mode"
        matlab = ["Preview" "Alignment" "Annular" "CoM" "DPC" "Virtual" "Custom"];
        json = ["PrvwMod" "AlignMod" "AnnMod" "CoMMod" "DPCMod" "VrApMod" "CustMod"];
    case "dtype"
        matlab = ["uint8" "int8" "uint16" "int16" "single" "int32" "uint32" "double" "int64" "uint64"];
        json = ["u1" "i1" "u2" "i2" "f4" "i4" "u4" "f8" "i8" "u8"];
end
if direction == "toJson"
    from = matlab; to = json;
else
    from = json; to = matlab;
end
k = find(from == value, 1);
if isempty(k)
    out = value;
else
    out = to(k);
end
end
