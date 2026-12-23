function state = migrateState(state)
% An analysis state in the current schema (see Quant4D.capture_state); older schemas are converted
% here, one step per version.
%
% Parameters:
%    state (struct) : a decoded analysis state
%
% Returns:
%    state (struct) : the same state in schema `quant4d.internal.migrateState.SCHEMA`
%
% Raises:
%    Quant4D:state : no schema_version (not a session), or a newer schema than this app reads

SCHEMA = 1;
if ~isstruct(state) || ~isfield(state, "schema_version") || isempty(state.schema_version)
    error("Quant4D:state", "Not a Quant4D session (no schema_version)")
end
version = double(state.schema_version);
if version > SCHEMA
    error("Quant4D:state", "This session was saved by a newer Quant4D (schema %d); " + ...
        "this version reads schema %d and older.", version, SCHEMA)
end
if version < 1
    error("Quant4D:state", "Not a Quant4D session (schema %d)", version)
end
end
