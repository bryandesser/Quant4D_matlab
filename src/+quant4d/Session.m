classdef Session < handle
    % State shared by the Quant4D apps (main window, Settings, Import, Save/Export).
    %
    % `Quant4D` creates one Session at startup and registers each app on it. The apps read
    % and write the dataset, parameters, masks and image figures here instead of in their own
    % properties, and reach each other's components through `MainApp`, `SettingsApp`, `ImportApp`
    % and `ExportApp`. `EnabledChanged` tells the secondary windows to follow the main window's
    % enabled/disabled state (busy, progress bar, import preview).

    events
        EnabledChanged     % `enabled` changed; listeners enable/disable their window
    end

    properties (Access = public)
        MainApp                                                         % Quant4D : main window app
        SettingsApp                                                     % Quant4DSettings : Settings window app
        ImportApp                                                       % Quant4DImport : Import window app
        ExportApp                                                       % Quant4DExport : Save/Export window app
        enabled (1,1) logical = true                                    % bool : whether the app windows are enabled
    end

    properties (Dependent)
        data               % Imported dataset, may be moved to GPU
    end

    properties
        ringCacheBytes (1,1) double {mustBeNonnegative, mustBeFinite} = 96*1024^2
        analysis = struct  % Live profile and FFT tools, indexed by source and kind
    end

    properties (SetAccess = private)
        dataRevision (1,1) uint64 = 0
    end

    properties (Access = private)
        dataStorage
        fullPatterns = struct
        fullPatternBytes = 0
        roiPattern = []
    end

    % State that used to be properties of the single Quant4D app
    properties (Access = public)
        debug = false                                                   % bool : Debug mode. false to disable; else enables timers/tracers
        memfile                                                         % memmapfile : Memory map file of the imported dataset
        sys_constants                                                   % struct : Constants for system info that set at app startup
        tmp_variables                                                   % struct : Temporary global variables, e.g. for progress bar and import etc., should never be cleared
        dataset_parameters                                              % struct : Parameters of the current imported dataset; should be constants (except for data type conversion)
        common_parameters                                               % struct : Common parameters, should be cleared when a dataset is unloaded
        previous_values                                                 % struct : Previous values, should be cleared when a dataset is unloaded
        figures                                                         % struct : All figure windows excluding the Main UI
        image_axes                                                      % struct : All image axes
        images                                                          % struct : Arrays of raw data for the images/masks to be plotted/saved
        image_displays                                                  % struct : Image objects with modified contrast for display, e.g. by ``app.image_displays.(id) = imagesc(...)``
        annotations                                                     % struct : Image annotations on `axes` or `uiaxes`, excluding annotations on `figure` and `uifigure`
        masks                                                           % struct : Real and Diffraction space masks applied to data
        ui_groups                                                       % struct : Different groups of figures/axes/images; assigned just once at startup in create_other_windows()
        center = [0 0];                                                 % [int int] : Central beam absolute pixel coordinates
        center_rel = [0 0];                                             % [int int] : Relative position of center. [0 0] (when "Absolute" position) or center (when "Relative")
        diff_scale = 1;                                                 % double : Diffraction pixel scale. 1 (when in pixel) or mrad/px (when in mrad)
        real_scale = 1;                                                 % double : Real-space pixel scale. 1 (when in pixel) or nm/px (when in nm). Not implemented yet
        variable_nodes                                                  % struct : uitree nodes to display variables for users
        byte_size =  ...                                                % struct : size of each supported data type in bytes
                    struct("uint8", 1, ...                              
                           "int8", 1, ...
                           "uint16", 2, ...
                           "int16", 2, ...
                           "single", 4, ...
                           "int32", 4, ...
                           "uint32", 4, ...
                           "double", 8, ...
                           "int64", 8, ...
                           "uint64", 8);
    end

    methods

        function value = get.data(core)
            value = core.dataStorage;
        end

        function set.data(core, data)
            core.dataStorage = data;
            core.invalidateData()
        end

        function changed = zeroNonfinite(core)
            changed = false;
            if ~isempty(core.memfile)
                return
            end
            step = 2^20;
            for first = 1:step:numel(core.dataStorage)
                k = first:min(first+step-1, numel(core.dataStorage));
                block = core.dataStorage(k);
                invalid = ~isfinite(block);
                if quant4d.internal.gather(any(invalid))
                    block(invalid) = 0;
                    core.dataStorage(k) = block;
                    changed = true;
                end
            end
            if changed
                core.invalidateData()
            end
        end

        function invalidateData(core)
            core.dataRevision = core.dataRevision + 1;
            core.fullPatterns = struct;
            core.fullPatternBytes = 0;
            core.roiPattern = [];
            if isfield(core.images, "annular_images")
                core.images.annular_images = [];
            end
        end

        function result = diffractionPattern(core, weights, mode, full, reuseROI)
            if nargin < 5
                reuseROI = false;
            end
            if full && isfield(core.fullPatterns, mode)
                result = core.fullPatterns.(mode);
                return
            end
            if ~full && reuseROI && ~isempty(core.roiPattern) && ...
                    strcmp(mode, core.roiPattern.mode) && isequaln(weights, core.roiPattern.weights)
                result = core.roiPattern.result;
                return
            end
            result = quant4d.combineFrames(core.data, weights, mode);
            if full
                info = whos("result");
                if info.bytes + core.fullPatternBytes <= 16*1024^2
                    core.fullPatterns.(mode) = result;
                    core.fullPatternBytes = core.fullPatternBytes + info.bytes;
                end
            elseif reuseROI
                % Subpixel moves and mouse-up can have the same rasterized
                % selection. Keep only the last bounded result.
                info = whos("weights", "result");
                if sum([info.bytes]) <= 16*1024^2
                    core.roiPattern = struct("mode", mode, "weights", weights, "result", result);
                else
                    core.roiPattern = [];
                end
            end
        end

        function closeAnalysis(core, id)
            if nargin == 2
                ids = string(id);
            else
                ids = string(fieldnames(core.analysis)).';
            end
            for source = ids
                if isfield(core.analysis, source)
                    children = struct2cell(core.analysis.(source));
                    core.analysis = rmfield(core.analysis, source);
                    for k = 1:numel(children)
                        if isvalid(children{k})
                            delete(children{k})
                        end
                    end
                end
            end
        end

        function set_enabled(core, state)
            % Record the enabled state and tell the secondary windows
            %
            % Parameters:
            %    core (quant4d.Session)
            %    state (bool) : enable (true) or disable (false) the windows
            %
            % Returns:
            %    None

            core.enabled = logical(state);
            notify(core, "EnabledChanged")
        end

        function c = component(core, name)
            % Find a UI component by its name in whichever app owns it
            %
            % Parameters:
            %    core (quant4d.Session)
            %    name (str) : component name, e.g. "ImportPixelsX"
            %
            % Returns:
            %    c : the component
            %
            % Raises:
            %    Quant4D:unknownComponent : no registered app has a component with this name

            for owner = ["MainApp" "SettingsApp" "ImportApp" "ExportApp"]
                a = core.(owner);
                if ~isempty(a) && isvalid(a) && isprop(a, name)
                    c = a.(name);
                    return
                end
            end
            error("Quant4D:unknownComponent", "No Quant4D app has a component named '%s'.", name)
        end

        function close_all(core)
            % Delete the secondary apps and every window, e.g. when the main window closes
            %
            % Parameters:
            %    core (quant4d.Session)
            %
            % Returns:
            %    None

            % Runs as the main window's DeleteFcn: every step is tried on its own, so one window
            % that cannot be deleted leaves the others closed and raises no error from the DeleteFcn
            % (which would hide the error that made the app close, e.g. at startup)
            try core.closeAnalysis(); catch; end
            for owner = ["SettingsApp" "ImportApp" "ExportApp"]
                try
                    a = core.(owner);
                    if ~isempty(a) && isvalid(a)
                        delete(a)
                    end
                catch
                end
            end
            if isstruct(core.figures)
                figs = struct2cell(core.figures);
                for k = 1:numel(figs)
                    try
                        if isa(figs{k}, "handle") && isvalid(figs{k})
                            delete(figs{k})
                        end
                    catch
                    end
                end
            end
        end
    end
end
