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

    % State that used to be properties of the single Quant4D app
    properties (Access = public)
        debug = false                                                   % bool : Debug mode. false to disable; else enables timers/tracers
        data                                                            % array : Imported dataset, may be moved to GPU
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

    methods (Access = public)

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

            for owner = ["SettingsApp" "ImportApp" "ExportApp"]
                a = core.(owner);
                if ~isempty(a) && isvalid(a)
                    delete(a)
                end
            end
            if isstruct(core.figures)
                figs = struct2cell(core.figures);
                for k = 1:numel(figs)
                    if isa(figs{k}, "handle") && isvalid(figs{k})
                        delete(figs{k})
                    end
                end
            end
        end
    end
end
