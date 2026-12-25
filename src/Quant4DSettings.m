classdef Quant4DSettings < matlab.apps.App

    % Used to locate and load the app's XML configuration file
    properties (Access = public, Constant)
        AppConfigFilename = './Quant4DSettings.xml'; % File path to the app configuration file containing component layout and settings
    end

    % Properties that correspond to app components
    properties (Access = public)
        Settings_Fig                    matlab.ui.Figure
        BlankTabGroup                   matlab.ui.container.TabGroup
        BlankTab                        matlab.ui.container.Tab
        MathTab                         matlab.ui.container.Tab
        MathGrid                        matlab.ui.container.GridLayout
        MathExampleGrid                 matlab.ui.container.GridLayout
        MathExample                     matlab.ui.control.Label
        MathHelpIcon                    matlab.ui.control.Image
        FormulaLabel                    matlab.ui.control.Label
        MathFormula                     matlab.ui.control.TextArea
        EvaluateGrid                    matlab.ui.container.GridLayout
        Evaluate                        matlab.ui.control.Button
        VariablesTab                    matlab.ui.container.Tab
        VariablesGrid                   matlab.ui.container.GridLayout
        VariablesTable                  matlab.ui.control.Table
        VariablesTree                   matlab.ui.container.Tree
        Settings_FigGrid                matlab.ui.container.GridLayout
        SettingsPanel                   matlab.ui.container.Panel
        SettingsGrid                    matlab.ui.container.GridLayout
        SettingsTabGroup                matlab.ui.container.TabGroup
        DisplayTab                      matlab.ui.container.Tab
        DisplayGrid                     matlab.ui.container.GridLayout
        DisplayDropDownGrid             matlab.ui.container.GridLayout
        ShowImageWindow                 matlab.ui.control.Button
        ImageLabel                      matlab.ui.control.Label
        DisplayImage                    matlab.ui.control.DropDown
        DisplayLock                     matlab.ui.control.StateButton
        ColormapLabel                   matlab.ui.control.Label
        DispColorMap                    matlab.ui.control.DropDown
        DispColorMapInvert              matlab.ui.control.StateButton
        ImageStatistics                 matlab.ui.control.TextArea
        HistogramGrid                   matlab.ui.container.GridLayout
        HistogramLog                    matlab.ui.control.StateButton
        HistogramAxes                   matlab.ui.control.UIAxes
        DispContrastsGrid               matlab.ui.container.GridLayout
        DisplayBrightnessReset          matlab.ui.control.Button
        DisplayBrightness               matlab.ui.control.Slider
        DisplayBrightnessSpinner        matlab.ui.control.Spinner
        DisplayContrastReset            matlab.ui.control.Button
        DisplayContrast                 matlab.ui.control.Slider
        DisplayContrastSpinner          matlab.ui.control.Spinner
        DisplayGammaReset               matlab.ui.control.Button
        DisplayGamma                    matlab.ui.control.Slider
        DisplayGammaSpinner             matlab.ui.control.Spinner
        ShowMaskWindow                  matlab.ui.control.Button
        DisplayMaskOpacitySlider        matlab.ui.control.Slider
        DisplayMaskOpacitySpinner       matlab.ui.control.Spinner
        WindowsTab                      matlab.ui.container.Tab
        WindowsTabGrid                  matlab.ui.container.GridLayout
        BandpassFilterPanel             matlab.ui.container.Panel
        BandpassFilterGrid              matlab.ui.container.GridLayout
        BandpassFilter                  matlab.ui.control.RangeSlider
        BandpassFilterHigh              matlab.ui.control.Spinner
        BandpassFilterLow               matlab.ui.control.Spinner
        BandpassUnits                   matlab.ui.control.DropDown
        ShowImageWindowsPanel           matlab.ui.container.Panel
        ShowImageWindowsGrid            matlab.ui.container.GridLayout
        ShowDiffractionWindow           matlab.ui.control.StateButton
        ShowDiffractionMaskWindow2      matlab.ui.control.StateButton
        ShowRealWindow                  matlab.ui.control.StateButton
        ShowRealMaskWindow2             matlab.ui.control.StateButton
        VectorSamplingGrid              matlab.ui.container.GridLayout
        DispVecFieldLabel               matlab.ui.control.Label
        DisplayVectorField              matlab.ui.control.DropDown
        DisplayVectorColor              matlab.ui.control.Button
        MomentWindowsGrid               matlab.ui.container.GridLayout
        ShowiCoMWindow                  matlab.ui.control.StateButton
        ShowdCoMWindow                  matlab.ui.control.StateButton
        ShowColorWheelWindow            matlab.ui.control.StateButton
        ShowCoMPhaseMagnitudeWindow     matlab.ui.control.StateButton
        ShowCoMPhaseWindow              matlab.ui.control.StateButton
        ShowCoMMagnitudeWindow          matlab.ui.control.StateButton
        ShowCoMYWindow                  matlab.ui.control.StateButton
        ShowCoMXWindow                  matlab.ui.control.StateButton
        MomentWindowsLabel              matlab.ui.control.Label
        RealSpaceWindowsLabel           matlab.ui.control.Label
        DiffractionWindowsLabel         matlab.ui.control.Label
        WindowResizePanel               matlab.ui.container.Panel
        WindowResizeGrid                matlab.ui.container.GridLayout
        WindowResizeTabGroup            matlab.ui.container.TabGroup
        DiffractionTab                  matlab.ui.container.Tab
        DiffractionTabGrid              matlab.ui.container.GridLayout
        DiffractionWindowPanel          matlab.ui.container.Panel
        DiffractionWindowGrid           matlab.ui.container.GridLayout
        DiffractionAxesGrid             matlab.ui.container.GridLayout
        ShowDiffractionAxes             matlab.ui.control.StateButton
        ReverseDiffractionX             matlab.ui.control.StateButton
        ReverseDiffractionY             matlab.ui.control.StateButton
        RotateDiffraction               matlab.ui.control.DropDown
        WEditFieldLabel                 matlab.ui.control.Label
        SetDiffractionWindowWidth       matlab.ui.control.NumericEditField
        HEditFieldLabel                 matlab.ui.control.Label
        SetDiffractionWindowHeight      matlab.ui.control.NumericEditField
        SetDiffractionWindow            matlab.ui.control.Button
        SetAllDiffractionWindows        matlab.ui.control.Button
        DiffractionScaleBar             matlab.ui.control.CheckBox
        DiffractionScaleSettingLabel    matlab.ui.control.Label
        DiffractionScaleSetting         matlab.ui.control.NumericEditField
        DiffractionScaleUnits           matlab.ui.control.DropDown
        RealspaceTab                    matlab.ui.container.Tab
        RealspaceTabGrid                matlab.ui.container.GridLayout
        RealWindowPanel                 matlab.ui.container.Panel
        RealWindowGrid                  matlab.ui.container.GridLayout
        RealAxesGrid                    matlab.ui.container.GridLayout
        ShowRealAxes                    matlab.ui.control.StateButton
        ReverseRealX                    matlab.ui.control.StateButton
        ReverseRealY                    matlab.ui.control.StateButton
        RotateReal                      matlab.ui.control.DropDown
        HEditField_2Label               matlab.ui.control.Label
        SetRealWindowHeight             matlab.ui.control.NumericEditField
        SetRealWindow                   matlab.ui.control.Button
        SetAllRealWindows               matlab.ui.control.Button
        WEditField_2Label               matlab.ui.control.Label
        SetRealWindowWidth              matlab.ui.control.NumericEditField
        RealScaleBar                    matlab.ui.control.CheckBox
        RealScanStepLabel               matlab.ui.control.Label
        RealScanStep                    matlab.ui.control.NumericEditField
        RealScanUnits                   matlab.ui.control.DropDown
        InfoTab                         matlab.ui.container.Tab
        InfoGrid                        matlab.ui.container.GridLayout
        DatasetInfoTextAreaLabel        matlab.ui.control.Label
        DatasetInfo                     matlab.ui.control.TextArea
    end

    % Shared state (see `quant4d.Session`) and the listener that follows its enabled state
    properties (Access = public)
        core                            quant4d.Session
        EnabledListener                 event.listener
        VariablesWindow                                                 % uifigure of Debug > Show All Variables
    end

    methods (Access = public)

        function set_optional_tab(app, tab, show)
            parent = app.BlankTabGroup;
            if show
                parent = app.SettingsTabGroup;
            end
            if tab.Parent == parent
                return
            end
            if ~show && app.SettingsTabGroup.SelectedTab == tab
                app.SettingsTabGroup.SelectedTab = app.DisplayTab;
            end

            if tab ~= app.MathTab
                show_variables_window(app, show)
                return
            end
            names = {"MathTab", "MathGrid", "MathExampleGrid", "MathExample", "MathHelpIcon", ...
                "FormulaLabel", "MathFormula", "EvaluateGrid", "Evaluate"};
            source = cellfun(@(name) app.(name), names, "UniformOutput", false);

            % Make the page in its destination group. The App Designer peer
            % keeps the old header when an existing tab changes parent.
            page = uitab(parent, Title=tab.Title);
            destination = cell(size(source));
            destination{1} = page;
            for k = 2:numel(source)
                control = source{k};
                owner = find(cellfun(@(item) isequal(item, control.Parent), source), 1);
                destination{k} = rebuild_control(control, destination{owner});
            end
            for k = 1:numel(names)
                app.(names{k}) = destination{k};
            end
            delete(tab)
            drawnow nocallbacks

            function copy = rebuild_control(control, owner)
                switch class(control)
                    case 'matlab.ui.container.GridLayout'
                        copy = uigridlayout(owner, [numel(control.RowHeight), numel(control.ColumnWidth)]);
                        attributes = {'RowHeight', 'ColumnWidth', 'Padding', 'RowSpacing', 'ColumnSpacing'};
                    case 'matlab.ui.control.Label'
                        copy = uilabel(owner);
                        attributes = {'Text', 'Interpreter', 'HorizontalAlignment'};
                    case 'matlab.ui.control.Image'
                        copy = uiimage(owner);
                        attributes = {'ImageSource', 'Tooltip'};
                    case 'matlab.ui.control.TextArea'
                        copy = uitextarea(owner);
                        attributes = {'Value'};
                    case 'matlab.ui.control.Button'
                        copy = uibutton(owner);
                        attributes = {'Text', 'ButtonPushedFcn'};
                    case 'matlab.ui.container.Tree'
                        copy = uitree(owner);
                        selected = rebuild_nodes(control, copy, control.SelectedNodes);
                        if ~isempty(selected)
                            copy.SelectedNodes = selected;
                        end
                        attributes = {'SelectionChangedFcn'};
                    case 'matlab.ui.control.Table'
                        copy = uitable(owner);
                        attributes = {'Data', 'RowName', 'ColumnName', 'ColumnWidth'};
                end
                set(copy, attributes, get(control, attributes))
                if isa(owner, "matlab.ui.container.GridLayout")
                    copy.Layout.Row = control.Layout.Row;
                    copy.Layout.Column = control.Layout.Column;
                end
            end

            function selected = rebuild_nodes(sourceParent, targetParent, selection)
                selected = [];
                for child = reshape(sourceParent.Children, 1, [])
                    node = uitreenode(targetParent, Text=child.Text, NodeData=child.NodeData, Icon=child.Icon);
                    if isequal(child, selection)
                        selected = node;
                    end
                    selectedChild = rebuild_nodes(child, node, selection);
                    if ~isempty(selectedChild)
                        selected = selectedChild;
                    end
                end
            end
        end

        function show_variables_window(app, show)
            % Debug > Show All Variables: a window of its own with the variable tree above
            % and the selected value below. (A table added to the Settings window after it
            % opens is never drawn, wherever it is placed, so this is not a Settings tab.)
            % The window is made new each time it is shown and deleted when hidden.
            if ~isempty(app.VariablesWindow) && isvalid(app.VariablesWindow)
                delete(app.VariablesWindow)
            end
            app.VariablesWindow = [];
            app.core.variable_nodes = struct();         % the old nodes go with the old tree
            if ~show
                return
            end
            S = app.Settings_Fig.Position;
            w = uifigure("Name", "Variables", "Position", [S(1) + S(3) + 8, S(2), 420, S(4)], ...
                "Icon", quant4d.windowIcon("settings"), ...
                "CloseRequestFcn", @(~, ~) variables_window_closed(app));
            if isprop(app.Settings_Fig, "Theme") && ~isempty(app.Settings_Fig.Theme)
                try
                    theme(w, app.Settings_Fig.Theme)
                catch
                end
            end
            grid = uigridlayout(w, [2 1], "RowHeight", {'1x', '1x'}, "ColumnWidth", {'1x'});
            tree = uitree(grid, "SelectionChangedFcn", @(~, event) app.variable_viewer(event));
            tree.Layout.Row = 1; tree.Layout.Column = 1;
            table = uitable(grid, "ColumnName", {'Value'}, "ColumnWidth", {'1x'});
            table.Layout.Row = 2; table.Layout.Column = 1;
            app.VariablesWindow = w; app.VariablesTree = tree; app.VariablesTable = table;
            drawnow
        end

        function variables_window_closed(app)
            % Closing the Variables window is the same as unticking Debug > Show All Variables
            show_variables_window(app, false)
            menu = app.core.MainApp.debugShowAllVariablesMenu;
            if isvalid(menu)
                menu.Checked = "off";
            end
        end

        function enabled_changed(app)
            % Enable/disable this window like the main window does
            %
            % Parameters:
            %    app (Quant4DSettings)
            %
            % Returns:
            %    None

            app.SettingsPanel.Enable = matlab.lang.OnOffSwitchState(app.core.enabled);
        end

        function show_bandpass(app)
            % Stored limits (Fourier pixels) on the slider, and on the spin boxes in the chosen
            % unit; a unit that needs a calibration that is not there falls back to px
            if isempty(app.core.dataset_parameters) || ~isfield(app.core.common_parameters, "bandpass")
                return
            end
            f = app.core.MainApp.bandpass_scale();
            if isempty(f)
                app.BandpassUnits.Value = 'px';
                f = 1;
            end
            kmax = app.core.MainApp.bandpass_max();
            band = min(max(app.core.common_parameters.bandpass, 0), kmax);
            app.core.common_parameters.bandpass = band;
            app.BandpassFilter.Limits = [0 kmax];
            app.BandpassFilter.Value = band;
            spinners = [app.BandpassFilterLow; app.BandpassFilterHigh];
            if app.BandpassUnits.Value == "px"
                set(spinners, "ValueDisplayFormat", "%.0f", "Step", 1)
            else
                set(spinners, "ValueDisplayFormat", "%.4g", "Step", max(f, 1e-4))
            end
            set(spinners, "Limits", [0 kmax*f])
            set(spinners, {"Value"}, {band(1)*f; band(2)*f})
        end

        function real_scan_step_changed(app)
            % The loaded data's scan step was edited in Settings > Windows > Real-space
            if isempty(app.core.dataset_parameters)
                return
            end
            d = app.core.dataset_parameters;
            units = string(app.RealScanUnits.Value);
            if units == "pixels"
                step = d.frames_sampling;      % uncalibrated: one position of the file per sampling step
                app.RealScanStep.Value = step;
            else
                step = app.RealScanStep.Value;
            end
            app.RealScanStep.Enable = units ~= "pixels";
            app.core.dataset_parameters.scan_step = step;
            app.core.dataset_parameters.scan_units = units;
            app.core.dataset_parameters.scan_step_file = step / max(1, d.frames_sampling);
            app.DatasetInfo.Value = app.core.MainApp.get_import_info();
            app.core.MainApp.refresh_scale_bars("Real")
            show_bandpass(app)                 % 1/Å and mrad of the bandpass filter follow the step
            app.core.MainApp.refresh_real_roi_numbers()    % the ROI flap's Calibrated units box and link
        end

        function show_diffraction_scale(app)
            % Settings > Windows > Diffraction > Scale: the main window's mrad/px, in the unit chosen
            % (px: 1, not editable, like an uncalibrated real-space scan step)
            unit = string(app.DiffractionScaleUnits.Value);
            f = 1;
            if unit == "invA"
                f = app.core.MainApp.inverse_angstrom_per_mrad();
                if isempty(f), f = 1; end
            end
            if unit == "invA"
                app.DiffractionScaleSetting.ValueDisplayFormat = '%.6f';
            else
                app.DiffractionScaleSetting.ValueDisplayFormat = '%.4f';
            end
            if unit == "px"
                app.DiffractionScaleSetting.Value = 1;
            else
                app.DiffractionScaleSetting.Value = app.core.MainApp.mradPx.Value * f;
            end
            app.DiffractionScaleSetting.Enable = unit ~= "px";
        end

        function diffraction_scale_unit_changed(app)
            % The Scale unit sets the unit of every detector value: pixels for px, mrad otherwise
            if app.DiffractionScaleUnits.Value == "invA" && isempty(app.core.MainApp.inverse_angstrom_per_mrad())
                app.DiffractionScaleUnits.Value = 'mrad';      % no voltage yet: 1/Å needs one
            end
            show_diffraction_scale(app)
            detector_coordinates_callbacks(app, struct("Source", app.DiffractionScaleUnits, ...
                "EventName", "ValueChanged"));
            app.core.MainApp.refresh_scale_bars("Diffraction")
        end

        function unit = detector_coordinate_unit(app)
            if app.DiffractionScaleUnits.Value == "px"
                unit = "px";
            else
                unit = "mrad";
            end
        end

        function plot_image(app, event, id, reuseGraphics)
            % Generic function for plotting an image on a given axis with brightness/contrast/gamma values
            %
            % Parameters:
            %    app (Quant4DSettings)
            %    event (event.EventData)
            %    id (str) : image identification string
            %    reuseGraphics (logical) : update existing images during ROI moves
            %
            % Returns:
            %    None

            if nargin < 4
                reuseGraphics = false;
            end
            % Special case for plotting the color wheel
            if id == "ColorWheel"
                plot_colorwheel();
            end

            % get axis and user_data
            ax = app.core.image_axes.(id);
            user_data = ax.UserData;

            imageTag = "Image "+user_data.space+" "+user_data.type;

            % Abort if image not yet ready
            if ~isfield(app.core.images, id) || isempty(app.core.images.(id))
                delete(findobj(ax, "Tag", imageTag))
                if isequal(id, app.DisplayImage.Value)
                    app.ImageStatistics.Value = ax.UserData.name;
                end
                app.core.MainApp.update_line_scan(id, [])
                app.core.MainApp.refresh_image_analysis(id, false)
                return;
            end

            % Raw array is column-major; transposed to row-major `im`
            im = double(app.core.images.(id).');

            % special case for color mixing custom masks
            if strcmp(app.core.MainApp.Mode.Value, "Custom") && strcmp(app.core.MainApp.CustomDetectorInterMask.Value, "Color Mix")
                % otherwise take over the image with a color mix
                switch id
                    case "Real"
                        % Zeros if no masks yet
                        if ~isfield(app.core.masks,'CustomColorMix')
                            im = zeros(fliplr(app.core.dataset_parameters.n_frames), app.core.dataset_parameters.data_type);
                        else
                            im = app.core.images.RealColorMix;
                        end
                    case "DiffractionMask"
                        % Zeros if no masks yet
                        if ~isfield(app.core.masks,'CustomColorMix')
                            im = zeros(fliplr(app.core.dataset_parameters.n_pixels), app.core.dataset_parameters.data_type);
                        else
                            im = app.core.masks.CustomColorMix;
                        end
                end
            end

            % Put usable values in `image_stats` for statistics
            image_stats = im(~(isnan(im) | isinf(im)));

            % Make `image_stats` NaN if no usable values
            if isempty(image_stats)
                image_stats = NaN();
            end

            % Find maximum/minimum/range
            [image_min, image_max] = bounds(image_stats(:));
            image_range = image_max - image_min;
            
            % Brightness between -0.5 and 0.5; Contrast between -Inf and 0.5
            image_brightness = (user_data.brightness-50)/100;
            image_contrast = log2(max(double(eps("single")), user_data.contrast/50))/2;
            
            % Display limits from brightness/contrast; have the same magnitude to the raw image `im`
            image_low = image_min - (image_brightness - image_contrast)*image_range;
            image_high = image_max - (image_brightness + image_contrast)*image_range;
            
            % Normalize image, and apply display thresholds; `im_norm` is always between 0 and 1
            if image_high == image_low && image_high <= 1 && image_high >= 0
                % If display limits are both 1 or 0, then no rescale (e.g. `im` is all 1 or 0)
                im_norm = im;

            elseif image_high > image_low
                % Normal case for upper limit > lower limit, just apply the limits than rescale
                im_norm = rescale(im, "InputMin", image_low, "InputMax", image_high);
            
            else
                % Display limits are too close or identical, then make
                % `im_norm` binary; If limits are NaN, make them 0.5
                im_norm = (image_high + image_low)/2;
                im_norm(isnan(im_norm)) = 0.5;
                image_high = im_norm;
                image_low = im_norm;
                im_norm = double(im > im_norm);
            end
            
            valid = isfinite(im);
            if ismatrix(im)
                im_norm(~valid) = 0;
            end
            colors = im_norm.^user_data.gamma;
            backgroundId = id+"Background";
            reuseGraphics = reuseGraphics && isfield(app.core.image_displays, id) && ...
                isfield(app.core.image_displays, backgroundId) && ...
                isgraphics(app.core.image_displays.(id), "image") && ...
                isgraphics(app.core.image_displays.(backgroundId), "patch");
            if reuseGraphics
                im_display = app.core.image_displays.(id);
                reuseGraphics = im_display.Parent == ax && isequal(size(im_display.CData), size(colors));
            end
            if reuseGraphics
                if ~isequaln(im_display.CData, colors)
                    im_display.CData = colors;
                end
            else
                delete(findobj(ax, "Tag", imageTag))
                im_display = imagesc(ax, colors, "ContextMenu", ax.ContextMenu, "Tag", imageTag);
                % Keep a background behind the AlphaData-shaded image.
                background = fill(ax, [0.5 ax.XLim(2) ax.XLim(2) 0.5], ...
                    [0.5 0.5 ax.YLim(2) ax.YLim(2)], "k", ...
                    "ContextMenu", ax.ContextMenu, "Tag", imageTag);
            end

            alpha = 1;
            % Plot mask opacity on non-mask/non-preview image
            if ~ismember(user_data.type, ["Mask" "Preview"])
                mask = app.core.images.(user_data.space+"Mask")';
                alpha = (1-user_data.mask_opacity/100)*(1-logical(mask))+logical(mask);
            end
            
            if ismatrix(im)
                alpha = alpha.*valid;
            end

            % Shade CoM/DPC Phase with Magnitude
            if id == "CoMPhMag"
                alpha = alpha.*app.core.images.CoMMagNorm';
            end
            
            if ~reuseGraphics || ~isequaln(im_display.AlphaData, alpha)
                im_display.AlphaData = alpha;
            end

            if ~reuseGraphics
                % Keep the image and its background beneath the annotations.
                ax.Children = [setdiff(ax.Children,[im_display; background],'stable'); im_display; background];
                app.core.image_displays.(id) = im_display;
                app.core.image_displays.(backgroundId) = background;
                plot_vector_field();
                app.core.MainApp.draw_scale_bar(id)
            end
            app.core.MainApp.update_line_scan(id, app.core.images.(id).')
            app.core.MainApp.refresh_image_analysis(id, false)
            
            % Only update statistics if not in changing Event AND it is the "selected" image
            if isequal(id, app.DisplayImage.Value) && app.core.MainApp.is_static_event(event)
                update_display_image_stats();
            end

            %%% Sub functions
            % Function to update image statistics
            function update_display_image_stats()
                debug_time = tic;
                
                % Get Histogram axis
                hist_ax = app.HistogramAxes;

                % Update histogram; skip if image unchanged
                if app.core.MainApp.is_different_to_previous('image_stats', image_stats)
                    
                    % Warn if NaNs/Infs are present
                    if numel(im) ~= numel(image_stats)
                        nanwarn = "Contains NaN/Inf";
                    else
                        nanwarn = "";
                    end

                    % Update ImageStatistics display panel text
                    app.ImageStatistics.Value = ...
                        sprintf('min:% -14.7g avg:% -14.7g\nmax:% -14.7g std:% -14.7g\nsum:% -14.7g %s', ...   % laid out as in Python
                        image_min, mean(image_stats, "all"), image_max, std(image_stats, 1, "all"), ...      % population std, as numpy
                        sum(image_stats, "all",'omitnan'), nanwarn);

                    % Delete any previous histogram
                    delete(findobj(hist_ax, "Tag", "HistBars"))

                    % Generate an intensity histogram for the selected image
                    if isfinite(image_min) && isfinite(image_max) && image_max > image_min && isfinite(double(image_max) - double(image_min))
                        edges = linspace(double(image_min), double(image_max), 129);
                    else
                        edges = double(image_min(1)) + [-0.5 0.5];
                        if ~all(isfinite(edges))
                            edges = [0 1];
                        end
                    end
                    h = histogram(hist_ax, ...
                                  "BinEdges", edges, ...
                                  "BinCounts", histcounts(double(image_stats), edges), ...
                                  "FaceColor", [31 119 180]/255, ...   % matplotlib's C0, the Python version's bars
                                  "FaceAlpha", 1, ...
                                  "EdgeColor", "none", ...
                                  "ButtonDownFcn", @(src, evt) app.core.MainApp.histogram_clicked(src, evt), ...
                                  "Tag", "HistBars");

                    % Bars go to the bottom of the stack so the handles (gamma, low, high) stay reachable
                    hist_ax.Children = [hist_ax.Children(hist_ax.Children ~= h); h];

                    % Set histogram plot limits, with a 5% margin so the edges of the
                    % default display window (the data range) can be grabbed, as Python
                    if image_max > image_min
                        hist_ax.XLim = [image_min image_max] + [-1 1]*0.05*image_range;
                    else
                        hist_ax.XLim = [-Inf Inf];
                    end
                    
                    % Make sure upper limit is at least 1
                    hist_ax.YLim = [0.5 max([h.BinCounts*1.1, 1])];
                end

                % Update histogram annotations; skip if values unchanged
                if app.core.MainApp.is_different_to_previous('hist', {ax image_max image_min image_range image_high image_low user_data.gamma app.HistogramLog.Value})
                    % Update ROIs
                    % Draw ROI of range if not yet
                    if isempty(findobj(hist_ax, "Tag", "HistROI"))
                        app.core.annotations.hist.Box = drawrectangle(hist_ax, ...
                                                                 "Position", [1 1 1 1], ...
                                                                 "LineWidth", 1, ...
                                                                 "MarkerSize", eps(), ...
                                                                 "FaceAlpha", 0.1, ...
                                                                 "InteractionsAllowed", "translate");

                        app.core.annotations.hist.Hi = drawpoint(hist_ax, "Position",[1 1]);
                        app.core.annotations.hist.Lo = drawpoint(hist_ax, "Position",[1 1]);

                        % Gamma handle on the gamma curve, at the middle of the display
                        % window: drag it up/down to set gamma, as the Python version
                        app.core.annotations.hist.Gamma = drawpoint(hist_ax, ...
                                                               "Position", [1 1], ...
                                                               "Color", [1 0.84 0], ...
                                                               "Label", "γ", ...
                                                               "LabelVisible", "hover");
                        
                        % add listeners
                        addlistener([app.core.annotations.hist.Box, ...
                                     app.core.annotations.hist.Lo, ...
                                     app.core.annotations.hist.Hi], ...
                                    "MovingROI", @move_histogram_high_low);
                        user_data.Move = addlistener([app.core.annotations.hist.Box, ...
                                                      app.core.annotations.hist.Lo, ...
                                                      app.core.annotations.hist.Hi], ...
                                                     "ROIMoved", @move_histogram_high_low);
                        addlistener(app.core.annotations.hist.Gamma, "MovingROI", @(src, evt) app.core.MainApp.move_histogram_gamma(src, evt));
                        addlistener(app.core.annotations.hist.Gamma, "ROIMoved", @(src, evt) app.core.MainApp.move_histogram_gamma(src, evt));

                        % Double-click the histogram (or its handles) to reset brightness,
                        % contrast and gamma, as the Python version
                        addlistener([app.core.annotations.hist.Box, ...
                                     app.core.annotations.hist.Lo, ...
                                     app.core.annotations.hist.Hi, ...
                                     app.core.annotations.hist.Gamma], ...
                                    "ROIClicked", @(src, evt) app.core.MainApp.histogram_clicked(src, evt));
                        hist_ax.ButtonDownFcn = @(src, evt) app.core.MainApp.histogram_clicked(src, evt);
                        
                        % set parameters
                        set([app.core.annotations.hist.Box, ...
                             app.core.annotations.hist.Lo, ...
                             app.core.annotations.hist.Hi, ...
                             app.core.annotations.hist.Gamma], ...
                            "Deletable", false, ...
                            "UserData", user_data, ...
                            "Tag", "HistROI")
                    end

                    % Save current display limits to ROIs
                    app.core.annotations.hist.Box.UserData = {ax image_max image_min image_range image_high image_low};

                    % Update ROIs if not called from them
                    if ~ismember(event.Source, [app.core.annotations.hist.Box app.core.annotations.hist.Lo app.core.annotations.hist.Hi app.core.annotations.hist.Gamma])
                        move_histogram_high_low(event.Source, event);
                    end

                    % Update other annotations
                    delete(findobj(hist_ax, "Tag", "HistAnnot"))
                    
                    % Gamma line
                    x = linspace(image_low,image_high,100);
                    y = ((x-image_low)/(image_high-image_low)).^user_data.gamma.*diff(hist_ax.YLim) + hist_ax.YLim(1);
                    app.core.annotations.hist.gamCrv = plot(hist_ax, ...
                                                       x, y, ...
                                                       "Color", "k", ...
                                                       "PickableParts", "none", ...
                                                       "Tag", "HistAnnot");

                    % Its handle sits on the curve at the middle of the window
                    app.core.MainApp.place_gamma_handle(image_low, image_high, user_data.gamma)
                    
                    % Print display limits on the histogram
                    app.core.annotations.hist.note = text(hist_ax, ...
                                                     0.02, 0.96, ...
                                                     sprintf('Hi:% -.3g\nLo:% -.3g', image_high, image_low), ...
                                                     "VerticalAlignment", "top", ...
                                                     "BackgroundColor", "w", ...
                                                     "Units", "normalized", ...
                                                     "FontName", "FixedWidth", ...
                                                     "FontWeight", "bold", ...
                                                     "FontSize", 11, ...
                                                     "PickableParts", "none", ...
                                                     "Tag", "HistAnnot");
                    app.core.annotations.hist.note.BackgroundColor(4) = 0.7;
                end

                app.core.MainApp.debug_toc(event, "", debug_time)

                % Sub function for ROI update
                function move_histogram_high_low(source, event)
                    if isprop(event,'CurrentPosition')
                        position = event.CurrentPosition;
                    end
                    
                    % Get preset values
                    hist_annotation = app.core.annotations.hist;
                    hist_ax = app.HistogramAxes;
                    [i_ax, i_max, i_min, i_range, i_hi, i_lo] = deal(hist_annotation.Box.UserData{:});
                    y_lim = hist_ax.YLim;

                    switch source
                        case hist_annotation.Box
                            i_lo = position(1);
                            i_hi = position(1) + position(3);

                        case hist_annotation.Lo
                            i_lo = position(1);

                        case hist_annotation.Hi
                            i_hi = position(1);
                    end
                    
                    % Sort out upper/lower limits
                    i_hi = max(i_lo,i_hi);
                    i_lo = min(i_lo,i_hi);
                    
                    % Find mid-height of the histogram, log- or linear-scale
                    if app.HistogramLog.Value
                        ymid = sqrt(prod(y_lim));
                    else
                        ymid = mean(y_lim);
                    end
                    
                    % Update ROI
                    set([hist_annotation.Box, ...
                         hist_annotation.Hi, ...
                         hist_annotation.Lo], ...
                        {"Position"}, ...
                        {[i_lo, y_lim(1), i_hi-i_lo, y_lim(2)-y_lim(1)]; ...
                         [i_hi ymid]; ...
                         [i_lo ymid]})
                    
                    % Limit ROI translating area
                    drawing_area = [hist_ax.XLim(1), ymid, diff(hist_ax.XLim), 0];
                    
                    if any(isinf(drawing_area))
                        drawing_area = "auto";
                    end

                    set([hist_annotation.Box, ...
                         hist_annotation.Hi, ...
                         hist_annotation.Lo], ...
                        "DrawingArea", drawing_area, ...
                        "Visible", app.DisplayContrast.Enable)

                    % The gamma handle follows the middle of the window
                    if isfield(hist_annotation, "Gamma") && isvalid(hist_annotation.Gamma)
                        app.core.MainApp.place_gamma_handle(i_lo, i_hi, i_ax.UserData.gamma)
                    end
                    
                    % Update UI and image if called from ROIs
                    if ismember(source,[hist_annotation.Box, hist_annotation.Hi, hist_annotation.Lo])
                        i_ax.UserData.brightness = clip(double(50+(i_max+i_min-i_hi-i_lo)/2/i_range*100),0,100);
                        i_ax.UserData.contrast = clip(double(2^((i_max-i_min-i_hi+i_lo)/2/i_range*2)*50),0,100);
                        display_callbacks(app, event);
                    end
                end
            end

            % Function to plot a vector field image over top of the DPC or CoM images (either magnitude, angle, or combination)
            function plot_vector_field()
                delete(findobj(ax, "Tag", "VectorField"))
                vec = user_data.vector_field;
                
                if ~vec || ~ismember(app.core.MainApp.Mode.Value, ["CoM", "DPC"])
                    return;
                end
                
                % Plot vector arrows over the selected image
                app.core.annotations.vector_field.(id) = quiver(ax, ...
                                                           1:vec:app.core.dataset_parameters.n_frames(1), ...    % x location
                                                           1:vec:app.core.dataset_parameters.n_frames(2), ...    % y location
                                                           app.core.images.CoMX(1:vec:end, 1:vec:end)'./vec, ... % u component
                                                           app.core.images.CoMY(1:vec:end, 1:vec:end)'./vec, ... % v component
                                                           1, ...                                           % scale
                                                           "Color", user_data.vector_color, ...
                                                           "LineWidth", 1.5, ...
                                                           "Tag", "VectorField");
            end

            % Function to plot color wheel
            function plot_colorwheel()
                % clear the axis
                cla(app.core.image_axes.ColorWheel)
                
                % Make ColorWheel for DPC/CoM imaging - this color
                % scheme will stay constant for all DPC/CoM images
                % regardless of their individual parameters like scan
                % or detector rotation for consistency
                width = 512; 
                r = width/2;
                
                [ygrid, xgrid] = meshgrid(1 - r : r);
                
                % Get atan() from -180 to 180
                colorwheel = atan2d(ygrid, xgrid);
                
                % shift the negative values of atan() up by 360
                app.core.images.ColorWheel = (colorwheel) .* (colorwheel >= 0) + ...
                                        (colorwheel + 360) .* (colorwheel < 0);

                % mask the color wheel to make it a circle
                app.core.images.ColorWheelMask = xgrid.^2 + ygrid.^2 < r^2;
                axis(app.core.image_axes.ColorWheel,[0, width+1, 0, width+1]);
                app.core.image_axes.ColorWheel.UserData.mask_opacity = 100;
            end
        end

        function to_update = to_update_image(app, event)
            % Function to determine whether to update images. Return
            % true if any: 1) `app.core.MainApp.CalculationPolicy` is 2
            % (active update) OR 2) `app.core.MainApp.CalculationPolicy` is 1
            % (reduced) and not when changing OR 3) is a manual update
            % (from update buttons or detector mode change)
            %
            % Parameters:
            %    app (Quant4DSettings)
            %    event (event.EventData)
            %
            % Returns:
            %    to_update (bool) : Whether or not image(s) should be updated at the time of calling based on the calculation policy and current user interactions

            calc = app.core.MainApp.CalculationPolicy;
            to_update = calc == 2 || ...
                        (calc && app.core.MainApp.is_static_event(event)) || ...
                        event.Source == app.core.MainApp.UpdateImages || ...
                        event.Source == app.core.MainApp.Mode;
        end

        function kept = swap_xy(app, event, ask)
            % File > Dataset Operations > Swap Diffraction X/Y or Swap Real-space X/Y.
            %
            % A square detector's patterns are transposed, and its alignment, detectors and masks
            % with them; Alignment mode asks whether the transmitted beam is still right. For
            % other detectors the two sizes are exchanged and the data read that way, for sizes
            % entered the wrong way round, and the beam is aligned again. As the Python version.
            %
            % Parameters:
            %    app (Quant4DSettings)
            %    event : its Source is the menu entry
            %    ask (bool) : ask about the beam; false keeps the analysis (default true)
            %
            % Returns:
            %    kept (bool) : the analysis was kept

            if nargin < 3
                ask = true;
            end
            kept = false;
            keep = [];
            main = app.core.MainApp;
            main.pause_undo(true)                   % no snapshot half way through
            cleanup = onCleanup(@() main.pause_undo(false)); %#ok<NASGU>
            d = app.core.dataset_parameters;
            if event.Source == main.SwapRealspaceXYMenu
                % Delete all Real-space ROIs;
                delete(findobj(app.core.ui_groups.real_axes, "Tag",'Real-space ROI'));
                app.core.common_parameters.transmitted_beam_init = true;
                n = [prod(d.n_pixels) d.n_frames];
                app.core.data = reshape(permute(reshape(app.core.data, n), [1 3 2]), n(1), []);
                for f = ["n_frames" "n_frames_total" "frames_start"]
                    app.core.dataset_parameters.(f) = fliplr(d.(f));
                end
            else
                note = "";
                if diff(d.n_pixels) == 0
                    keep = main.capture_state(["calibration" "annular" "virtual" "custom" "mode"]);
                    keep = quant4d.internal.transposeDiffractionState(keep);
                    % (only what the band-pass needs: the detector would turn the data back)
                    keep.dataset = struct("import", struct("scan", reshape(double(d.n_frames), 1, [])));
                    formulas = main.axis_formulas(keep.custom.masks);
                    if ~isempty(formulas)
                        note = newline + newline + "The formula of mask " + strjoin(formulas, ", ") + ...
                            " uses positions along the axes and was not changed: check it.";
                    end
                end
                swap_diffraction_data(app)
            end

            % Re-prepare the imported data (Alignment, as after an import)
            app.core.ImportApp.import_callbacks(event)
            app.DatasetInfo.Value = main.get_import_info();
            if isempty(keep)
                return
            end

            fresh = main.capture_state("calibration");
            main.apply_state(keep, "calibration")          % the beam where it went
            kept = ~ask || startsWith(string(main.notification_dialog("quest", ...
                "The diffraction axes were swapped. Is the beam alignment still valid?" + note, ...
                "Swap Diffraction X/Y", ["Yes", "No. Align Again"])), "Yes");
            if ~kept
                main.apply_state(fresh, "calibration")     % as after an import
            end
            if ~isempty(keep.custom.masks)
                % the masks go with the patterns whatever the answer and the mode in use; they
                % are made in Custom mode
                custom = keep;
                custom.mode = quant4d.internal.stateNames("mode", "toJson", "Custom");
                for k = 1:numel(custom.custom.masks)
                    % a mask from a file is made again from its (transposed) image
                    custom.custom.masks{k}.loaded_mask = custom.custom.masks{k}.file_mask;
                end
                main.apply_state(custom, ["custom" "mode"])
            end
            if kept
                % back to the mode with the detectors swapped too
                main.apply_state(keep, ["annular" "virtual" "mode"])
            else
                fresh.mode = quant4d.internal.stateNames("mode", "toJson", "Alignment");
                main.apply_state(fresh, "mode")
            end
        end

        function swap_diffraction_data(app)
            % Swap the diffraction axes of the loaded data and of what describes them. The patterns
            % of a square detector are transposed (dataset_parameters.transposed); for others the
            % data stay as they are, read with the two sizes exchanged.
            d = app.core.dataset_parameters;
            if diff(d.n_pixels) == 0
                n = d.n_pixels;
                app.core.data = reshape(permute(reshape(app.core.data, n(1), n(2), []), [2 1 3]), prod(n), []);
                d.transposed = ~quant4d.internal.getfieldOr(d, "transposed", false);
            end
            for f = ["n_pixels" "n_pixels_total" "pixels_start"]
                d.(f) = fliplr(d.(f));
            end
            if isfield(d, "calibration") && ~isempty(d.calibration) && ~isempty(d.calibration.beam_xy)
                d.calibration.beam_xy = fliplr(d.calibration.beam_xy);
            end
            app.core.dataset_parameters = d;
        end
    end


    % Callbacks that handle component events
    methods

        % Code that executes after component creation
        function startup_function(app, core)
            % Register this app with the shared core and prepare its window
            %
            % Parameters:
            %    app (Quant4DSettings)
            %    core (quant4d.Session) : shared state of the Quant4D apps
            %
            % Returns:
            %    None

            arguments
                app
                core (1,1) quant4d.Session
            end

            app.core = core;
            core.SettingsApp = app;
            app.Settings_Fig.Visible = "off";
            
            % make sure slider ticks are off
            set(findobj(app.Settings_Fig,'Type','uirangeslider','-or','Type','uislider'),'MinorTicks',[])
            set(findobj(app.Settings_Fig,'Type','uirangeslider','-or','Type','uislider'),'MajorTicks',[])

            quant4d.fixIconPaths(app, fileparts(mfilename('fullpath')), "Quant4DSettings.xml")
            app.EnabledListener = addlistener(core, "EnabledChanged", @(~,~) enabled_changed(app));
        end

        % Close request function: Settings_Fig
        function close_request(app, event)
            % Parameters:
            %    app (Quant4DSettings)
            %
            % Returns:
            %    None

            app.Settings_Fig.Visible = "off";
        end

        % Value changed function: ReverseDiffractionX, 
        % ...and 7 other components
        function axis_direction_callbacks(app, event)
            % Function called when the user modifies the axis orientation
            % in diffraction or real space
            % 
            % Parameters:
            %    app (Quant4DSettings)
            %    event (event.EventData)
            %
            % Returns:
            %    None

            % Function to flip/rotate image axes
            debug_time = tic;

            % Space, "Real" or "Diffraction"
            space = event.Source.Tag;
            
            % For axis direction
            axis_direction = ["normal" "reverse"];
            
            % Get X/Y-axis direction and rotation options of diffraction/real-space
            reverse_x = struct('Diffraction', app.ReverseDiffractionX.Value, 'Real', app.ReverseRealX.Value);
            reverse_y = struct('Diffraction', app.ReverseDiffractionY.Value, 'Real', app.ReverseRealY.Value);
            rotate_view = struct('Diffraction', app.RotateDiffraction.Value, 'Real', app.RotateReal.Value);
            
            % Set axis directions and rotations of either diffraction or real-space images
            set(app.core.ui_groups.(lower(space)+"_axes"), ...
                "XDir", axis_direction(reverse_x.(space)+1), ...
                "YDir", axis_direction(reverse_y.(space)+1), ...
                'View', [rotate_view.(space), 90])

            % set state button icon color based on value
            for state_button = [app.ReverseDiffractionY, ...
                                app.ReverseDiffractionX, ...
                                app.ShowDiffractionAxes, ...
                                app.ReverseRealY, ...
                                app.ReverseRealX, ...
                                app.ShowRealAxes]
                app.core.MainApp.change_icon_background(state_button)
            end

            % The Import Preview shows diffraction patterns: same directions and rotation as Diffraction
            if space == "Diffraction"
                set(app.core.image_axes.Preview, ...
                    {"XDir" "YDir" 'View'}, ...
                    get(app.core.image_axes.Diffraction,{"XDir" "YDir" 'View'}));
            end

            % Sync ColorWheel with real-space axes direction
            if space == "Real"
                set(app.core.image_axes.ColorWheel, ...
                    {"XDir" "YDir" 'View'}, ...
                    get(app.core.image_axes.Real,{"XDir" "YDir" 'View'}));
            end
            
            % X/Y labels of axis annotations
            labels = struct('x', struct('Diffraction', "kx",'Real', "rx"), ...
                            'y', struct('Diffraction', "ky",'Real', "ry"));
            
            % Update axis annotations
            arrayfun(@(x) draw_axis_direction(app, x, space), app.core.ui_groups.(lower(space)+"_id"));

            % Scale bars follow the rotation and flips
            app.core.MainApp.refresh_scale_bars(space)

            app.core.MainApp.debug_toc(event, "", debug_time)

            function draw_axis_direction(app, id, space)
                % Internal function to draw the axis annotations; relies on
                % global variables (`labels`, `reverse_x`, `reverse_y`, and
                % `rotate_view`) from `axis_direction_callbacks`
                %
                % Parameters:
                %    app (Quant4DSettings)
                %    id (str): figure/axes/image id
                %    space (str): "Diffraction" or "Real" for the given `id`
                %
                % Returns:
                %    None
            
                fig = app.core.figures.(id);
                
                % Colors of X/Y axes
                color_x = "r";
                color_y = 'g';
                
                % Draw annotations on `figure`
                % delete(findall(fig,'-depth',2, "Tag",'AxeDir')) % Always delete old and draw new annotations
                if isempty(findall(fig,'-depth',2, "Tag",'AxeDir')) || ~isfield(fig.UserData, 'axis_annotation')
                    fig.UserData.axis_annotation = [];
                
                    % Draw scan directions on Diffraction images
                    if space == "Diffraction"
                        draw_axis_direction(app, id, "Real");
                    end
                
                    x_arrow = annotation(fig, "arrow");
                    x_text = annotation(fig, "textbox", "String", labels.x.(space));
                    y_arrow = annotation(fig, "arrow");
                    y_text = annotation(fig, "textbox", "String", labels.y.(space));
                
                    set([x_arrow, y_arrow], ...
                        "LineWidth", 1, ...
                        "HeadLength", 3, ...
                        "HeadWidth", 3, ...
                        "HeadStyle", "plain")
                
                    set([x_text, y_text], ...
                        "FontWeight", "bold", ...
                        "HorizontalAlignment", "center", ...
                        "VerticalAlignment", "middle")
                
                    set([x_arrow; y_arrow; x_text; y_text], ...
                        'Units', "pixels", ...
                        "PickableParts", "no", ...
                        "Tag", "AxeDir", ....
                        {"Color"}, {color_x; color_y; color_x; color_y})
                    
                    % Scan direction annotation at 5:8 for "Diffraction"
                    fig.UserData.axis_annotation = [x_arrow; y_arrow; x_text; y_text; fig.UserData.axis_annotation];
                    uistack(fig.UserData.axis_annotation,'bottom')
                end
                
                % Set annotation positions/directions
                %  `l`/`t`: length for arrow/total;
                %  `xy`: [arrow origin, arrow X, arrow Y, label X, label Y] positions
                l = 4;
                t = 12;
                xy = [-t -t; l -t; -t l; t -t; -t t];
                
                % Offset from bottom-left
                offset = 22;
                
                % X/Y flip
                xy_flip = 1 - [reverse_x.(space), reverse_y.(space)]*2;
                
                % Axes rotation (clockwise)
                R = app.core.MainApp.rotation_matrix(-rotate_view.(space));
                
                update_annotation_positions(fig.UserData.axis_annotation(1:4), offset*[1 1], xy.*xy_flip*R)
                set(fig.UserData.axis_annotation(1:4), "Visible",app.core.component("Show"+space+"Axes").Value)
                
                % Set scan directions on Diffraction patterns
                if space == "Diffraction"
                    l = 1;
                    t = 9;
                    xy = [-t -t; l -t; -t l; t -t; -t t];
                    Rscan = app.core.MainApp.rotation_matrix(app.core.MainApp.ScanDirectionSlider.Value);
                    scan_flip_y = 1 - 2*[0 app.core.MainApp.FlipScanDirectionY.Value];
                    update_annotation_positions(fig.UserData.axis_annotation(5:end), offset*[2.8 1], xy.*scan_flip_y*Rscan.*xy_flip*R)
                
                    % Warning color if scan directions not aligned
                    if ~isfield(app.core.common_parameters,'scan_direction_initialized') || ~app.core.common_parameters.scan_direction_initialized
                        color_x = app.core.sys_constants.warning_color;
                        color_y = color_x;
                    end
                
                    % Only visible when:
                    % 1) show Diffraction annotation AND
                    % 2) not during scan direction alignment AND
                    % 3) in CoM/DPC modes
                    set(fig.UserData.axis_annotation(5:8), ...
                        {"Color"}, {color_x;color_y;color_x;color_y}, ...
                        "Visible", app.ShowDiffractionAxes.Value && ...
                        ~app.core.MainApp.ScanDirectionLock.Value && ...
                        any(app.core.MainApp.Mode.Value == ["CoM" "DPC"]))
                end
            
                function update_annotation_positions(annotation_group, annot_offset, annot_xy)
                    % Function to update annotation positions
                    %
                    % Parameters:
                    %    annotation_group (4,1) graphics_array: group of arrow and textbox annotations for scan/diffraction direction annotations
                    %    annotation_offset (1,2) float: offset from bottom left corner of the figure
                    %    annotation_xy (5,2) int: [arrow origin, arrow X, arrow Y, label X, label Y] positions
                    %
                    % Returns:
                    %    None

                    % Arrow position: [ Origin XY, Vector XY ];
                    arrow_position_x = [annot_offset + annot_xy(1,:), annot_xy(2,:) - annot_xy(1,:)];
                    arrow_position_y = [annot_offset + annot_xy(1,:), annot_xy(3,:) - annot_xy(1,:)];

                    % Label position: [ Center XY, width, height ]
                    arrow_label_x = [annot_offset + annot_xy(4,:), 0, 0];
                    arrow_label_y = [annot_offset + annot_xy(5,:), 0, 0];

                    % update annotation positions
                    set(annotation_group, ...
                        {"Position"}, ...
                        {arrow_position_x; ...
                         arrow_position_y; ...
                         arrow_label_x; ...
                         arrow_label_y})
                end

            end
        end

        % Callback function: DispColorMap, DispColorMapInvert, 
        % ...and 24 other components
        function display_callbacks(app, event)
            % Function to update all aspects of the image display,
            % including brightness, contrast, gamma, colormap, histogram,
            % vector field, and mask opacity.
            % 
            % Parameters:
            %    app (Quant4DSettings)
            %    event (event.EventData)
            %
            % Returns:
            %    None
            
            debug_time = tic;
            
            id = app.DisplayImage.Value;
            user_data = app.core.image_axes.(id).UserData;
            source = event.Source;

            % Initial contrast will be set as the total range of min:max
            % A change in contrast will expand or contract the width of the range
            % Initial brightness will be also set as the total range of min:max
            % A change in brightness will result in shift of the range up or down
            % Initial gamma is set to 1
            % A change in gamma will result in a power law change in contrast I' = I^gamma
            switch source
                case app.HistogramLog 
                    % set state button icon color based on value
                    app.core.MainApp.change_icon_background(app.HistogramLog)

                    % Log-scale option of histogram
                    if app.HistogramLog.Value
                        app.HistogramAxes.YScale = 'log';
                    else
                        app.HistogramAxes.YScale = 'linear';
                    end

                case app.DisplayLock
                    % Lock "current" image
                    % set state button icon color based on value
                    app.core.MainApp.change_icon_background(app.DisplayLock)
                    app.DisplayImage.BackgroundColor = app.DisplayTab.BackgroundColor;

                case app.DisplayVectorField
                    % Vector field
                    user_data.vector_field = event.Value;

                case app.DisplayVectorColor
                    % Vector field color
                    color = uisetcolor(user_data.vector_color);

                    % Early return if canceled
                    if isequal(color, 0)
                        return;
                    end
                    user_data.vector_color = color;

                case app.DispColorMap
                    % Colormap
                    user_data.colormap = event.Value;
                    cmap = @() quant4d.mplColormap(user_data.colormap);   % matplotlib's, as the Python version
                    cm = cmap();
                    
                    % Whether to invert colormap
                    if user_data.invert
                        cm = flipud(cmap());
                    end
                    colormap(app.core.image_axes.(id), cm)
                
                case app.DispColorMapInvert
                    % set state button icon color based on value
                    app.core.MainApp.change_icon_background(app.DispColorMapInvert)

                    % Invert colormap
                    user_data.invert = event.Value;
                    cmap = @() quant4d.mplColormap(user_data.colormap);   % matplotlib's, as the Python version
                    cm = cmap();
                    
                    % Whether to invert colormap
                    if user_data.invert
                        cm = flipud(cmap());
                    end
                    colormap(app.core.image_axes.(id), cm)
                
                case app.DisplayBrightnessReset
                    % Reset brightness
                    user_data.brightness = 50;
                
                case app.DisplayContrastReset
                    % Reset contrast
                    user_data.contrast = 50;
                
                case app.DisplayGammaReset
                    % Reset gamma
                    user_data.gamma = 1;
                
                case {app.DisplayBrightnessSpinner, app.DisplayBrightness}
                    % Brightness
                    user_data.brightness = event.Value;
                
                case {app.DisplayContrastSpinner, app.DisplayContrast}
                    % Contrast
                    user_data.contrast = event.Value;
                
                case {app.DisplayGamma, app.DisplayGammaSpinner}
                    % Gamma
                    user_data.gamma = event.Value;
                
                case {app.DisplayMaskOpacitySlider, app.DisplayMaskOpacitySpinner}
                    % Mask opacity
                    user_data.mask_opacity = event.Value;
                
                otherwise   % e.g. app.DisplayImage
                    % The histogram handles changed the selected image's
                    % brightness/contrast/gamma in its UserData: just redraw it
                    if isprop(source, "Tag") && isequal(string(source.Tag), "HistROI")
                        % (nothing to select)
                    % Bring selected image to front, unless the selection came from
                    % activating that window (see clicked_window)
                    elseif ~(isfield(app.core.tmp_variables, "selected_by_activation") && app.core.tmp_variables.selected_by_activation)
                        figure(app.core.figures.(id))
                    end
                    
                    if ~(isprop(source, "Tag") && isequal(string(source.Tag), "HistROI"))
                        % Update GUIs by values stored in `app.image_axes.(id).UserData` for the current selected image
                        set([app.DisplayVectorField; ...
                             app.DispColorMap; ...
                             app.DispColorMapInvert], ...
                            {"Value"}, ...
                            {user_data.vector_field; ...
                             user_data.colormap; ...
                             user_data.invert})

                        app.DisplayVectorColor.BackgroundColor = user_data.vector_color;
                    
                        % Enable vector field UIs if: 1) in CoM/DPC mode AND 2) real-space image selected
                        set([app.DisplayVectorField; ...
                             app.DispVecFieldLabel; ...
                             app.DisplayVectorColor], ...
                            "Enable", ismember(app.core.MainApp.Mode.Value, ["CoM" "DPC"]) && user_data.space == "Real")
                    
                        % Disable brightness/contrast/colormap UIs if: (CoM/DPC) "Phase" and "ColorWheel for Phase" images
                        set([findobj(app.DispContrastsGrid.Children,'-not',"type",'uibutton'); ...
                             app.DispColorMap;app.DispColorMapInvert], ...
                            "Enable", ~contains(user_data.name, "Phase"));
                    
                        % Disable mask opacity UIs if: ColorWheel/Mask/Preview images selected
                        set([app.ShowMaskWindow; ...
                             app.DisplayMaskOpacitySpinner; ...
                             app.DisplayMaskOpacitySlider], ...
                            "Enable", user_data.space ~= "ColorWheel" && ~ismember(user_data.type, ["Mask" "Preview"]))
                    end
            end

            % Update UI
            app.core.MainApp.set_external_source(event,[app.DisplayBrightnessSpinner, app.DisplayBrightness], "Value",user_data.brightness)
            app.core.MainApp.set_external_source(event,[app.DisplayContrastSpinner, app.DisplayContrast], "Value",user_data.contrast)
            app.core.MainApp.set_external_source(event,[app.DisplayGammaSpinner, app.DisplayGamma], "Value",user_data.gamma)
            app.core.MainApp.set_external_source(event,[app.DisplayMaskOpacitySpinner, app.DisplayMaskOpacitySlider], "Value",user_data.mask_opacity)

            % Update properties stored by the `axes`
            app.core.image_axes.(id).UserData = user_data;
            
            % Re-plot image
            plot_image(app, event, id);

            app.core.MainApp.debug_toc(event, "", debug_time)
        end

        % Value changed function: DiffractionScaleBar, 
        % ...and 5 other components
        function calibration_callbacks(app, event)
            % Calibration controls (ported from the Python version): the Import window's
            % Accelerating Voltage and Scan Step, Settings > Windows > Diffraction Scale and
            % its unit, Real-space Scan Step and its unit, and the Scale bar boxes
            %
            % Parameters:
            %    app (Quant4DSettings)
            %    event (event.EventData)
            %
            % Returns:
            %    None

            switch event.Source
                case app.core.ImportApp.ImportVoltage
                    app.core.MainApp.refresh_calibration_notes()% 1/Å and 1/nm convert at this voltage
                case app.core.ImportApp.ImportScanUnits
                    app.core.MainApp.sync_import_scan_step()
                case {app.RealScanStep, app.RealScanUnits}
                    real_scan_step_changed(app)
                case app.DiffractionScaleSetting
                    app.core.MainApp.diffraction_scale_edited()
                case app.DiffractionScaleUnits
                    diffraction_scale_unit_changed(app)
                case {app.DiffractionScaleBar, app.RealScaleBar}
                    app.core.MainApp.refresh_scale_bars(event.Source.Tag)
            end
        end

        % Callback function
        function detector_coordinates_callbacks(app, event)
            % Function called when the users selects a different coordinate
            % system ("Polar" or "Cartesian"), positioning system
            % ("Relative" or "Absolute"), or unit ("mrad" or "pixels"); as
            % well as if the user changes the annular integration step
            % size.
            % 
            % Parameters:
            %    app (Quant4DSettings)
            %    event (event.EventData)
            %
            % Returns:
            %    None

            % "Polar" necessitates "Relative"
            switch event.Source
                case app.core.MainApp.DetectorCoordinateSystem
                    if app.core.MainApp.DetectorCoordinateSystem.Value == "Polar"
                        app.core.MainApp.DetectorCoordinatePosition.Value = "Relative";
                    end
                
                case app.core.MainApp.DetectorCoordinatePosition
                    if app.core.MainApp.DetectorCoordinatePosition.Value == "Absolute"
                        app.core.MainApp.DetectorCoordinateSystem.Value = "Cartesian";
                    end
            end

            % Set diffraction scale based on coordinates used
            if detector_coordinate_unit(app) == "mrad"
                app.core.diff_scale = app.core.MainApp.mradPx.Value;
            else
                % "pixels" are 1:1
                app.core.diff_scale = 1;
            end
            
            % Set relative center of the diffraction pattern
            if app.core.MainApp.DetectorCoordinatePosition.Value == "Relative"
                app.core.center_rel = app.core.center;
            else
                % "Absolute" is relative to 
                app.core.center_rel = [0 0];
            end
            
            main = app.core.MainApp;
            if event.Source == main.AnnularStep
                app.core.previous_values.annular_step_manual = true;
                % the step that fits the beam: a whole number of steps out to its edge
                mradPx = max(main.mradPx.Value, eps);
                main.AnnularStep.Value = mradPx * ...
                    quant4d.internal.fitRingStep(main.AnnularStep.Value/mradPx, main.TransBeamR.Value, main.mradPx.Value);
            end
            if any(event.Source == [main.AnnularStep, main.mradPx]) && ...
                    ismember(main.Mode.Value, ["Annular", "CoM", "DPC"])
                main.annular_detector_callbacks(event)
            end

            % Update UI
            mock_event = struct("Source", app.core.MainApp.DetectorCoordinateSystem, ...
                                "EventName", "UpdateCoord");

            switch app.core.MainApp.Mode.Value
                case {'Annular' 'DPC' 'CoM'}
                    app.core.MainApp.annular_detector_callbacks(mock_event)
                
                case "Virtual"
                    app.core.MainApp.virtual_aperture_callbacks(mock_event)
                
                case "Custom"
                    app.core.MainApp.custom_detector_callbacks(mock_event)
            end

        end

        % Callback function
        function dataset_options_callbacks(app, event)
            % Function called when the user request a swap of data byte
            % ordering (i.e. big endian -> little endian), real space x,y
            % (i.e. [kx, ky, rx, ry] -> [kx, ky, ry, rx]), or diffraction
            % space x,y (i.e. [kx, ky, rx, ry] -> [ky, kx, rx, ry]).
            % 
            % Parameters:
            %    app (Quant4DSettings)
            %    event (event.EventData)
            %
            % Returns:
            %    None

            switch event.Source
                case app.core.MainApp.SwapByteOrderMenu % Swap byte-order
                    message = "Swapping byte order ...";
                    app.core.tmp_variables.progress_dialog = app.core.MainApp.progress_dialog(sprintf("\n%s\n",message), "Byte Order Swap");

                    try
                        app.core.data = swapbytes(app.core.data);
                    catch
                        if app.core.dataset_parameters.gpu
                            app.core.tmp_variables.progress_dialog.update(0, message+sprintf("\nIt seems GPU has not enough memory.\nUsing CPU for this process ..."))
                            app.core.data = gather(app.core.data);
                            app.core.data = swapbytes(app.core.data);
                            app.core.data = gpuArray(app.core.data);
                        else
                            delete(app.core.tmp_variables.progress_dialog)
                            app.core.MainApp.notification_dialog("error", "It seems the system has not enough memory for this process! " + ...
                                "Maybe try to increase system's virtual memory.", "Out of Memory")
                            return
                        end
                    end
                    
                    % update data info at `app.dataset_parameters.byte_orer`
                    bo = struct("l", "b", "b", "l");
                    app.core.dataset_parameters.byte_orer = bo.(app.core.dataset_parameters.byte_orer);
                    
                    app.DatasetInfo.Value = app.core.MainApp.get_import_info();
                    
                    app.core.MainApp.mock_UI_callbacks(app.core.MainApp.UpdateImages)
                    
                    delete(app.core.tmp_variables.progress_dialog)
                    selection = app.core.MainApp.notification_dialog('quest', "Is the current byte-order correct?",'Byte Order Swap',["Yes", "No. Revert"]);
                    
                    % Run the process again if selected "No ....."
                    if startsWith(selection, "No")
                        dataset_options_callbacks(app,struct("Source",app.core.MainApp.SwapByteOrderMenu,"EventName", ""))
                    end

                case {app.core.MainApp.SwapDiffractionXYMenu app.core.MainApp.SwapRealspaceXYMenu}
                    swap_xy(app, event)

                case app.core.MainApp.PreviewButton
                    % Check data NaN/Inf, without asking to sway byte-order
                    selection = app.core.MainApp.check_NaN(app.core.images.Preview, true);

                    % zero the NaNs of the preview (this used to zero app.data, i.e. the
                    % previously loaded dataset, and left the preview unchanged)
                    if strcmp(selection,'Set NaNs to 0')
                        app.core.images.Preview(~isfinite(app.core.images.Preview)) = 0;
                        plot_image(app, event, "Preview")
                    end

                otherwise
                    app.DatasetInfo.Value = app.core.MainApp.get_import_info();
                    
                    % A preview/import choice also applies to the alignment image
                    % of the dataset just read from this file.
                    importer = app.core.ImportApp;
                    if importer.NonfiniteChoice ~= "" && ...
                            strcmp(importer.ImportFilePath.Value, app.core.dataset_parameters.file_path)
                        return
                    end
                    selection = app.core.MainApp.check_NaN(app.core.images.Diffraction, false);
                    if strcmp(selection,'Set NaNs to 0')
                        app.core.MainApp.clean_dataset_nonfinite()
                    end

            end
        end

        % Callback function: BandpassFilter, BandpassFilter, 
        % ...and 5 other components
        function first_moment(app, event)
            % Function called when the user applies a filter to iDPC/dDPC
            % or iCoM/dCoM images, or saves a vector field image
            % 
            % Parameters:
            %    app (Quant4DSettings)
            %    event (event.EventData)
            %
            % Returns:
            %    None

            switch event.Source
                case app.core.MainApp.SaveVecMenu
                    % save vector field as image and figure
                    app.core.MainApp.save_vector_field();
                    
                case {app.BandpassFilterLow, app.BandpassFilterHigh}
                    % limits typed in the chosen unit
                    low_high = [app.BandpassFilterLow.Value, app.BandpassFilterHigh.Value];
                    if isprop(event, "Value") || isfield(event, "Value")
                        low_high(event.Source == [app.BandpassFilterLow, app.BandpassFilterHigh]) = event.Value;
                    end
                    f = app.core.MainApp.bandpass_scale();
                    if isempty(f), f = 1; end
                    app.core.common_parameters.bandpass = sort(low_high) / f;
                    show_bandpass(app)

                case app.BandpassFilter
                    % slider in Fourier pixels
                    app.core.common_parameters.bandpass = sort(event.Value);
                    show_bandpass(app)

                case app.BandpassUnits
                    show_bandpass(app)        % only the display changes
                    return
            end

            % update images
            app.core.MainApp.mock_UI_callbacks(app.core.MainApp.UpdateImages)
        end

        % Callback function: ShowCoMMagnitudeWindow, 
        % ...and 13 other components
        function show_window(app, event)
            % Function called when the user presses any of the Show*Window
            % buttons
            % 
            % Parameters:
            %    app (Quant4DSettings)
            %    event (event.EventData)
            %
            % Returns:
            %    None

            debug_time = tic;

            id = app.DisplayImage.Value;
            switch event.Source
                case app.ShowImageWindow
                    % Show selected image
                    app.core.MainApp.note_window_choice(id, true)
                    figure(app.core.figures.(id));
                    %movegui(app.figures.(id))
                
                case app.ShowMaskWindow
                    % The mask button beside the opacity slider resets it, like
                    % brightness/contrast/gamma, as the Python version (the mask windows
                    % open from their Show buttons on Settings > Windows)
                    display_callbacks(app, struct("Source", app.DisplayMaskOpacitySpinner, ...
                                                  "EventName", "ValueChanged", ...
                                                  "Value", 0, ...
                                                  "PreviousValue", app.DisplayMaskOpacitySpinner.Value))
                
                otherwise
                    id = string(event.Source.Tag);
                    window = app.core.figures.(id);
                    app.core.MainApp.note_window_choice(id, event.Source.Value)
                    if event.Source.Value
                        app.core.MainApp.keep_window_on_screen(window)
                        window.Visible = "on";
                        figure(window)
                        if ~app.DisplayLock.Value && app.DisplayImage.Value ~= id && ...
                                ismember(id, app.DisplayImage.ItemsData)
                            app.core.MainApp.mock_UI_callbacks(app.DisplayImage, id)
                        end
                    else
                        window.Visible = "off";
                    end
            end

            app.core.MainApp.debug_toc(event, "", debug_time)
        end

        % Callback function: SetAllDiffractionWindows, SetAllRealWindows, 
        % ...and 6 other components
        function resize_window(app, event)
            % Function called when the user sets the size of one or more
            % windows from the `Window size and orientation` panel in the
            % `Windows` tab of the Settings UI. 
            % 
            % Parameters:
            %    app (Quant4DSettings)
            %    event (event.EventData)
            %
            % Returns:
            %    None

            % `Diffraction` or `Real` space from source Tag
            space = event.Source.Tag;
            
            % user-defined window size from Settings UI window
            window_size = [app.core.component("Set" + space + "WindowWidth").Value ...
                           app.core.component("Set" + space + "WindowHeight").Value];

            % ensure window size is in range [1, screen_avail]
            window_size = clip(window_size, 1, app.core.sys_constants.screen_avail(3:4));

            switch event.Source
                case {app.SetDiffractionWindow, app.SetRealWindow}
                    % Only resize currently selected image window
                    id = app.DisplayImage.Value;

                    % If the selected image is not of that space (i.e.
                    % app.DisplayLock.Value = true), then resize the
                    % primary image window for that space instead
                    if app.core.image_axes.(id).UserData.space ~= space
                        id = space;
                    end

                    % get image axes position
                    pos = app.core.image_axes.(id).Position;

                    % set window size
                    app.core.figures.(id).Position(3:4) = window_size;
                    
                    % make sure figure window stays on the screen
                    off_screen = app.core.figures.(id).Position(1:2) + window_size > app.core.sys_constants.screen_avail(3:4);
                    if any(off_screen)
                        shift = (app.core.sys_constants.screen_size(3:4) - (app.core.figures.(id).Position(1:2) + window_size + [0, app.core.sys_constants.title_height])).*(off_screen);
                        app.core.figures.(id).Position(1:2) = app.core.figures.(id).Position(1:2) + shift;
                    end

                    % make sure image axes position remains unchanged after
                    % window size change
                    app.core.image_axes.(id).Position = pos;
                
                case {app.SetAllDiffractionWindows, app.SetAllRealWindows}
                    % Resize all image windows of the given space
                    for fig = app.core.ui_groups.image_figures(app.core.ui_groups.image_space == space)'
                        % get image axes and position
                        ax = fig.CurrentAxes;
                        pos = ax.Position;

                        % set window size
                        fig.Position(3:4) = window_size;
                        
                        % make sure figure window stays on the screen
                        off_screen = fig.Position(1:2) + window_size > app.core.sys_constants.screen_size(3:4);
                        if off_screen
                            shift = (app.core.sys_constants.screen_size(3:4) - (fig.Position(1:2) + window_size + [0, app.core.sys_constants.title_height])).*(off_screen);
                            fig.Position(1:2) = fig.Position(1:2) + shift;
                        end

                        % make sure image axes position remains unchanged after
                        % window size change
                        ax.Position = pos;
                    end
            end

            % always keep diffraction_dropdown in the upper right hand
            % corner of the diffraction figure
            dropdown = app.core.MainApp.diffraction_dropdown;
            if ~isempty(dropdown) && isvalid(dropdown)
                dropdown.Position = [0, app.core.figures.Diffraction.Position(4) - dropdown.Position(4), 65, 22];
            end
        end

        % Selection changed function: VariablesTree
        function variable_viewer(app, event)
            % Refresh the visible variable tree and show the selected value.
            % 
            % Parameters:
            %    app (Quant4DSettings)
            %    event (event.EventData)
            %
            % Returns:
            %    None

            if isempty(app.VariablesWindow) || ~isvalid(app.VariablesWindow)
                return
            end

            % Get currently selected node
            selectedNode = app.VariablesTree.SelectedNodes;

            % Only show these variables/structures 
            group_names = {"dataset_parameters";
                           "common_parameters";
                           "sys_constants";
                           "figures";
                           "images";
                           "masks";
                           "image_axes";
                           "annotations";
                           "ui_groups"};

            % Refresh TreeNode as needed
            for i_group = 1:numel(group_names)
                group_name = group_names{i_group};
                
                % Add TreeNode if it doesn't already exist or is invalid
                if ~isfield(app.core.variable_nodes,group_name) || ...
                   ~isa(app.core.variable_nodes.(group_name),'matlab.ui.container.TreeNode') || ...
                    ~isvalid(app.core.variable_nodes.(group_name))

                    app.core.variable_nodes.(group_name) = uitreenode(app.VariablesTree, "Text", group_name);
                end
                
                % Populate the branches on the TreeNode
                app.core.MainApp.get_fields(app.core.variable_nodes.(group_name), app.core.(group_name))
            end

            % If node is selected, show variable data in app.VariablesTable
            if ~isempty(selectedNode)
                % get parent
                parent = selectedNode.Parent;
                tree_path = selectedNode.Text;

                % Get all TreeNode parents above it
                while isa(parent,'matlab.ui.container.TreeNode')
                    tree_path = [parent.Text,'.',tree_path];
                    parent = parent.Parent;
                end

                % Absolute path 
                tree_path = ['app.core.', tree_path];   % the variables live on the shared quant4d.Session

                % Get variable in a suitable way for displaying
                app.VariablesTable.Data = get_variable_display(tree_path);
            end            

            function value = get_variable_display(variable_path)
                value = [];

                % get the variable from the text string
                try
                    item = eval(variable_path);
                catch 
                    return
                end

                item_class = class(item);

                switch item_class
                    case 'char'
                        value = string(item);

                    case {'string' 'cell'}
                        if isscalar(item)
                            value = item;
                        elseif isrow(item)
                            value = item';
                        else
                            value = item;
                        end
                    
                    case {'images.roi.Circle', ...
                          'images.roi.Rectangle', ...
                          'images.roi.Line', ...
                          'images.roi.Point', ...
                          'images.roi.Polygon', ...
                          'matlab.graphics.shape.Rectangle', ...
                          'matlab.ui.control.Button'}
                        try
                            item_class = arrayfun(@(r) string(class(r)), item, 'UniformOutput', false);

                            if all(isprop(item,'Name'))
                                value = reshape({item.Name},[],1);
                            elseif all(isprop(item,'Tag'))
                                value = reshape({item.Tag},[],1);
                            else
                                error('');
                            end

                            if numel(item_class) == numel(value) && isequal(size(item_class),size(value))
                                value = table([value,item_class]);
                            end

                        catch
                            try
                                value = arrayfun(@(r) class(r), item, 'UniformOutput', false);
                            catch
                                value = item_class;
                            end
                        end

                    case 'struct'
                        try
                            value = [fieldnames(item), struct2cell(item)];
                        catch
                            value = fieldnames(item);
                        end

                        if ~iscolumn(value)
                            value = cell2table(value);
                        end

                    otherwise
                        if isnumeric(item)
                            if ~iscolumn(item) && ~isrow(item) && ndims(item)>=2
                                % print shape and class of array instead of
                                % the array itself
                                value = sprintf("[%s %s]",string(size(item)).join("×"),class(item));
                            else
                                % return the item itself
                                value = item;
                            end
                        
                        elseif islogical(item)
                            if isscalar(item)
                                value = string(item);
                            else
                                value = sprintf("[%s %s]",string(size(item)).join("×"),class(item));
                            end

                        elseif isgraphics(item)
                            if isscalar(item)
                                value = string(item_class);
                            else
                                try
                                    item_class = arrayfun(@(r) string(class(r)), item, 'UniformOutput', false);
                                    
                                    if all(isprop(item,'Name'))
                                        value = reshape({item.Name},[],1);
                                    elseif all(isprop(item,'Tag'))
                                        value = reshape({item.Tag},[],1);
                                    elseif all(isprop(item,'Text'))
                                        value = reshape({item.Text},[],1);
                                    else
                                        error('')
                                    end

                                    if numel(item_class) == numel(value) && isequal(size(item_class),size(value))
                                        value = table([value,item_class]);
                                    end
                                catch 
                                    try
                                        value = arrayfun(@(r) class(r), item, 'UniformOutput', false);
                                    catch
                                        value = item_class;
                                    end
                                end
                            end
                        else
                            value = "Unknown";
                        end
                end

                if ~isscalar(item) && isrow(item) || (isrow(value) && ~isstring(value)) && ~istable(value)
                    value = value';
                end

                if ischar(value)
                    value = string(value);
                end

                switch size(value,2)
                    case 2
                        app.VariablesTable.ColumnName = {"Name", "Value"};
                        app.VariablesTable.ColumnWidth = 'auto';
                    otherwise
                        app.VariablesTable.ColumnName = "Value";
                        app.VariablesTable.ColumnWidth = '1x';
                end
                
            end
        end

        % Button pushed function: Evaluate
        function custom_detector_callbacks(app, event)
            app.core.MainApp.custom_detector_callbacks(event)
        end
    end

    % App creation
    methods (Access = public)

        % Construct app
        function app = Quant4DSettings(varargin)
            app = app@matlab.apps.App(varargin{:});

            if nargout == 0
                clear app
            end
        end
    end
end