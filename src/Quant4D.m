classdef Quant4D < matlab.apps.App

    % Used to locate and load the app's XML configuration file
    properties (Access = public, Constant)
        AppConfigFilename = './Quant4D.xml'; % File path to the app configuration file containing component layout and settings
    end

    % Properties that correspond to app components
    properties (Access = public)
        Quant4D_Fig                     matlab.ui.Figure
        FileMenu                        matlab.ui.container.Menu
        ImportDatasetMenu               matlab.ui.container.Menu
        SwapDatasetMenu                 matlab.ui.container.Menu
        DatasetOperationsMenu           matlab.ui.container.Menu
        SwapByteOrderMenu               matlab.ui.container.Menu
        SwapDiffractionXYMenu           matlab.ui.container.Menu
        SwapRealspaceXYMenu             matlab.ui.container.Menu
        SaveImagesMenu                  matlab.ui.container.Menu
        AutoSaveImagesMenu              matlab.ui.container.Menu
        QuitMenu                        matlab.ui.container.Menu
        EditMenu                        matlab.ui.container.Menu
        UndoMenu                        matlab.ui.container.Menu
        RedoMenu                        matlab.ui.container.Menu
        OpenRecentMenu                  matlab.ui.container.Menu
        OpenSessionMenu                 matlab.ui.container.Menu
        SaveSessionMenu                 matlab.ui.container.Menu
        RestoreAutosaveMenu             matlab.ui.container.Menu
        LayoutsMenu                     matlab.ui.container.Menu
        KeyboardShortcutsMenu           matlab.ui.container.Menu
        SettingsMenu                    matlab.ui.container.Menu
        PreferencesMenu                 matlab.ui.container.Menu
        DatasetInfoMenu                 matlab.ui.container.Menu
        CalculationPolicyMenu           matlab.ui.container.Menu
        CalculationActiveMenu           matlab.ui.container.Menu
        CalculationReducedMenu          matlab.ui.container.Menu
        CalculationPassiveMenu          matlab.ui.container.Menu
        ThemeMenu                       matlab.ui.container.Menu
        MatchSystemMenu                 matlab.ui.container.Menu
        LightMenu                       matlab.ui.container.Menu
        DarkMenu                        matlab.ui.container.Menu
        WindowMenu                      matlab.ui.container.Menu
        DiffractionMenu                 matlab.ui.container.Menu
        ShowDiffractionMenu             matlab.ui.container.Menu
        ShowDiffractionMaskMenu         matlab.ui.container.Menu
        RealSpaceMenu                   matlab.ui.container.Menu
        ShowRealSpaceImageMenu          matlab.ui.container.Menu
        ShowRealSpaceMaskMenu           matlab.ui.container.Menu
        CenterofMassMenu                matlab.ui.container.Menu
        ShowCenterofMassXMenu           matlab.ui.container.Menu
        ShowCenterofMassYMenu           matlab.ui.container.Menu
        ShowiCoMMenu                    matlab.ui.container.Menu
        ShowdCoMMenu                    matlab.ui.container.Menu
        ShowPhaseMagnitudeImageCoMMenu  matlab.ui.container.Menu
        ShowCoMMagnitudeMenu            matlab.ui.container.Menu
        ShowPhaseVectorImageCoMMenu     matlab.ui.container.Menu
        ShowPhaseColorwheelMenu         matlab.ui.container.Menu
        CustomApertureMathsMenu         matlab.ui.container.Menu
        UpdateAllImagesMenu             matlab.ui.container.Menu
        ShowAllImagesMenu               matlab.ui.container.Menu
        HideAllImagesMenu               matlab.ui.container.Menu
        HelpMenu                        matlab.ui.container.Menu
        Quant4DHelpMenu                 matlab.ui.container.Menu
        AboutQuant4DMenu                matlab.ui.container.Menu
        DebugMenu                       matlab.ui.container.Menu
        RecoverUIMenu                   matlab.ui.container.Menu
        debugShowAllVariablesMenu       matlab.ui.container.Menu
        Quant4D_FigGrid                 matlab.ui.container.GridLayout
        ShortcutButtonGrid              matlab.ui.container.GridLayout
        BrightnessButton                matlab.ui.control.Button
        ModeMenuButton                  matlab.ui.control.Button
        Mode                            matlab.ui.control.DropDown
        ShowImportWindow                matlab.ui.control.Button
        ShowSaveWindow                  matlab.ui.control.Button
        AutoSaveImage                   matlab.ui.control.Button
        UpdateImages                    matlab.ui.control.Button
        ShowSettingsWindow              matlab.ui.control.StateButton
        ModePanel                       matlab.ui.container.Panel
        DatasetStatus                   matlab.ui.control.Label
        EmptyDatasetGrid                matlab.ui.container.GridLayout
        EmptyDatasetImport              matlab.ui.control.Button
        EmptyDatasetHint                matlab.ui.control.Label
        EmptyDatasetLabel               matlab.ui.control.Label
        RealPanelGrid                   matlab.ui.container.GridLayout
        RealPanel                       matlab.ui.container.Panel
        RealGrid                        matlab.ui.container.GridLayout
        RealROIInvert                   matlab.ui.control.StateButton
        ShowRealMaskWindow              matlab.ui.control.StateButton
        RealROIEditGrid                 matlab.ui.container.GridLayout
        RealROIStatus                   matlab.ui.control.Label
        RealROINoNumbers                matlab.ui.control.Label
        RealROIVertices                 matlab.ui.control.Table
        RealROIAngle                    matlab.ui.control.NumericEditField
        RealROIAngleLabel               matlab.ui.control.Label
        RealROIHeight                   matlab.ui.control.NumericEditField
        RealROIHeightLabel              matlab.ui.control.Label
        RealROIWidth                    matlab.ui.control.NumericEditField
        RealROIWidthLabel               matlab.ui.control.Label
        RealROICenterY                  matlab.ui.control.NumericEditField
        RealROICenterYLabel             matlab.ui.control.Label
        RealROICenterX                  matlab.ui.control.NumericEditField
        RealROICenterXLabel             matlab.ui.control.Label
        RealROIScanStepButton           matlab.ui.control.Button
        RealROIUnitsNote                matlab.ui.control.Label
        RealROICalibrated               matlab.ui.control.CheckBox
        RealROIEdit                     matlab.ui.control.Button
        RealROIGrid                     matlab.ui.container.GridLayout
        RealYLabel                      matlab.ui.control.Label
        RealROIFrameY                   matlab.ui.control.Spinner
        RealXLabel                      matlab.ui.control.Label
        RealROIFrameX                   matlab.ui.control.Spinner
        RealROIFrameLabel               matlab.ui.control.Label
        RealROIShape                    matlab.ui.control.DropDown
        RealROIShapeLabel               matlab.ui.control.Label
        ModeTabGroup                    matlab.ui.container.TabGroup
        PreviewTab                      matlab.ui.container.Tab
        PreviewGrid                     matlab.ui.container.GridLayout
        PreviewFramePanel               matlab.ui.container.Panel
        PreviewFrameControls            matlab.ui.container.GridLayout
        PreviewFrameGrid                matlab.ui.container.GridLayout
        PvFrXLabel                      matlab.ui.control.Label
        PreviewFrameX                   matlab.ui.control.Spinner
        PvFrYLabel                      matlab.ui.control.Label
        PreviewFrameY                   matlab.ui.control.Spinner
        PreviewButton                   matlab.ui.control.Button
        PreviewButtonGrid               matlab.ui.container.GridLayout
        PreviewFrame_1_1                matlab.ui.control.Image
        PreviewFrame_X2_1               matlab.ui.control.Image
        PreviewFrame_X_1                matlab.ui.control.Image
        PreviewFrame_1_Y2               matlab.ui.control.Image
        PreviewFrame_X2_Y2              matlab.ui.control.Image
        PreviewFrame_X_Y2               matlab.ui.control.Image
        PreviewFrame_1_Y                matlab.ui.control.Image
        PreviewFrame_X2_Y               matlab.ui.control.Image
        PreviewFrame_X_Y                matlab.ui.control.Image
        PreviewFrameHint                matlab.ui.control.Label
        AlignmentTab                    matlab.ui.container.Tab
        AlignmentGrid                   matlab.ui.container.GridLayout
        DiffractionCalibrationPanel     matlab.ui.container.Panel
        DiffractionCalibrationGrid      matlab.ui.container.GridLayout
        ConvergenceAngleLabel           matlab.ui.control.Label
        Alpha                           matlab.ui.control.NumericEditField
        DiffractionScaleLabel           matlab.ui.control.Label
        mradPx                          matlab.ui.control.NumericEditField
        AnnularStepGrid                 matlab.ui.container.GridLayout
        AnnularStepLabel                matlab.ui.control.Label
        AnnularStep                     matlab.ui.control.NumericEditField
        TransBeamAlignPanel             matlab.ui.container.Panel
        TransBeamAlignGrid              matlab.ui.container.GridLayout
        AlignmentActionsGrid            matlab.ui.container.GridLayout
        AlignmentHelpIcon               matlab.ui.control.Image
        TBCrossAlign                    matlab.ui.control.Button
        TBAutoAlign                     matlab.ui.control.Button
        TBRLabel                        matlab.ui.control.Label
        TransBeamRSpinner               matlab.ui.control.Spinner
        TransBeamR                      matlab.ui.control.Slider
        TBXLabel                        matlab.ui.control.Label
        TransBeamXSpinner               matlab.ui.control.Spinner
        TransBeamX                      matlab.ui.control.Slider
        TBYLabel                        matlab.ui.control.Label
        TransBeamYSpinner               matlab.ui.control.Spinner
        TransBeamY                      matlab.ui.control.Slider
        AnnularDetectorTab              matlab.ui.container.Tab
        AnnularDetectorGrid             matlab.ui.container.GridLayout
        AnnularRadiiPanel               matlab.ui.container.Panel
        AnnularRadiiGrid                matlab.ui.container.GridLayout
        AnnRiLabel                      matlab.ui.control.Label
        InnerAnnularRadiusSpinner       matlab.ui.control.Spinner
        AnnularRadiusRange              matlab.ui.control.RangeSlider
        AnnularRadiusLink               matlab.ui.control.StateButton
        AnnRoLabel                      matlab.ui.control.Label
        OuterAnnularRadiusSpinner       matlab.ui.control.Spinner
        ScanDirectionPanel              matlab.ui.container.Panel
        ScanDirectionGrid               matlab.ui.container.GridLayout
        ScanDirectionLock               matlab.ui.control.StateButton
        AutoCurl                        matlab.ui.control.Button
        ScanDirLabel                    matlab.ui.control.Label
        ScanDirectionSpinner            matlab.ui.control.Spinner
        FlipScanDirectionY              matlab.ui.control.StateButton
        ScanDirectionSlider             matlab.ui.control.Slider
        SegmentedDetectorPanel          matlab.ui.container.Panel
        SegmentedDetectorGrid           matlab.ui.container.GridLayout
        SegmentsLabel                   matlab.ui.control.Label
        NSeg                            matlab.ui.control.Spinner
        RungsLabel                      matlab.ui.control.Label
        NRung                           matlab.ui.control.Spinner
        DetRotLabel                     matlab.ui.control.Label
        DetectorRotationSpinner         matlab.ui.control.Spinner
        DetectorRotationSlider          matlab.ui.control.Slider
        VirtualApertureTab              matlab.ui.container.Tab
        VirtualApertureGrid             matlab.ui.container.GridLayout
        VirtualApertureCoordinatesPanel  matlab.ui.container.Panel
        VirtualApertureCoordinatesGrid  matlab.ui.container.GridLayout
        VrApRLabel                      matlab.ui.control.Label
        VirtualApertureRSpinner         matlab.ui.control.Spinner
        VirtualApertureR                matlab.ui.control.Slider
        VrApXLabel                      matlab.ui.control.Label
        VirtualApertureXSpinner         matlab.ui.control.Spinner
        VirtualApertureX                matlab.ui.control.Slider
        VrApYLabel                      matlab.ui.control.Label
        VirtualApertureYSpinner         matlab.ui.control.Spinner
        VirtualApertureY                matlab.ui.control.Slider
        VirtualApertureRotationGrid     matlab.ui.container.GridLayout
        VirtualApertureReset            matlab.ui.control.Button
        VirtualApertureRotateCCW        matlab.ui.control.Button
        VirtualApertureRotationStep     matlab.ui.control.DropDown
        VirtualApertureRotateCW         matlab.ui.control.Button
        VirtualApertureInvert           matlab.ui.control.StateButton
        VirtualApertureSymmetryPanel    matlab.ui.container.Panel
        VirtualApertureSymmetryGrid     matlab.ui.container.GridLayout
        VrApSymmLabel                   matlab.ui.control.Label
        VirtualApertureSymmetry         matlab.ui.control.DropDown
        VirtualApertureMirrorGrid       matlab.ui.container.GridLayout
        VirtualApertureMirror           matlab.ui.control.StateButton
        VrApMirrRotLabel                matlab.ui.control.Label
        VirtualApertureMirrorRotationSpinner  matlab.ui.control.Spinner
        VirtualApertureMirrorRotation   matlab.ui.control.Slider
        CustomDetectorTab               matlab.ui.container.Tab
        CustomDetectorGrid              matlab.ui.container.GridLayout
        CustomDetectorNewMaskGrid       matlab.ui.container.GridLayout
        CustomDetectorDeleteMask        matlab.ui.control.Button
        CustomDetectorDuplicateMask     matlab.ui.control.Button
        CustomDetectorNewCircle         matlab.ui.control.Button
        CustomDetectorNewGrid           matlab.ui.control.Button
        CustomDetectorNewBandpass       matlab.ui.control.Button
        CustomDetectorNewWedge          matlab.ui.control.Button
        CustomDetectorNewPolygon        matlab.ui.control.Button
        CustomDetectorNewFromFile       matlab.ui.control.Button
        CustomDetectorNewMath           matlab.ui.control.Button
        CustomDetectorNewGridNoCenter   matlab.ui.control.Button
        CustomDetectorInterMaskGrid     matlab.ui.container.GridLayout
        ShowDiffractionMaskWindow       matlab.ui.control.StateButton
        IntermaskLabel                  matlab.ui.control.Label
        CustomDetectorInterMask         matlab.ui.control.DropDown
        CustomDetectorTable             matlab.ui.control.Table
        CustomDetectorDetailsPanel      matlab.ui.container.Panel
        CustomDetectorDetailsGrid       matlab.ui.container.GridLayout
        CustomDetectorToolsGrid         matlab.ui.container.GridLayout
        CustomDetectorRotationGrid      matlab.ui.container.GridLayout
        CDIntraCombLabel                matlab.ui.control.Label
        CustomDetectorIntraMask         matlab.ui.control.DropDown
        CustomDetectorRotationStep      matlab.ui.control.DropDown
        CustomDetectorRotateCCW         matlab.ui.control.Button
        CustomDetectorRotateCW          matlab.ui.control.Button
        CustomDetectorMirror            matlab.ui.control.StateButton
        CustomDetectorDetailsTable      matlab.ui.control.Table
        CustomDetectorInvert            matlab.ui.control.StateButton
        CustomDetectorColor             matlab.ui.control.Button
        CustomDetectorFlipHorizontal    matlab.ui.control.StateButton
        CustomDetectorFlipVertical      matlab.ui.control.StateButton
        CustomDetectorTranspose         matlab.ui.control.StateButton
        CustomDetectorAxis              matlab.ui.control.StateButton
        CustomDetectorCoordinatesGrid   matlab.ui.container.GridLayout
        DetectorCoordinatePosition      matlab.ui.control.DropDown
        DetectorCoordinateSystem        matlab.ui.control.DropDown
        CustomDetectorCoordinatesLabel  matlab.ui.control.Label
        detector_menu                   matlab.ui.container.ContextMenu
        DetectorAlignmentMenu           matlab.ui.container.Menu
        DetectorAnnularMenu             matlab.ui.container.Menu
        DetectorCoMMenu                 matlab.ui.container.Menu
        DetectorDPCMenu                 matlab.ui.container.Menu
        DetectorVirtualMenu             matlab.ui.container.Menu
        DetectorCustomMenu              matlab.ui.container.Menu
        DebugContextMenu                matlab.ui.container.ContextMenu
        Test1Menu                       matlab.ui.container.Menu
        Test2Menu                       matlab.ui.container.Menu
        SaveVecMenu                     matlab.ui.container.Menu
        ReimportMenu                    matlab.ui.container.Menu
        ResetQuant4DMenu                matlab.ui.container.Menu
        EnableallUIsMenu                matlab.ui.container.Menu
        CDDelContext                    matlab.ui.container.ContextMenu
        CDDelResetMenu                  matlab.ui.container.Menu
    end

    % Shared state and the registry of the other apps (see `quant4d.Session`)
    properties (Access = public)
        core                            quant4d.Session
        custom_detector_duplicate                                      % Menu item for copying the selected mask
        diffraction_dropdown                                            % matlab.ui.control.DropDown : how patterns are combined (sum, mean, ...); created on the Diffraction window in create_other_windows()
        scan_sign_label                                                 % matlab.ui.control.Label : how sure the scan direction's 180 degrees are (setup_com_controls)
        icom_background                                                 % matlab.ui.control.DropDown : background subtracted from the CoM field for iCoM (setup_com_controls)
        roi_numbers struct = struct()                                   % the real-space ROI's number fields, Edit button and flap (setup_real_roi_numbers)
        recent_menu                                                     % matlab.ui.container.Menu : File > Open Recent (refresh_recent_menu)
        shortcuts_window                                                % matlab.ui.Figure : Help > Keyboard Shortcuts (show_shortcuts)
        shortcuts_menu                                                  % matlab.ui.container.Menu : Help > Keyboard Shortcuts
        session_menus struct = struct()                                 % File > Open/Save Session, Restore Autosaved Session; Edit > Undo/Redo; Window > Layouts (setup_session_menus)
        session_path string = strings(0, 1)                             % the session file last saved or opened
        undo_history struct = struct("undo", {strings(0, 1)}, "redo", {strings(0, 1)}, "current", "", "pending", "", "dataset", "")
        background_timers = []                                          % autosave and undo timers (stopped in close_function)
        quiet_dialogs (1,1) logical = false                             % batch runs: notification_dialog records instead of asking
        dialog_messages string = strings(0, 1)                          % what notification_dialog was asked to show while quiet
    end

    properties (SetAccess = private)
        CalculationPolicy (1,1) double = 2
    end

    properties (Access = private)
        firstSettingsShow (1,1) logical = true
        startingUp (1,1) logical = true
        importPrompt (1,1) logical = true
        windowChoice struct = struct()      % image windows the user showed (true) or hid (false) by hand; mode changes respect them
    end

    methods (Access = public)

        function quit = confirm_quit(app)
            % Ask "Are you sure you want to quit?"; the default answer is Cancel.
            % A window that cannot show the dialog (not ready, being deleted) quits.
            quit = true;
            if app.quiet_dialogs
                return                  % a batch run closing the app it made
            end
            try
                answer = uiconfirm(app.Quant4D_Fig, "Are you sure you want to quit?", "Quit Quant4D", ...
                    "Options", ["Quit" "Cancel"], "DefaultOption", 2, "CancelOption", 2, "Icon", "question");
                quit = string(answer) == "Quit";
            catch
            end
        end

        function note_window_choice(app, id, shown)
            % The user showed or hid image window `id` by hand (Settings > Windows, the Window
            % menu, or the window's close button): later mode changes keep it that way.
            app.windowChoice.(char(id)) = logical(shown);
        end

        function show_mode_window(app, id, default)
            % Show or hide image window `id` on entering a detector mode: as the user last left it
            % by hand, otherwise `default`.
            shown = default;
            if isfield(app.windowChoice, id)
                shown = app.windowChoice.(char(id));
            end
            window = app.core.figures.(id);
            if shown && window.Visible ~= "on"
                keep_window_on_screen(app, window)
                window.Visible = "on";
            elseif ~shown
                window.Visible = "off";
            end
        end

        function lim = full_axes_limit(app, ax)
            % [x0 x1 y0 y1] that shows the whole image in `ax`: the dataset's limits for its
            % space once a dataset is loaded, otherwise the extent of the image shown in it
            % (always for the preview frame). Empty when there is nothing to show.
            lim = [];
            field = lower(string(ax.UserData.space)) + "_axes_limit";   % none for "Preview"
            if isstruct(app.core.common_parameters) && isfield(app.core.common_parameters, field)
                lim = app.core.common_parameters.(field);
                return
            end
            img = findobj(ax, "Type", "image", "-depth", 1);
            if ~isempty(img) && ~isempty(img(1).CData)
                [h, w, ~] = size(img(1).CData);
                lim = [0.51, w + .49, 0.51, h + .49];
            end
        end

        function stepped = step_details_table(app, scrollCount, options)
            % The mouse wheel over the custom mask coordinate table steps its selected number, like a
            % spinner (feedback 2026-12-22): one pixel per notch in the unit shown (one degree for a
            % polar angle), ten with Shift. Up (scrollCount < 0) increases it.
            arguments
                app
                scrollCount (1,1) double
                options.overTable (1,1) logical = app.pointer_over(app.CustomDetectorDetailsTable)
                options.shift (1,1) logical = any(strcmp(app.Quant4D_Fig.CurrentModifier, "shift"))
            end
            stepped = false;
            table = app.CustomDetectorDetailsTable;
            if ~options.overTable || isempty(table.Data) || isempty(table.Selection) || scrollCount == 0
                return
            end
            cell = table.Selection(1, :);
            if numel(cell) < 2 || any(cell > size(table.Data)) || ~isfinite(table.Data(cell(1), cell(2)))
                return
            end
            if app.DetectorCoordinateSystem.Value == "Polar" && cell(2) == 2
                step = 1;
            else
                step = app.core.diff_scale;
            end
            if options.shift
                step = 10*step;
            end
            table.Data(cell(1), cell(2)) = table.Data(cell(1), cell(2)) - scrollCount*step;
            custom_detector_callbacks(app, struct("Source", table, "EventName", "CellEdit", "Indices", cell(1:2)))
            stepped = true;
        end

        function over = pointer_over(app, component)
            % whether the pointer is over `component` of the main window
            over = false;
            try
                p = app.Quant4D_Fig.CurrentPoint;
                box = getpixelposition(component, true);
                over = strcmp(component.Visible, "on") && all(p >= box(1:2)) && all(p <= box(1:2) + box(3:4));
            catch
            end
        end

        function setup_window_buttons(app)
            settings = app.core.SettingsApp;
            windowButtons = findall(settings.ShowImageWindowsGrid, "Type", "uistatebutton");
            buttons = [app.ShowSettingsWindow; app.ShowRealMaskWindow; app.ShowDiffractionMaskWindow; windowButtons];
            listeners = event.listener.empty;
            for button = reshape(buttons, 1, [])
                window = app.core.figures.(button.Tag);
                listeners(end+1) = addlistener(window, "Visible", "PostSet", ...
                    @(~,~) sync_window_button(app, button, window));
                sync_window_button(app, button, window)
            end
            menus = findobj(app.WindowMenu, "-regexp", "Tag", ".+");
            app.core.ui_groups.image_window_menus = menus;
            for menu = reshape(menus, 1, [])
                window = app.core.figures.(menu.Tag);
                listeners(end+1) = addlistener(window, "Visible", "PostSet", ...
                    @(~,~) set(menu, "Checked", window.Visible));
                menu.Checked = window.Visible;
            end
            settingsFigure = settings.Settings_Fig;
            listeners(end+1) = addlistener(settingsFigure, "Visible", "PostSet", ...
                @(~,~) place_settings_on_first_show(app, settingsFigure));
            app.core.ui_groups.window_button_listeners = listeners;
        end

        function setup_real_roi_numbers(app)
            % Numbers for the real-space ROI (2026-12-17, as the Python version): the Edit button
            % (RealROIEdit) in the Real-space row flaps out every number of the ROI underneath
            % (RealROIEditGrid): centre (a point: its position), size (rectangle: width, height;
            % ellipse: axis 1, axis 2, full lengths), angle, a polygon's vertices, and a "Calibrated
            % units" tick box (off: frames). Without a scan step a button opens the scan step field.
            % The point's Frame X / Y spinners (RealROIGrid) are hidden but stay as the point ROI's state.
            % Sizes are measured between the outer edges of the frames covered; the angle runs from
            % +x towards +y, as the CoM/DPC scan rotation (clockwise on screen with y down).
            % The components are in the App Designer layout; this collects them under short names.
            app.roi_numbers = struct( ...
                "Edit", app.RealROIEdit, "Flap", app.RealROIEditGrid, ...
                "Calibrated", app.RealROICalibrated, "UnitsNote", app.RealROIUnitsNote, ...
                "ScanStepLink", app.RealROIScanStepButton, ...
                "CxLabel", app.RealROICenterXLabel, "Cx", app.RealROICenterX, ...
                "CyLabel", app.RealROICenterYLabel, "Cy", app.RealROICenterY, ...
                "WLabel", app.RealROIWidthLabel, "W", app.RealROIWidth, ...
                "HLabel", app.RealROIHeightLabel, "H", app.RealROIHeight, ...
                "AngleLabel", app.RealROIAngleLabel, "Angle", app.RealROIAngle, ...
                "Vertices", app.RealROIVertices, "NoNumbers", app.RealROINoNumbers);
            app.RealROIEdit.UserData = false;            % the flap is closed
            refresh_real_roi_numbers(app)
        end


        function setup_com_controls(app)
            % Rows below the scan direction (CoM and DPC): the 180-degree turn beside Auto with a
            % note on the sign, and the background subtracted for iCoM
            grid = app.ScanDirectionGrid;
            grid.RowHeight = {24, 24, 24};
            app.scan_sign_label = uilabel(grid, "Text", "", "Tag", "ScanSign", "HorizontalAlignment", "right");
            app.scan_sign_label.Layout.Row = 2;
            app.scan_sign_label.Layout.Column = [1 4];
            turn = uibutton(grid, "Text", "+180°", "Tag", "ScanTurn", ...
                "Tooltip", "Turn the scan direction by 180°: inverts iCoM and dCoM. The curl cannot tell the two " + ...
                "apart; Auto takes the one with bright atoms in iCoM, which assumes a thin, atomically resolved specimen", ...
                "ButtonPushedFcn", @(~,~) turn_scan_direction(app));
            turn.Layout.Row = 2;
            turn.Layout.Column = [5 6];
            tip = "Subtracted from CoM X and Y for iCoM only: a plane removes the descan, which " + ...
                "otherwise swamps iCoM. The CoM and dCoM images are not changed";
            label = uilabel(grid, "Text", "iCoM background", "Tag", "ICoMBackgroundLabel", ...
                "HorizontalAlignment", "right", "Tooltip", tip);
            label.Layout.Row = 3;
            label.Layout.Column = [1 3];
            app.icom_background = uidropdown(grid, "Items", {'Plane', 'Mean', 'None'}, ...
                "ItemsData", {'plane', 'mean', 'none'}, "Value", 'plane', "Tag", "ICoMBackground", ...
                "Tooltip", tip, "ValueChangedFcn", @(~,~) mock_UI_callbacks(app, app.UpdateImages));
            app.icom_background.Layout.Row = 3;
            app.icom_background.Layout.Column = [4 6];
        end

        function turn_scan_direction(app)
            % The scan direction turned by 180 degrees (the +180° button)
            direction = mod(app.ScanDirectionSlider.Value + 360, 360) - 180;
            set([app.ScanDirectionSlider app.ScanDirectionSpinner], "Value", direction)
            app.core.common_parameters.scan_direction_initialized = true;
            annular_detector_callbacks(app, struct("Source", app.ScanDirectionSlider, ...
                "EventName", "ValueChanged", "Value", direction))
            mock_UI_callbacks(app, app.core.SettingsApp.ShowDiffractionAxes)
        end

        function open_scan_step(app)
            % The scan step field: Settings (shown if closed) > Windows > Real-space, the field focused
            settings = app.core.SettingsApp;
            settings.Settings_Fig.Visible = "on";
            figure(settings.Settings_Fig)
            settings.SettingsTabGroup.SelectedTab = settings.WindowsTab;
            settings.WindowResizeTabGroup.SelectedTab = settings.RealspaceTab;
            drawnow
            if string(settings.RealScanUnits.Value) == "pixels"
                focus(settings.RealScanUnits)            % a unit first: the step stays greyed out in pixels
            else
                focus(settings.RealScanStep)
            end
        end

        function open_calibration(app, space)
            % Where the calibration of `space` is set: the scan step ("Real"), or the diffraction
            % scale (Settings > Windows > Diffraction)
            if space == "Real"
                open_scan_step(app)
                return
            end
            settings = app.core.SettingsApp;
            settings.Settings_Fig.Visible = "on";
            figure(settings.Settings_Fig)
            settings.SettingsTabGroup.SelectedTab = settings.WindowsTab;
            settings.WindowResizeTabGroup.SelectedTab = settings.DiffractionTab;
            drawnow
            focus(settings.DiffractionScaleUnits)
        end

        function [per_pixel, units] = fft_scale(app, space)
            % Units per pixel of an image for its FFT, [] when not calibrated: the scan step for
            % "Real"; for a diffraction pattern mrad, or 1/Å when the diffraction scale is shown so
            % and the voltage is known (feedback 2026-12-22)
            if space == "Real"
                [per_pixel, units] = space_scale(app, "Real");
                if units == "px"
                    per_pixel = [];
                end
                return
            end
            per_pixel = [];
            units = "px";
            d = app.core.dataset_parameters;
            if isempty(d) || app.mradPx.Value <= 0
                return
            end
            calibrated = (isfield(app.core.common_parameters, "transmitted_beam_init") && app.core.common_parameters.transmitted_beam_init) ...
                || (isfield(d, "calibration") && ~isempty(d.calibration) && d.calibration.q_units == "mrad");
            if ~calibrated
                return
            end
            per_pixel = app.mradPx.Value;
            units = "mrad";
            f = inverse_angstrom_per_mrad(app);
            if string(app.core.SettingsApp.DiffractionScaleUnits.Value) == "invA" && ~isempty(f)
                per_pixel = per_pixel*f;
                units = "1/Å";
            end
        end

        function [step, unit] = real_roi_units(app)
            % Units per frame and their name for the ROI numbers: frames, or the scan step when ticked
            step = 1;
            unit = "fr";
            if ~isfield(app.roi_numbers, "Calibrated") || ~app.roi_numbers.Calibrated.Value
                return
            end
            [per_pixel, units] = space_scale(app, "Real");
            if ~isempty(per_pixel) && units ~= "px"
                step = per_pixel;
                unit = replace(string(units), ["A" "um"], ["Å" "µm"]);
            end
        end

        function s = real_roi_rotation_sign(app)
            % +1 if images.roi's RotationAngle turns from +x towards +y (the Quant4D convention), else -1:
            % read once from a hidden rectangle's corners, so the convention never rests on a guess
            persistent rotationSign
            if isempty(rotationSign)
                r = images.roi.Rectangle(app.core.image_axes.Real, "Position", [0 0 4 1], ...
                                         "Rotatable", true, "RotationAngle", 30, "Visible", "off");
                v = r.Vertices;
                delete(r)
                e = diff([v; v(1, :)]);
                [~, k] = max(vecnorm(e, 2, 2));             % the long (width) edge
                a = mod(atan2d(e(k, 2), e(k, 1)), 180);
                rotationSign = 1 - 2*(abs(a - 30) > 1);
            end
            s = rotationSign;
        end

        function g = real_roi_geometry(app)
            % The current ROI's numbers in frames (1-based, as Frame X/Y): center, size (full lengths),
            % angle (deg, 0..360), vertices; [] when the shape has none or there is no ROI
            g = [];
            typ = string(app.RealROIShape.Value);
            if ~isfield(app.core.annotations, "RealROI") || ~isfield(app.core.annotations.RealROI, "Real") || ...
                    ~ismember(typ, ["point" "rectangle" "ellipse" "poly"])
                return
            end
            roi = app.core.annotations.RealROI.Real;
            if isempty(roi) || ~isvalid(roi)
                return
            end
            s = real_roi_rotation_sign(app);
            switch typ
                case "point"
                    g = struct("center", roi.Position);
                case "rectangle"
                    g = struct("center", roi.Position(1:2) + roi.Position(3:4)/2, "size", roi.Position(3:4), ...
                               "angle", mod(s*roi.RotationAngle, 360));
                case "ellipse"
                    g = struct("center", roi.Center, "size", 2*roi.SemiAxes, "angle", mod(s*roi.RotationAngle, 360));
                case "poly"
                    v = roi.Position;
                    g = struct("center", mean(v, 1), "vertices", v);
            end
        end

        function refresh_real_roi_numbers(app)
            % Show the current ROI's numbers and the fields its shape has
            if ~isfield(app.roi_numbers, "Edit")
                return
            end
            n = app.roi_numbers;
            typ = string(app.RealROIShape.Value);
            sized = ismember(typ, ["rectangle" "ellipse"]);
            g = real_roi_geometry(app);
            [step, unit] = real_roi_units(app);
            app.RealROIStatus.Text = real_roi_status(app, typ, g, step, unit);
            if typ == "ellipse"
                labels = ["Axis 1" "Axis 2"];
            else
                labels = ["Width" "Height"];
            end
            n.WLabel.Text = labels(1); n.HLabel.Text = labels(2);
            n.Edit.Enable = ~isempty(g);
            if isempty(g)
                n.Edit.UserData = false;
            end
            open = isequal(n.Edit.UserData, true);
            % pressed look while open: the state buttons' green
            fig = ancestor(n.Edit, "figure");
            dark = ~isempty(fig) && isprop(fig, "Theme") && ~isempty(fig.Theme) && fig.Theme.BaseColorStyle == "dark";
            if open
                n.Edit.BackgroundColor = app.core.sys_constants.state_on_color(1 + dark, :);
            else
                n.Edit.BackgroundColor = min(1, app.core.sys_constants.background_color + 0.02);
            end

            % the flap
            n.CxLabel.Text = "Centre X";
            if typ == "point", n.CxLabel.Text = "X"; end
            set([n.CxLabel, n.Cx, n.CyLabel, n.Cy], "Visible", ~isempty(g))
            set([n.WLabel, n.W, n.HLabel, n.H, n.AngleLabel, n.Angle], "Visible", sized && ~isempty(g))
            n.Vertices.Visible = typ == "poly" && ~isempty(g);
            n.NoNumbers.Visible = isempty(g);
            [per_pixel, units] = space_scale(app, "Real");
            canCalibrate = ~isempty(per_pixel) && units ~= "px";
            n.Calibrated.Enable = canCalibrate;
            n.ScanStepLink.Visible = ~canCalibrate;
            n.UnitsNote.Visible = canCalibrate;
            if unit ~= "fr"
                n.UnitsNote.Text = sprintf("(frames × %g %s)", step, unit);
            else
                n.UnitsNote.Text = "";
            end
            if unit == "fr", format = "%.2f fr"; else, format = "%.3f " + unit; end
            set([n.Cx, n.Cy, n.W, n.H], "ValueDisplayFormat", format)
            rows = {20, 22, 22 * (sized && ~isempty(g)), 22 * (sized && ~isempty(g)), ...
                    96 * (typ == "poly" && ~isempty(g)) + 20 * isempty(g)};
            n.Flap.RowHeight = rows;
            flapHeight = open * (sum([rows{:}]) + 2*numel(rows) + 6);
            n.Flap.Visible = open;
            drawnow limitrate
            app.RealGrid.RowHeight = {24, flapHeight};
            if app.Mode.Value ~= "Preview"
                app.Quant4D_FigGrid.RowHeight{3} = 54 + flapHeight;
            end

            if isempty(g)
                return
            end
            % positions calibrated from the first frame's centre (0), as the Python version
            n.Cx.Value = (g.center(1) - (unit ~= "fr")) * step;
            n.Cy.Value = (g.center(2) - (unit ~= "fr")) * step;
            if sized
                n.W.Value = g.size(1)*step;
                n.H.Value = g.size(2)*step;
                n.Angle.Value = g.angle;
            end
            if typ == "poly"
                n.Vertices.Data = (g.vertices - (unit ~= "fr")) * step;
            end
        end

        function toggle_real_roi_flap(app, event)
            % Edit pushed: open the flap if closed, close it if open
            debug_time = tic;
            n = app.roi_numbers;
            want = ~isequal(n.Edit.UserData, true);
            n.Edit.UserData = want;
            refresh_real_roi_numbers(app)
            if want && ~isequal(n.Edit.UserData, true)
                notification_dialog(app, "warn", "This ROI has no numbers to edit (Full Image, From File, or no ROI drawn yet).", "ROI numbers");
            end
            debug_toc(app, event, "", debug_time)
        end

        function text = real_roi_status(~, typ, g, step, unit)
            % The row's summary between the shape list and Edit: a point (x, y); a rectangle
            % (height, width, angle); an ellipse (axis 1, axis 2, angle); a polygon's vertex count
            text = "";
            if isempty(g)
                return
            end
            u = "";
            offset = 0;
            if unit ~= "fr"
                u = " " + unit;
                offset = 1;                              % calibrated positions start at 0
            end
            f = @(v) string(sprintf("%.4g", v*step));
            switch typ
                case "point"
                    text = "(" + f(g.center(1) - offset) + ", " + f(g.center(2) - offset) + ")" + u;
                case "rectangle"
                    text = "(" + f(g.size(2)) + ", " + f(g.size(1)) + u + ", " + sprintf("%.4g", g.angle) + "°)";
                case "ellipse"
                    text = "(" + f(g.size(1)) + ", " + f(g.size(2)) + u + ", " + sprintf("%.4g", g.angle) + "°)";
                case "poly"
                    text = size(g.vertices, 1) + " vertices";
            end
        end

        function h = real_roi_flap_height(app)
            % Height the open Edit flap adds under the Real-space row (0 when closed)
            h = 0;
            if isfield(app.roi_numbers, "Edit") && isequal(app.roi_numbers.Edit.UserData, true)
                h = app.RealGrid.RowHeight{2};
            end
        end

        function apply_real_roi_numbers(app, which)
            % Set the ROI from the fields (`which` group changed), then update as a drag would
            n = app.roi_numbers;
            g = real_roi_geometry(app);
            if isempty(g)
                return
            end
            typ = string(app.RealROIShape.Value);
            roi = app.core.annotations.RealROI.Real;
            [step, unit] = real_roi_units(app);
            offset = double(unit ~= "fr");                   % calibrated positions start at 0
            center = g.center;
            if which == "centre"
                center = [n.Cx.Value n.Cy.Value]/step + offset;
            end
            if isfield(g, "size")
                sz = g.size; angle = g.angle;
                if ismember(which, ["size" "angle"])
                    sz = [n.W.Value n.H.Value]/step;
                    angle = n.Angle.Value;
                end
                sz = max(sz, 1e-3);
                ra = real_roi_rotation_sign(app) * mod(angle, 360);
            end
            switch typ
                case "point"
                    roi.Position = round(center);            % a point is a whole frame
                case "rectangle"
                    roi.Position = [center - sz/2, sz];
                    roi.RotationAngle = mod(ra, 360);
                case "ellipse"
                    roi.Center = center;
                    roi.SemiAxes = sz/2;
                    roi.RotationAngle = mod(ra, 360);
                case "poly"
                    if which == "vertices"
                        if ~all(isfinite(n.Vertices.Data), "all")
                            show_status(app, "Not changed: a number is needed here")
                            refresh_real_roi_numbers(app)       % puts the old numbers back
                            return
                        end
                        roi.Position = n.Vertices.Data/step + offset;
                    else
                        roi.Position = g.vertices + (center - g.center);
                    end
            end
            move_real_ROI(app, roi, struct("Source", roi, "EventName", "ROIMoved"))
        end

        function setup_state_buttons(app)
            % Every state button shows the green highlight while it is on, however its value is set
            % (by a click or by code), in every window; and again when the theme changes
            buttons = findall(app.core.ui_groups.all_figures, "Type", "uistatebutton");
            for button = reshape(buttons, 1, [])
                change_icon_background(app, button)
                try
                    addlistener(button, "Value", "PostSet", @(~,~) change_icon_background(app, button));
                catch
                    % Value not observable in this release: the callbacks above still set it
                end
            end
        end

        function sync_window_button(app, button, window)
            if isvalid(app) && isvalid(button) && isvalid(window)
                button.Value = window.Visible == "on";
                change_icon_background(app, button)
            end
        end

        function refresh_enabled_windows(app)
            % Apply both states to the visible App Designer windows.
            % The Import controls can ignore gestures until they receive
            % an enabled-state change after their initial draw.
            enable_windows(app,false)
            drawnow nocallbacks
            enable_windows(app,true)
            drawnow nocallbacks
        end

        function keep_window_on_screen(app, fig)
            % The window's whole frame inside the work area of the monitor it is on (the primary's
            % when it is on none): a window on a shorter monitor beside the primary went off its top
            % (feedback 2026-12-23).
            if fig.WindowStyle == "docked"
                return
            end
            screen = app.core.sys_constants;
            top = window_top_inset(app, fig);
            fig.Position = quant4d.fitWindowToWorkArea(fig.Position, window_work_area(app, fig), ...
                screen.title_height, screen.decor_height, screen.decor_width, top);
            settle_on_first_show(app, fig)
        end

        function tf = only_drawn_low(app, fig, placed)
            % `fig` is still where it was `placed`, or off by no more than its title and menu bars:
            % drawn there by the system, not moved by the user
            screen = app.core.sys_constants;
            bars = max(32, screen.decor_height) + max(22, screen.menu_height) + 2;
            d = abs(fig.Position - placed);
            tf = d(1) < 2 && d(2) <= bars && max(d(3:4)) <= bars;
        end

        function settle_on_first_show(app, fig)
            % A window shown for the first time can be drawn a menu bar lower than its Position,
            % which then still reads right: once it is drawn, put it where its Position says
            % (feedback 2026-12-23: sometimes Settings, sometimes an image window opened low
            % until Ctrl+Home). Once per window; not if the user has moved it meanwhile.
            if isappdata(fig, "Quant4DSettled")
                return
            end
            setappdata(fig, "Quant4DSettled", true)
            target = fig.Position;
            inset = window_top_inset(app, fig);
            place_later(app, 0.4, @settle)

            function settle()
                try
                    if ~isvalid(app) || ~isvalid(fig)
                        return
                    end
                    if fig.Visible ~= "on" || app.startingUp
                        % try again when it is shown; place_windows_after_startup sees to the startup
                        rmappdata(fig, "Quant4DSettled")
                    elseif quant4d.internal.interruptsApp()
                        place_later(app, 0.5, @settle)
                    elseif only_drawn_low(app, fig, target)
                        % the frame's top where it was meant to be, its height now known
                        target(2) = target(2) + inset - window_top_inset(app, fig);
                        move_window(app, fig, target)
                    end
                catch
                end
            end
        end

        function place_later(~, delay, place)
            % Run `place` from a timer in `delay` seconds, to put windows in place once they are drawn.
            % `place` moves and draws windows, so it must not run in the middle of the app's own code,
            % where it can start a draw inside another and hang MATLAB: it checks
            % quant4d.internal.interruptsApp and calls place_later again until the app is idle.
            % (The timer is deleted from its StopFcn: deleting it from its own TimerFcn warned "You are
            % deleting one or more running timer objects", feedback 2026-12-23)
            t = timer("Name", "Quant4D place windows", "StartDelay", delay, "ExecutionMode", "singleShot", ...
                "TimerFcn", @(~, ~) place(), "StopFcn", @(src, ~) delete(src));
            start(t)
        end

        function area = window_work_area(app, fig)
            % The work area (taskbar left out) of the monitor `fig` is on.
            screen = app.core.sys_constants;
            workAreas = zeros(0, 4);
            if isfield(screen, "work_areas")
                workAreas = screen.work_areas;
            end
            area = quant4d.internal.currentWorkArea(fig.Position, screen.monitor_positions, ...
                screen.screen_avail, workAreas);
        end

        function enable_virtual_aperture_UI(app)
            % Function to update UI enable/disable states
            %
            % Parameters:
            %    app (Quant4D)
            %
            % Returns:
            %    None
        
            % Enable/Disable mirror UIs, except `app.VirtualApertureMirror`
            set(setdiff(app.VirtualApertureMirrorGrid.Children,app.VirtualApertureMirror), ...
                "Enable", switch_on_off(app, app.VirtualApertureMirror.Value))
        end

        function limit_virtual_aperture_UI(app)
            % Function to update UIs Limits/Labels for coordinate options
            %
            % Parameters:
            %    app (Quant4D)
            %
            % Returns:
            %    None
        
            % set virtual aperture step size to 1/4 diffraction scale (mrad/pixel)
            step_size = 0.25*app.core.diff_scale; 
            unit = app.core.SettingsApp.detector_coordinate_unit();
        
            % reflect the coordinate system choice in the UI elements
            if app.DetectorCoordinateSystem.Value == "Polar"
                x_limits = [0, min([app.core.center, app.core.dataset_parameters.n_pixels-app.core.center]*2^.5)*app.core.diff_scale];
                y_limits = [-1 1]*180;
                x_text = 'Distance';
                y_text = 'Rotation';
                y_unit = "°";
                y_step = 4;
            else
                x_limits = (app.TransBeamX.Limits-app.core.center_rel(1))*app.core.diff_scale;
                y_limits = (app.TransBeamY.Limits-app.core.center_rel(2))*app.core.diff_scale;
                x_text = 'X'; 
                y_text = 'Y';
                y_unit = " " + unit;
                y_step = step_size;
            end
            
            % update limits for sliders and numeric spinners
            set([app.VirtualApertureX; ...
                 app.VirtualApertureXSpinner; ...
                 app.VirtualApertureY; ...
                 app.VirtualApertureYSpinner; ...
                 app.VirtualApertureRSpinner], ...
                {"Limits"}, ...
                {x_limits; ...
                 x_limits; ...
                 y_limits; ...
                 y_limits; ...
                 app.TransBeamR.Limits*app.core.diff_scale})
        
            % update labels
            set([app.VrApXLabel; ...
                 app.VrApYLabel], ...
                {'Text'}, ...
                {x_text; ...
                 y_text})

            % the unit is shown inside the numeric boxes
            set([app.VirtualApertureXSpinner; ...
                 app.VirtualApertureYSpinner; ...
                 app.VirtualApertureRSpinner], ...
                {'ValueDisplayFormat'}, ...
                {"%.2f " + unit; ...
                 "%.2f" + y_unit; ...
                 "%.2f " + unit})
        
            % update step size for numeric spinner
            set([app.VirtualApertureXSpinner; ...
                 app.VirtualApertureYSpinner; ...
                 app.VirtualApertureRSpinner], ...
                {'Step'}, ...
                {step_size; ...
                 y_step; ...
                 step_size})
        end

        function draw_virtual_aperture_annotation(app)
            % Function to draw virtual aperture annotations
            %
            % Parameters:
            %    app (Quant4D)
            %
            % Returns:
            %    None
            
                % clear any previous virtual aperture annotations
                delete(findobj(app.core.image_axes.Diffraction, "Tag","VrApertAnnot"))
            
                % plot the apertures, and only allow the first one to be interactive
                app.core.annotations.VrAp = gobjects(app.VirtualApertureSymmetry.Value*(1+app.VirtualApertureMirror.Value), 1);
                for i = 1:numel(app.core.annotations.VrAp)
                    app.core.annotations.VrAp(i) = drawcircle(app.core.image_axes.Diffraction, ...
                                                         "Center", app.core.common_parameters.virtual_aperture_center, ...
                                                         "Radius", app.VirtualApertureR.Value, ...
                                                         "Color","r", ...
                                                         "FaceAlpha", 0, ...
                                                         "Deletable", 0, ...
                                                         "InteractionsAllowed", "none", ...
                                                         "Tag","VrApertAnnot");
                end
                
                % Make sure the draggable annotations are at the front
                bringToFront(app.core.annotations.VrAp(1));
            
                % set aperture annotation parameters
                set(app.core.annotations.VrAp(1), ...
                    "InteractionsAllowed", "all", ...
                    "DrawingArea", "unlimited")
                
                % add listeners to main virtual aperture annotation
                app.core.annotations.VrAp(1).UserData.Move = addlistener(app.core.annotations.VrAp(1), "ROIMoved", @app.move_virtual_aperture);
                addlistener(app.core.annotations.VrAp(1), "MovingROI", @app.move_virtual_aperture);
                add_snap_menu(app, app.core.annotations.VrAp(1), @() snap_virtual_aperture(app))
            
                % Mirror line/point annotations
                app.core.annotations.VrApMirL = drawline(app.core.image_axes.Diffraction, ...
                                                    "Position", [0 0; app.core.dataset_parameters.n_pixels], ...
                                                    "Color", [0 0.7 0], ...
                                                    "StripeColor", "k", ...
                                                    "LineWidth", 1.5, ...
                                                    "EdgeAlpha", 0.7, ...
                                                    "InteractionsAllowed", "none", ...
                                                    "Visible", app.VirtualApertureMirror.Value, ...
                                                    "Deletable", false, ...
                                                    "Tag","VrApertAnnot");
            
                app.core.annotations.VrApMirP = drawpoint(app.core.image_axes.Diffraction, ...
                                                     "Position", [min(app.core.dataset_parameters.n_pixels)/4 0] + app.core.center, ...
                                                     "Color", "g", ...
                                                     "MarkerSize", 8, ...
                                                     "Visible", app.VirtualApertureMirror.Value, ...
                                                     "Deletable", 0, ...
                                                     "Tag", "VrApertAnnot");
            
                % add listeners to the mirror line point
                app.core.annotations.VrApMirP.UserData.Move = addlistener(app.core.annotations.VrApMirP, "ROIMoved", @app.move_virtual_aperture);
                addlistener(app.core.annotations.VrApMirP, "MovingROI", @app.move_virtual_aperture);
            end

        function add_snap_menu(app, roi, snap)
            % "Snap to Disk" on the right-click menu of an aperture, custom or virtual; it calls `snap`
            if isempty(roi.ContextMenu)
                roi.ContextMenu = uicontextmenu(app.core.figures.Diffraction);
            end
            uimenu(roi.ContextMenu, "Text", "Snap to Disk", "Tag", "SnapToDisk", ...
                   "Separator", "on", ...
                   "Tooltip", "Centre the aperture on the diffraction disk under it (its radius stays)", ...
                   "MenuSelectedFcn", @(~, ~) snap());
        end

        function fit = fit_disk_at(app, point)
            % The diffraction disk under `point` (quant4d.fitDisk). The fit starts from the transmitted
            % beam's radius, which every disk shares. The status line says how far away the disk is,
            % or that there is none (fit.found is false).
            fit = quant4d.fitDisk(quant4d.internal.gather(app.core.images.Diffraction).', point, app.TransBeamR.Value);
            if fit.found
                show_status(app, sprintf("Snapped to disk: moved %.1f px, disk radius %.1f px", ...
                    hypot(fit.center(1) - point(1), fit.center(2) - point(2)), fit.radius))
            else
                show_status(app, "No disk found here")
            end
        end

        function snap_virtual_aperture(app)
            % Snap to Disk in Virtual Aperture mode: the draggable aperture is centred on the disk
            % under it and keeps its radius; its symmetry and mirror copies follow, as in a drag
            roi = app.core.annotations.VrAp(1);
            fit = fit_disk_at(app, roi.Center);
            if fit.found
                roi.Center = fit.center;
                move_virtual_aperture(app, roi, struct("Source", roi, "EventName", "ROIMoved"))
            end
        end

        function move_virtual_aperture(app, source, event)
            % Live update function for virtual aperture annotations
            %
            % Parameters:
            %    app (Quant4D)
            %    source (images.roi.Circle | images.roi.Point) : virtual aperture annotations
            %    event (event.EventData) : ROIMoved, MovingROI
            %
            % Returns:
            %    None
        
            % To determine real-time values
            transmitted_beam_center = app.core.center_rel;
            scale = app.core.diff_scale;
            num_pix = app.core.dataset_parameters.n_pixels;
            mirror_angle = app.VirtualApertureMirrorRotation.Value;
            radius = app.VirtualApertureR.Value;
            virtual_aperture_center = app.core.common_parameters.virtual_aperture_center;
            
            switch source
                case app.core.annotations.VrAp(1)
                    radius = source.Radius;
                    virtual_aperture_center = source.Center;
            
                case {app.VirtualApertureX app.VirtualApertureXSpinner app.VirtualApertureY app.VirtualApertureYSpinner}
                    % Potentially converting from polar/relative/mrad to Cartesian absolute pixel coordinates
                    x = app.VirtualApertureX.Value;
                    y = app.VirtualApertureY.Value;
            
                    if ismember(source, [app.VirtualApertureX app.VirtualApertureXSpinner])
                        x = event.Value;
                    else
                        y = event.Value;
                    end
            
                    if app.DetectorCoordinateSystem.Value == "Cartesian"
                        virtual_aperture_center = [x y]/scale + transmitted_beam_center;
                    else
                        [x,y] = pol2cart(deg2rad(y), x/scale);
                        virtual_aperture_center = app.core.center+[x y];
                    end
            
                case app.VirtualApertureR
                    radius = event.Value;
            
                case app.VirtualApertureRSpinner
                    radius = event.Value/scale;
            
                case app.VirtualApertureReset
                    radius = app.TransBeamR.Value;
                    virtual_aperture_center = transmitted_beam_center;
            
                case {app.VirtualApertureRotateCCW app.VirtualApertureRotateCW} % Rotation buttons
                    % Clockwise if odd numbers of "Reverse X"
                    % "Reverse Y" "Rotate Clockwise" are true
                    rot = app.VirtualApertureRotationStep.Value * (1-2*rem(app.core.SettingsApp.ReverseDiffractionX.Value+app.core.SettingsApp.ReverseDiffractionY.Value+(source == app.VirtualApertureRotateCW), 2));
                    virtual_aperture_center = (virtual_aperture_center-transmitted_beam_center)*rotation_matrix(app, rot)+transmitted_beam_center;
            
                case {app.VirtualApertureMirrorRotation app.VirtualApertureMirrorRotationSpinner}
                    % update the mirror line position
                    mirror_angle = event.Value;
            
                case app.core.annotations.VrApMirP
                    mirror_position = source.Position - transmitted_beam_center;
                    mirror_angle = atan2d(mirror_position(2), mirror_position(1));
            end
            
            % Restrict aperture location/size
            radius = min(radius, app.core.common_parameters.max_radius);
            virtual_aperture_center(virtual_aperture_center > num_pix) = num_pix(virtual_aperture_center > num_pix);
            virtual_aperture_center(virtual_aperture_center < 1) = 1;
            app.core.common_parameters.virtual_aperture_center = virtual_aperture_center;
            
            % Update GUI with Limits check
            xy_limits = [app.VirtualApertureX.Limits; app.VirtualApertureY.Limits]';
            
            if app.DetectorCoordinateSystem.Value == "Cartesian"
                xyui = (virtual_aperture_center - transmitted_beam_center)*scale;
            else % "Polar"
                xyui = virtual_aperture_center - transmitted_beam_center;
                [theta, rho] = cart2pol(xyui(1), xyui(2));
                xyui = [rho*scale, rad2deg(theta)];
            end
            
            % Limit check
            xyui = clip(xyui, xy_limits(1,:), xy_limits(2,:));
            
            set_external_source(app, event, ...
                [app.VirtualApertureR; ...
                app.VirtualApertureRSpinner; ...
                app.VirtualApertureX; ...
                app.VirtualApertureXSpinner; ...
                app.VirtualApertureY; ...
                app.VirtualApertureYSpinner], ...
                {"Value"}, ...
                {radius; ...
                min(radius*scale, app.core.common_parameters.max_radius*scale); ...
                xyui(1); ...
                xyui(1); ...
                xyui(2); ...
                xyui(2)})
            
            set_external_source(app, event, ...
                [app.VirtualApertureMirrorRotation; ...
                app.VirtualApertureMirrorRotationSpinner], ...
                "Value", mirror_angle)
            
            % Early return if only updating for coordinate options
            if source == app.DetectorCoordinateSystem
                return;
            end
            
            % Update ROIs
            [theta, rho] = cart2pol(virtual_aperture_center(1) - transmitted_beam_center(1), ...
                virtual_aperture_center(2) - transmitted_beam_center(2));
            
            angles = rad2deg(theta) + (0 : 360/app.VirtualApertureSymmetry.Value : 360*(1-1/app.VirtualApertureSymmetry.Value))';
            virtual_aperture_center_new = rho*[cosd(angles) sind(angles)];
            
            % If mirrored, double the amount of center positions
            if app.VirtualApertureMirror.Value
                R_mirror = rotation_matrix(app, 90 - mirror_angle);
                virtual_aperture_center_new = [virtual_aperture_center_new; virtual_aperture_center_new*R_mirror.*[-1 1]*(R_mirror')];
            end
            
            % Relative -> Absolute
            virtual_aperture_center_new = virtual_aperture_center_new + transmitted_beam_center;
            set(app.core.annotations.VrAp, ...
                {"Center"}, num2cell(virtual_aperture_center_new,2), ...
                'Radius', radius)
            
            % Update mirror line ROIs, whether visible or not, deal
            % with any Infs by clipping to [-1e9, 1e9]
            pos = [[1;app.core.dataset_parameters.n_pixels(1)], tand(mirror_angle)*([1;app.core.dataset_parameters.n_pixels(1)] - transmitted_beam_center(1)) + transmitted_beam_center(2)];
            pos = clip(pos,-1e9,1e9);
            app.core.annotations.VrApMirL.Position = pos;
            
            [x,y] = pol2cart(deg2rad(mirror_angle), sqrt(sum((app.core.annotations.VrApMirP.Position - transmitted_beam_center).^2)));
            
            % Restrict point within plot
            xy_point = [x y] + transmitted_beam_center;
            xy_point(xy_point > num_pix) = num_pix(xy_point > num_pix);
            xy_point(xy_point < 1) = 1;
            set_external_source(app, event, app.core.annotations.VrApMirP, "Position", xy_point)
            
            % Whether to update images
            if app.core.SettingsApp.to_update_image(event)
                % Generate mask
                mask_vr = false(app.core.dataset_parameters.n_pixels);
                for i = 1:numel(app.core.annotations.VrAp)
                    mask_vr = mask_vr | createMask(app.core.annotations.VrAp(i), app.core.image_displays.Diffraction)';
                end
            
                % Invert mask?
                if app.VirtualApertureInvert.Value
                    mask_vr = 1 - mask_vr;
                end
            
                app.core.images.DiffractionMask = mask_vr;
                app.core.images.Real = gather(reshape(reshape(mask_vr,1,[])*app.core.data, app.core.dataset_parameters.n_frames));
                plot_all_patterns(app, event)
            end
        end

        function auto_align(app)
            % Auto-align transmitted beam
            %
            % Parameters:
            %    app (Quant4D)
            %
            % Returns:
            %    None

            % display a progress dialog
            app.core.tmp_variables.progress_dialog = progress_dialog(app, 'Finding transmitted beam ...', "Auto Alignment");

            % Align transmitted beam by trying to find the transmitted
            % disk in the diffraction pattern (app.images.Diffraction),
            % apply slight Gaussian blur of 5 pixels to help the fit if
            % necessary
            try
                warning("off");
                [trans_beam_center, trans_beam_radius, ~] = imfindcircles(app.core.images.Diffraction*(-1)^app.core.SettingsApp.DispColorMapInvert.Value, [1 round(max(app.core.dataset_parameters.n_pixels)/2)]);
                if isempty(trans_beam_center)
                    [trans_beam_center, trans_beam_radius, ~] = imfindcircles(imgaussfilt(app.core.images.Diffraction*(-1)^app.core.SettingsApp.DispColorMapInvert.Value,5), [1 round(max(app.core.dataset_parameters.n_pixels)/2)]);
                end
                warning("on");
            catch
                trans_beam_center = [];
                trans_beam_radius = [];
            end
            trans_beam_center = fliplr(trans_beam_center);

            % Close the progress bar
            delete(app.core.tmp_variables.progress_dialog);

            % Store old transmitted beam values
            transBeam_old = [app.core.center app.TransBeamR.Value];

            % Find circle closest to the center of the diffraction
            % pattern, plot for user confirmation
            if isempty(trans_beam_center)
                notification_dialog(app, ...
                    "warn", ...
                    "No transmitted beam detected. Please align the transmitted beam manually.", ...
                    "Auto-align Failed");
                selection = "No. Revert";
            else
                % Assign radius and center value(s) found above using
                % imfindcircles based on whichever is found to be
                % closest to the diffraction pattern center
                % `app.common_parameters.diffraction_center`
                [~,im] = min(sqrt(sum((trans_beam_center-app.core.common_parameters.diffraction_center).^2,2)));
                app.TransBeamX.Value = trans_beam_center(im,1);
                app.TransBeamY.Value = trans_beam_center(im,2);
                app.TransBeamR.Value = trans_beam_radius(im);

                % To update annotation/panel values
                transmitted_beam_callbacks(app,struct("Source", "", "EventName", ""));

                % don't ask the user for feedback on the initial run of
                % autoAlign(app)
                if app.core.common_parameters.transmitted_beam_init
                    selection = notification_dialog(app,'quest', "Is the auto-alignment correct?",'Auto-align',["Yes", "No. Revert"]);
                else
                    selection = "Yes";
                end
            end

            % Revert alignment if not correctly detected
            if selection == "No. Revert"
                app.TransBeamX.Value = transBeam_old(1);
                app.TransBeamY.Value = transBeam_old(2);
                app.TransBeamR.Value = transBeam_old(3);
            end
        end

        function cross_align(app)
            % Function to align the transmitted beam to the intersection of two lines
            %
            % Parameters:
            %    app (Quant4D)
            %
            % Returns:
            %    None

            % draw two line annotations
            app.core.annotations.line1 = drawline("Parent", app.core.image_axes.Diffraction, ...
                                             "Position", app.core.dataset_parameters.n_pixels.*[1 1;3 3]/4, ...
                                             "Color", "r", ...
                                             "Deletable",false);

            app.core.annotations.line2 = drawline("Parent", app.core.image_axes.Diffraction, ...
                                             "Position", app.core.dataset_parameters.n_pixels.*[1 3;3 1]/4, ...
                                             "Color", "r", ...
                                             "Deletable",false);

            % add listeners to the annotations
            addlistener(app.core.annotations.line1, "ROIMoved", @find_intersection);
            addlistener(app.core.annotations.line1, "MovingROI", @find_intersection);
            addlistener(app.core.annotations.line2, "ROIMoved", @find_intersection);
            addlistener(app.core.annotations.line2, "MovingROI", @find_intersection);

            % initialize transmitted beam to the intersection point of the two
            % line annotations
            find_intersection()

            % Wait for the user to confirm before finishing
            h = helpdlg('Push OK when finished');
            h.Units = 'pixels';
            h.Position(1:2) = app.Quant4D_Fig.Position(1:2) + [0, (app.Quant4D_Fig.Position(4) - h.Position(4))/2];
            enable_windows(app, false)
            app.core.figures.Diffraction.UserData.grayout.Visible = false;
            app.core.SettingsApp.SettingsPanel.Enable = true;
            uiwait(h);
            enable_windows(app, true)

            % clear line annotations
            delete(app.core.annotations.line1)
            delete(app.core.annotations.line2)

            function find_intersection(~,~)
                % Internal function to find the intersection point of two lines
                % and set the transmitted beam location accordingly.
                %
                % Parameters:
                %    source (images.roi.Line): line annotation (unused)
                %    event: even Class (unused)
                %
                % Returns:
                %    None

                % get point-pairs
                x1 = app.core.annotations.line1.Position(1,1);
                x2 = app.core.annotations.line1.Position(2,1);
                x3 = app.core.annotations.line2.Position(1,1);
                x4 = app.core.annotations.line2.Position(2,1);

                y1 = app.core.annotations.line1.Position(1,2);
                y2 = app.core.annotations.line1.Position(2,2);
                y3 = app.core.annotations.line2.Position(1,2);
                y4 = app.core.annotations.line2.Position(2,2);

                % get intersection from 4 point-pairs
                app.core.center = [x1*y2-x2*y1, x3*y4-x4*y3] / ...
                                [   y2-y1,  y4-y3;
                                -(x2-x1),-(x4-x3)];

                % send values to transmitted beam UI elements
                app.TransBeamX.Value = app.core.center(1);
                app.TransBeamXSpinner.Value = app.core.center(1);
                app.TransBeamY.Value = app.core.center(2);
                app.TransBeamYSpinner.Value = app.core.center(2);

                % update global center
                app.core.annotations.TransBeam.Center = app.core.center;

            end
        end

        function move_transmitted_beam(app, source, event)
            % Function to sync UIs/ROIs depending on the central beam location
            %
            % Parameters:
            %    app (Quant4D)
            %    source (images.roi.Circle) : transmitted beam annotation
            %    event (event.EventData) : ROIMoved, MovingROI
            %
            % Returns:
            %    None

            trans_beam_center = [app.TransBeamX.Value, app.TransBeamY.Value];
            radius = app.TransBeamR.Value;
            alpha = app.Alpha.Value;
            mrad_per_px = alpha/radius;
            n_pixels = app.core.dataset_parameters.n_pixels;

            if isempty(findobj(app.core.image_axes.Diffraction, "Tag","TransBeamAnnot"))
                app.core.annotations.TransBeam = []; % If ROI is not plotted
            else
                switch event.Source
                    case {app.TransBeamX, app.TransBeamXSpinner}
                        % Force X >= 1
                        trans_beam_center(1) = max(1, event.Value);

                    case {app.TransBeamY, app.TransBeamYSpinner}
                        % Force Y >= 1
                        trans_beam_center(2) = max(1, event.Value);

                    case {app.TransBeamR, app.TransBeamRSpinner}
                        % Radius
                        radius = event.Value;

                    case app.Alpha
                        % Calculate the diffraction scale
                        alpha = event.Value;

                    case app.mradPx
                        % Manually set the diffraction scale
                        mrad_per_px = event.Value;
                        alpha = mrad_per_px*radius;

                    case app.core.annotations.TransBeam
                        % ROI
                        trans_beam_center = source.Center;
                        radius = source.Radius;
                end
                if event.Source ~= app.mradPx
                    mrad_per_px = alpha/radius;
                end
            end

            % Restrict transmitted beam location/size
            %center(center > n_pixels) = n_pixels(center > n_pixels);
            %center(center < 1) = 1;
            trans_beam_center = clip(trans_beam_center, 1, n_pixels);
            app.core.center = trans_beam_center;

            % Find the max allowed radius to the furthest corner from `center`
            app.core.common_parameters.max_radius = ceil(sqrt(sum((abs(app.core.common_parameters.diffraction_center-trans_beam_center) + app.core.common_parameters.diffraction_center -1).^2)));

            % make sure r is not larger than the max radius; cannot be
            % 0 so clip to eps
            radius = clip(radius, eps, app.core.common_parameters.max_radius);

            % Update UI limits
            set([app.TransBeamR, ...
                app.TransBeamRSpinner], ...
                "Limits", ...
                [eps(), app.core.common_parameters.max_radius])

            radiusLimits = [0 app.core.common_parameters.max_radius];
            app.VirtualApertureR.Limits = radiusLimits;

            % Update UI values
            set_external_source(app, ...
                event, ...
                [app.TransBeamR; ...
                app.TransBeamX; ...
                app.TransBeamY; ...
                app.TransBeamRSpinner; ...
                app.TransBeamXSpinner; ...
                app.TransBeamYSpinner; ...
                app.Alpha; ...
                app.mradPx], ...
                {"Value"}, ...
                {radius; ...
                trans_beam_center(1); ...
                trans_beam_center(2); ...
                radius; ...
                trans_beam_center(1); ...
                trans_beam_center(2); ...
                alpha; ...
                mrad_per_px})

            % set the annular integration step size based on max radius
            % (convert to mrad for the UI); default to stepping each
            % pixel, with a max of 250 steps, otherwise pre-calculation
            % of the annular images can get quite slow
            % (a whole number of steps fits the beam's radius, so an annulus can be set to alpha)
            if ~isfield(app.core.previous_values, "annular_step_manual")
                width = max(1, app.core.common_parameters.max_radius/250);
            else
                width = app.AnnularStep.Value/max(app.mradPx.Value, eps);
            end
            width = quant4d.internal.fitRingStep(width, radius, app.mradPx.Value);
            app.AnnularStep.Value = app.mradPx.Value * width;
            edges = quant4d.internal.ringEdges(width, app.core.common_parameters.max_radius);
            full = app.AnnularRadiusRange.Value(2) >= app.AnnularRadiusRange.Limits(2);
            app.AnnularRadiusRange.Limits = [0 edges(end)];       % the outermost ring included
            if full                                               % a detector out to the last ring stays that
                app.AnnularRadiusRange.Value = [min(app.AnnularRadiusRange.Value(1), width*(numel(edges)-2)) edges(end)];
            end

            % Update ROI
            set(app.core.annotations.TransBeam,"Center",trans_beam_center,'Radius',radius)

            % Update global coordinate properties
            app.core.SettingsApp.detector_coordinates_callbacks(event)

            % Settings > Windows > Diffraction > Scale and the scale bars follow mrad/px
            app.core.SettingsApp.show_diffraction_scale()
            refresh_scale_bars(app, "Diffraction")
        end

        %% Calibration (3.1, ported from the Python version)
        function set_import_scan_step(app, step, units)
            % Fill the Import window's Scan Step (a new file: its calibration, or uncalibrated)
            %
            % Parameters:
            %    app (Quant4D)
            %    step (double) : distance between neighbouring probe positions in the file
            %    units (str) : unit as the file spells it; "pixels" = uncalibrated

            arguments
                app
                step (1,1) double = 1
                units {mustBeTextScalar} = "pixels"
            end
            set_scan_units(app, app.core.ImportApp.ImportScanUnits, units)
            if app.core.ImportApp.ImportScanUnits.Value == "pixels" || ~(step > 0)
                step = 1;
            end
            app.core.ImportApp.ImportScanStep.Value = step;
            sync_import_scan_step(app)
        end

        function set_scan_units(~, dropdown, units)
            % Select a scan-step unit in `dropdown`, adding a unit it does not list (e.g. "m")
            code = quant4d.scanUnits(units);
            if ~ismember(code, string(dropdown.ItemsData))
                dropdown.Items{end+1} = char(code);
                dropdown.ItemsData{end+1} = char(code);
            end
            dropdown.Value = char(code);
        end

        function sync_import_scan_step(app)
            % The Import window's step is editable only when calibrated (px means one probe position)
            calibrated = app.core.ImportApp.ImportScanUnits.Value ~= "pixels";
            app.core.ImportApp.ImportScanStep.Enable = calibrated;
            if ~calibrated
                app.core.ImportApp.ImportScanStep.Value = 1;
            end
        end

        function info = emd_info(app, file)
            % `quant4d.readEmdInfo` of the Import window's file, read once per file
            arguments
                app
                file = string(app.core.ImportApp.ImportFilePath.Value)
            end
            if ~isfile(file)
                info = [];
                return
            end
            if ~isfield(app.core.tmp_variables, "emd") || ~isequal(app.core.tmp_variables.emd.file, file) ...
                    || ~isequal(app.core.tmp_variables.emd.date, dir(file).datenum)
                app.core.tmp_variables.emd = struct("file", file, "date", dir(file).datenum, ...
                                               "info", quant4d.readEmdInfo(file));
            end
            info = app.core.tmp_variables.emd.info;
        end

        function refresh_calibration_notes(app)
            % Redo the calibration part of the file notes (the voltage converts 1/Å and 1/nm)
            if ~isfield(app.core.tmp_variables, "file_notes")
                return
            end
            app.core.ImportApp.ImportFileMetadata.Value = app.core.tmp_variables.file_notes + app.core.ImportApp.calibration_notes(false);
        end

        function write_export_metadata(app, file, pixels_dist, pixels_start, n_pixels, frames_dist, frames_start, n_frames)
            % Attributes of the group /metadata of an HDF5 export, as the Python version writes
            % them: coordinates 0-based (x, y), scan step per exported position
            fid = H5F.open(file, "H5F_ACC_RDWR", "H5P_DEFAULT");
            gid = H5G.create(fid, "/metadata", "H5P_DEFAULT", "H5P_DEFAULT", "H5P_DEFAULT");
            H5G.close(gid);
            H5F.close(fid);
            meta = export_metadata(app, pixels_dist, pixels_start, n_pixels, frames_dist, frames_start, n_frames);
            for k = string(fieldnames(meta))'
                v = meta.(k);
                if isstring(v)
                    v = char(v);
                elseif islogical(v)
                    v = uint8(v);               % (h5writeatt does not take logical values)
                end
                h5writeatt(file, "/metadata", k, v);
            end
        end

        function meta = export_metadata(app, pixels_dist, pixels_start, n_pixels, frames_dist, frames_start, n_frames)
            % What is known about the dataset and the export, stored with HDF5 and EMD
            % exports (the Python version's _metadata)
            d = app.core.dataset_parameters;
            meta = struct( ...
                "software", "Quant4D (MATLAB)", ...
                "source_file", string(d.file_path), ...
                "source_scan_xy", d.n_frames, ...
                "source_detector_xy", d.n_pixels, ...
                "scan_start_xy", frames_start - 1, ...
                "scan_count_xy", n_frames, ...
                "scan_sampling", frames_dist, ...
                "detector_start_xy", pixels_start - 1, ...
                "detector_count_xy", n_pixels, ...
                "detector_binning", pixels_dist, ...
                "detector_xy_swapped", logical(quant4d.internal.getfieldOr(d, "transposed", false)), ...
                "scan_step", d.scan_step * frames_dist, ...
                "scan_step_units", d.scan_units, ...
                "accelerating_voltage_kV", d.kV);
            if app.core.common_parameters.transmitted_beam_init
                b0 = app.core.center - 1;
                meta.beam_center_xy_source = b0;
                meta.beam_center_xy = (b0 - (pixels_start - 1) + 0.5) / pixels_dist - 0.5;
                meta.beam_radius_px = app.TransBeamR.Value / pixels_dist;
                meta.convergence_semiangle_mrad = app.Alpha.Value;
                meta.mrad_per_px = app.mradPx.Value * pixels_dist;
            end
        end

        function cal = export_calibration(app, meta)
            % py4DSTEM calibration of the exported pixels (the Python version's emdCalibration):
            % detector pixels in mrad once the transmitted beam is set (binning multiplies the
            % pixel size); the scan step is the dataset's times the export sampling
            cal = quant4d.calibration("r_pixel_size", meta.scan_step, "r_units", meta.scan_step_units);
            if isfield(meta, "beam_center_xy")
                cal.beam_xy = meta.beam_center_xy;
                cal.q_pixel_size = meta.mrad_per_px;
                cal.q_units = "mrad";
                cal.probe_semiangle_mrad = meta.convergence_semiangle_mrad;
                cal.probe_radius_px = meta.beam_radius_px;
            end
        end

        function [images, skipped] = export_images(app, pixels_dist, pixels_start, n_pixels, frames_dist, frames_start, n_frames)
            % The images selected on the Save Images tab, cropped/sampled/binned like the
            % dataset, for an EMD export (children of the DataCube); images not computed yet
            % or not of the scan's or the detector's size are skipped (Python's emdImages)
            images = struct("name", {}, "data", {}, "space", {});
            skipped = strings(1, 0);
            for id = reshape(string(app.core.ExportApp.SaveImageList.Value), 1, [])
                space = app.core.image_axes.(id).UserData.space;
                im = [];
                if isfield(app.core.images, id)
                    im = gather(app.core.images.(id));
                end
                if space == "Real" && isequal(size(im), app.core.dataset_parameters.n_frames) && isreal(im)
                    rows = frames_start(1) + (0:n_frames(1) - 1)*frames_dist;
                    cols = frames_start(2) + (0:n_frames(2) - 1)*frames_dist;
                    images(end+1) = struct("name", id, "data", single(im(rows, cols)), "space", "real"); %#ok<AGROW>
                elseif space == "Diffraction" && isequal(size(im), app.core.dataset_parameters.n_pixels) && isreal(im)
                    part = double(im(pixels_start(1) + (0:n_pixels(1)*pixels_dist - 1), ...
                                     pixels_start(2) + (0:n_pixels(2)*pixels_dist - 1)));
                    images(end+1) = struct("name", id, "data", single(quant4d.internal.bin(part, pixels_dist)), "space", "dfrn"); %#ok<AGROW>
                else
                    skipped(end+1) = id; %#ok<AGROW>
                end
            end
        end

        function ext = export_extension(app)
            % File extension of the selected export format; a py4DSTEM EMD file is HDF5
            ext = string(app.core.ExportApp.ExportDataType.Value);
            if ext == "emd"
                ext = "h5";
            end
        end

        function f = bandpass_scale(app, unit)
            % Display units per Fourier pixel of the bandpass filter, or [] if not available:
            % px 1; 1/Å 1/(NFrX * scan step in Å); mrad that times 1000*lambda (Python's bandpassScale)
            arguments
                app
                unit {mustBeTextScalar} = string(app.core.SettingsApp.BandpassUnits.Value)
            end
            f = [];
            if string(unit) == "px"
                f = 1;
                return
            end
            d = app.core.dataset_parameters;
            angstrom = dictionary(["pm" "A" "nm" "um"], [0.01 1 10 1e4]);
            if isempty(d) || ~isfield(d, "scan_units") || ~isKey(angstrom, d.scan_units) || ~(d.scan_step > 0)
                return
            end
            per_A = 1 / (d.n_frames(1) * d.scan_step * angstrom(d.scan_units));   % 1/Å per Fourier pixel
            if string(unit) == "invA"
                f = per_A;
            elseif isfield(d, "kV") && ~isnan(quant4d.mradPerUnit("A^-1", d.kV))
                f = per_A * quant4d.mradPerUnit("A^-1", d.kV);
            end
        end

        function kmax = bandpass_max(app)
            % The corner of the scan's Fourier transform, in Fourier pixels
            n = app.core.dataset_parameters.n_frames;
            kmax = max(1, ceil(double(n(1)) * hypot(0.5, 0.5)));         % half a cycle per pixel along x and y
        end

        function line = describe_scan_step(app)
            % "1 nm (file 0.5 nm × sampling 2)" for the dataset info
            d = app.core.dataset_parameters;
            [~, units] = quant4d.scanUnits(d.scan_units);
            line = sprintf("%g %s", d.scan_step, units);
            if d.frames_sampling > 1 || d.scan_step_file ~= d.scan_step
                line = line + sprintf(" (file %g %s × sampling %d)", d.scan_step_file, units, d.frames_sampling);
            end
        end

        function show_scan_step(app)
            % Settings > Windows > Real-space: the loaded data's scan step
            if isempty(app.core.dataset_parameters)
                return
            end
            set_scan_units(app, app.core.SettingsApp.RealScanUnits, app.core.dataset_parameters.scan_units)
            app.core.SettingsApp.RealScanStep.Value = app.core.dataset_parameters.scan_step;
            app.core.SettingsApp.RealScanStep.Enable = app.core.dataset_parameters.scan_units ~= "pixels";
        end

        function f = inverse_angstrom_per_mrad(app)
            % 1/Å per mrad at the imported dataset's voltage, or [] without one
            f = [];
            if ~isempty(app.core.dataset_parameters) && isfield(app.core.dataset_parameters, "kV") && app.core.dataset_parameters.kV > 0
                f = 1 / quant4d.mradPerUnit("A^-1", app.core.dataset_parameters.kV);
            end
        end

        function diffraction_scale_edited(app)
            % The Scale field was edited: set mrad/px from it (which recalculates through the beam)
            unit = string(app.core.SettingsApp.DiffractionScaleUnits.Value);
            if unit == "px"
                return
            end
            f = 1;
            if unit == "invA"
                f = inverse_angstrom_per_mrad(app);
                if isempty(f)
                    return
                end
            end
            v = app.core.SettingsApp.DiffractionScaleSetting.Value / f;
            app.mradPx.Value = v;
            transmitted_beam_callbacks(app, struct("Source", app.mradPx, "Value", v, "EventName", "ValueChanged"));
        end

        function apply_file_calibration(app)
            % Set the transmitted beam from the imported file's calibration (first alignment).
            %
            % The beam centre is taken as given. With the detector scale (mrad/px) and the
            % convergence semi-angle both known, the disk radius follows (semi-angle / scale);
            % with the scale only, the semi-angle follows from the current (fitted) radius;
            % with the semi-angle only, it is set and the scale follows from the radius.
            %
            % Returns:
            %    None

            cal = file_calibration(app);
            if isempty(cal)
                return
            end
            has_q = cal.q_units == "mrad" && cal.q_pixel_size > 0;
            semi = cal.probe_semiangle_mrad;
            n = app.core.dataset_parameters.n_pixels;
            if ~isempty(cal.beam_xy)
                xy = clip(cal.beam_xy + 1, 1, n);          % 0-based file pixels -> 1-based
                app.TransBeamX.Value = xy(1);
                app.TransBeamY.Value = xy(2);
            end
            radius = app.TransBeamR.Value;
            if has_q && ~isempty(semi)
                radius = semi / cal.q_pixel_size;
                alpha = semi;
            elseif has_q
                alpha = cal.q_pixel_size * radius;
            elseif ~isempty(semi)
                alpha = semi;
            else
                alpha = app.Alpha.Value;
            end
            if ~(has_q && ~isempty(semi)) && ~isempty(cal.probe_radius_px)
                radius = cal.probe_radius_px;              % the measured disk radius (pixels)
                if has_q
                    alpha = cal.q_pixel_size * radius;
                end
            end
            app.Alpha.Value = alpha;
            app.core.annotations.TransBeam.Center = [app.TransBeamX.Value app.TransBeamY.Value];
            app.core.annotations.TransBeam.Radius = max(radius, eps);
            move_transmitted_beam(app, app.core.annotations.TransBeam, struct("Source", app.core.annotations.TransBeam, "EventName", "ROIMoved"));
        end

        function cal = file_calibration(app)
            % The imported file's calibration in pixels of the imported pattern, or []
            cal = [];
            d = app.core.dataset_parameters;
            if isempty(d) || ~isfield(d, "calibration") || isempty(d.calibration)
                return
            end
            cal = quant4d.calibrationForRegion(d.calibration, d.pixels_start - 1, d.pixels_binning);
        end

        function tf = complete_calibration(~, cal)
            tf = ~isempty(cal) && ~isempty(cal.beam_xy) && cal.q_units == "mrad" && ~isempty(cal.probe_semiangle_mrad);
        end

        %% Scale bars
        function [per_pixel, units] = space_scale(app, space)
            % Units per image pixel of "Real" or "Diffraction" images; [] before import
            per_pixel = [];
            units = "px";
            d = app.core.dataset_parameters;
            if isempty(d)
                return
            end
            per_pixel = 1;
            if space == "Real"
                if isfield(d, "scan_units") && d.scan_units ~= "pixels"
                    per_pixel = d.scan_step;
                    units = d.scan_units;
                end
            else
                % transmitted_beam_init is set only after the first import has set the axes limits
                calibrated = (isfield(app.core.common_parameters, "transmitted_beam_init") && app.core.common_parameters.transmitted_beam_init) ...
                    || (isfield(d, "calibration") && ~isempty(d.calibration) && d.calibration.q_units == "mrad");
                if calibrated && app.core.SettingsApp.detector_coordinate_unit() == "mrad" && app.mradPx.Value > 0
                    per_pixel = app.mradPx.Value;
                    units = "mrad";
                end
            end
        end

        function refresh_scale_bars(app, space)
            % Redraw the scale bars of one space ("Diffraction"/"Real") or both
            arguments
                app
                space {mustBeTextScalar} = ""
            end
            if ~isfield(app.core.ui_groups, "image_id")
                return                  % still starting up
            end
            ids = app.core.ui_groups.image_id(ismember(app.core.ui_groups.image_space, ["Diffraction" "Real"]));
            for id = reshape(ids, 1, [])
                if strlength(space) == 0 || app.core.image_axes.(id).UserData.space == space
                    draw_scale_bar(app, id)
                    if isfield(app.core.images, id) && ~isempty(findobj(app.core.figures.(id), "Tag", "LineScanAxes"))
                        update_line_scan(app, id, app.core.images.(id).')
                    end
                    refresh_image_analysis(app, id, true)
                end
            end
        end

        function select_detector_mode(app, mode)
            if ~app.core.enabled
                return
            end
            if mode == "Preview"
                mock_UI_callbacks(app, app.ShowImportWindow)
            elseif ~isempty(app.core.data) && app.Mode.Value ~= mode
                previous = app.Mode.Value;
                try
                    mock_UI_callbacks(app, app.Mode, mode)
                catch problem
                    app.Mode.Value = previous;
                    enable_windows(app,true)
                    rethrow(problem)
                end
            end
        end

        function previous = rejected_entry(app, event, value)
            % A number typed into a table: empty when it is one, else the value to put back, and the
            % status line says why. (A comma is refused: MATLAB reads ",7" as 7 and "1,5" as 15.)
            previous = [];
            typed = "";
            if isprop(event, "EditData") || isfield(event, "EditData")
                typed = strip(string(event.EditData));
            end
            if isfinite(value) && ~any(contains(typed, ","))
                return
            end
            previous = 1;
            if isprop(event, "PreviousData") || isfield(event, "PreviousData")
                previous = double(event.PreviousData);
            end
            if isscalar(typed) && strlength(typed) > 0
                show_status(app, "Not changed: “" + typed + "” is not a number")
            else
                show_status(app, "Not changed: a number is needed here")
            end
        end

        function clear_not_changed(app)
            % An entry was accepted: take back the word that an earlier one was not
            if startsWith(string(app.DatasetStatus.Text), "  Not changed: ")
                refresh_dataset_status(app)
            end
        end

        function show_status(app, text)
            % Say TEXT in the status line for a few seconds, instead of the dataset summary
            % (Python: statusBar.showMessage)
            old = app.DatasetStatus.UserData;
            if isa(old, "timer") && isvalid(old)
                stop(old)                           % its StopFcn deletes it
            end
            app.DatasetStatus.Text = "  " + text;
            t = timer("Name", "Quant4D status", "StartDelay", 8, "ExecutionMode", "singleShot", ...
                "TimerFcn", @(~, ~) quant4d.internal.callIfValid(app, @(a) clear_status(a, text)), ...
                "StopFcn", @(src, ~) delete(src));
            app.DatasetStatus.UserData = t;
            start(t)
        end

        function clear_status(app, text)
            % Back to the dataset summary, unless something else was said since
            if string(app.DatasetStatus.Text) == "  " + text
                refresh_dataset_status(app)
            end
        end

        function refresh_dataset_status(app)
            if ~isempty(app.core.data)
                d = app.core.dataset_parameters;
                device = "CPU";
                if d.gpu > 0
                    device = string(app.core.sys_constants.gpu(d.gpu).name);
                end
                app.DatasetStatus.Text = sprintf("  %s%s: %d × %d scan, %d × %d px, %s", ...
                    d.file_name, d.file_extension, d.n_frames, d.n_pixels, device);
                app.DatasetStatus.Tooltip = d.file_path;
            else
                app.DatasetStatus.Text = "";
                app.DatasetStatus.Tooltip = "";
            end
        end

        function update_parity_menus(app)
            hasData = ~isempty(app.core.data);
            previewing = string(app.Mode.Value) == "Preview";
            if previewing
                % as Python's selector: it names Import Preview, greyed, while previewing; the list
                % itself never offers it (the Import window starts a preview, not this list)
                app.ModeMenuButton.Text = "Import Preview ▾";
            end
            for child = reshape(app.detector_menu.Children, 1, [])
                mode = extractAfter(string(child.Tag), "DetectorMode");
                current = mode == string(app.Mode.Value);
                if current
                    app.ModeMenuButton.Text = string(child.Text) + " ▾";
                end
                child.Enable = app.core.enabled && (hasData || mode == "Preview");
            end
            ready = app.core.enabled;
            app.ModeMenuButton.Visible = hasData;     % nothing to choose until a dataset is loaded
            app.ModeMenuButton.Enable = ready && ~previewing;
            app.CalculationPolicyMenu.Enable = ready;
            % The Dataset Operations menu stays enabled (it opens), its entries need a dataset;
            % Preferences, like the other Settings entries, wait for the first dataset
            set([app.ImportDatasetMenu, app.SaveImagesMenu, app.DatasetOperationsMenu, ...
                 app.debugShowAllVariablesMenu], "Enable", ready)
            set([app.PreferencesMenu, app.DatasetInfoMenu, app.SwapDatasetMenu, app.AutoSaveImagesMenu, ...
                 app.SwapByteOrderMenu, app.SwapDiffractionXYMenu, app.SwapRealspaceXYMenu], ...
                "Enable", ready && hasData)

            ids = mode_image_ids(app);
            for menu = reshape(app.core.ui_groups.image_window_menus, 1, [])
                menu.Enable = ready && ismember(string(menu.Tag), ids);
            end
            app.DiffractionMenu.Enable = ready && ismember("Diffraction", ids);
            app.RealSpaceMenu.Enable = ready && ismember("Real", ids);
            app.CenterofMassMenu.Enable = ready && ismember("CoMPh", ids);
            app.ShowAllImagesMenu.Enable = ready && ~isempty(ids);
            app.HideAllImagesMenu.Enable = app.ShowAllImagesMenu.Enable;
            app.UpdateAllImagesMenu.Enable = ready && ~isempty(ids);
            app.CustomApertureMathsMenu.Enable = ready && hasData && app.Mode.Value == "Custom";

            preview = app.Mode.Value == "Preview";
            roiHeight = (54 + real_roi_flap_height(app)) * ~preview;      % (+ the ROI numbers' flap when open)
            if app.Quant4D_FigGrid.RowHeight{3} ~= roiHeight
                app.Quant4D_FigGrid.RowHeight{3} = roiHeight;
            end
            if app.Mode.Value == "DPC"
                groupName = "DPC";
                modeName = "DPC";
            else
                groupName = "Center of Mass";
                modeName = "CoM";
            end
            if app.CenterofMassMenu.Text ~= groupName
                for menu = reshape(app.CenterofMassMenu.Children, 1, [])
                    menu.Text = regexprep(menu.Text, "CoM|DPC", modeName);
                end
                app.CenterofMassMenu.Text = groupName;
            end
            app.ShowSaveWindow.Enable = ready && hasData;
            app.AutoSaveImage.Enable = ready && hasData;
            app.UpdateImages.Enable = ready && ~isempty(ids);
            app.BrightnessButton.Enable = ready && ~isempty(ids);
            empty = preview && ~isfile(app.core.ImportApp.ImportFilePath.Value);
            app.EmptyDatasetGrid.Visible = empty;
            app.ModePanel.Visible = ~empty;
            app.EmptyDatasetImport.Enable = ready;
            refresh_dataset_status(app)
        end

        function ids = mode_image_ids(app)
            mode = app.Mode.Value;
            if mode == "Preview"
                ids = strings(0,1);
                if app.core.ImportApp.PreviewRequested && ...
                        isfield(app.core.images, "Preview") && ~isempty(app.core.images.Preview)
                    ids = "Preview";
                end
                return
            end
            groups = app.core.ui_groups;
            show = ismember(groups.image_type, ["Primary", "Mask"]);
            if ismember(mode, ["CoM", "DPC"])
                show = show | groups.image_type == "CoM";
            end
            ids = groups.image_id(show);
        end

        function apply_main_theme(app, mode)
            for fig = reshape(app.core.ui_groups.all_figures, 1, [])
                theme(fig, mode)
            end
            for button = reshape(findall(app.core.ui_groups.all_figures, "Type", "uistatebutton"), 1, [])
                change_icon_background(app, button)          % the highlight follows the theme
            end
            update_import_prompt(app, false)
            app.core.ImportApp.update_import_buttons()
            menus = [app.MatchSystemMenu, app.LightMenu, app.DarkMenu];
            for menu = menus
                menu.Checked = strcmp(menu.Tag, mode);
            end
        end

        function open_settings_info(app)
            if isempty(app.core.data) || ~app.core.enabled
                return
            end
            settings = app.core.SettingsApp;
            quant4d.setTabEnabled(settings.InfoTab, true)
            open_settings_tab(app, settings.InfoTab)
        end

        function open_settings_tab(app, tab)
            settings = app.core.SettingsApp;
            settings.SettingsTabGroup.SelectedTab = tab;
            settings.Settings_Fig.Visible = "on";
            figure(settings.Settings_Fig)
        end

        function open_swap_import(app)
            if isempty(app.core.data) || ~app.core.enabled
                return
            end
            app.core.ImportApp.openImport(true)
        end

        function open_image_analysis(app, id, mode)
            image = analysis_image(app, id);
            if ~app.core.enabled || isempty(image)
                return
            end
            kind = matlab.lang.makeValidName(mode);
            if ~isfield(app.core.analysis, id)
                app.core.analysis.(id) = struct;
            end
            tools = app.core.analysis.(id);
            if isfield(tools, kind) && isvalid(tools.(kind))
                tools.(kind).refresh(image, true)
                figure(tools.(kind).Figure)
                return
            end
            ax = app.core.image_axes.(id);
            tools.(kind) = quant4d.ImageAnalysis(ax, mode, image, ...
                @() space_scale(app, ax.UserData.space), @() analysis_provenance(app, id), ...
                @() quant4d.internal.getfieldOr(app.core.dataset_parameters, "kV", []), ...
                ReadFFTScale=@() fft_scale(app, ax.UserData.space), ...
                OpenCalibration=@() open_calibration(app, ax.UserData.space));
            tool = tools.(kind);
            tool.Figure.WindowKeyPressFcn = @(fig, event) tool_key(app, tool, fig, event);
            app.core.analysis.(id) = tools;
        end

        function tool_key(app, tool, fig, event)
            % A key in an analysis window: the app's shortcuts, then the window's Delete and Home
            if ~shortcut_key(app, fig, event)
                tool.windowKey(event);
            end
        end

        function update_image_menu(app, id, menu)
            available = app.core.enabled && ~isempty(analysis_image(app, id));
            set(findobj(menu, "Tag", "LineProfile"), "Enable", available)
            set(findobj(menu, "Tag", "RegionFFT"), "Enable", available)
            set(findobj(menu, "Tag", "Measure"), "Enable", available)
            set(findobj(menu, "Tag", "RegionStats"), "Enable", available)
            set(findobj(menu, "Tag", "ResetImageView"), "Enable", ~isempty(app.core.data))
        end

        function reset_image_view(app, id)
            ax = app.core.image_axes.(id);
            field = lower(ax.UserData.space) + "_axes_limit";
            if isfield(app.core.common_parameters, field)
                axis(ax, app.core.common_parameters.(field))
            end
        end

        function refresh_image_analysis(app, id, force)
            if isfield(app.core.analysis, id) && app.core.figures.(id).Visible
                children = struct2cell(app.core.analysis.(id));
                image = analysis_image(app, id);
                for k = 1:numel(children)
                    if isvalid(children{k})
                        children{k}.refresh(image, force)
                    end
                end
            end
        end

        function metadata = analysis_provenance(app, id)
            metadata = struct("source_image", id, "dataset_revision", double(app.core.dataRevision));
            d = app.core.dataset_parameters;
            if isfield(d, "file_path")
                metadata.source_file = string(d.file_path);
            end
        end

        function image = analysis_image(app, id)
            image = [];
            if ~isfield(app.core.images, id) || isempty(app.core.images.(id))
                return
            end
            raw = app.core.images.(id);
            if ~ismatrix(raw) || ~isreal(raw) || (nnz(size(raw) == 1) == 1 && numel(raw) > 1)
                return
            end
            image = quant4d.internal.gather(raw).';
        end

        function update_line_scan(app, id, values)
            source = app.core.image_axes.(id);
            if source.UserData.space ~= "Real" || source.UserData.type == "Mask"
                return
            end
            fig = app.core.figures.(id);
            ax = findobj(fig, "Tag", "LineScanAxes");
            active = ismatrix(values) && isvector(values) && numel(values) > 1;
            if ~active
                if ~isempty(ax)
                    ax.Visible = "off";
                    set(ax.Children, "Visible", "off")
                    uistack(source, "top")
                end
                return
            end
            n = numel(values);
            alongX = size(values, 1) == 1;
            if isempty(ax)
                ax = axes(fig, Units="normalized", Position=[0.13 0.15 0.81 0.77], ...
                    Tag="LineScanAxes", NextPlot="add", Box="on", ...
                    Color="k", XColor=[0.75 0.75 0.75], YColor=[0.75 0.75 0.75], ...
                    ButtonDownFcn=@selectPosition);
                line(ax, NaN, NaN, Color=[0.31 0.76 0.97], LineWidth=1.2, ...
                    Tag="LineScanSignal", ButtonDownFcn=@selectPosition);
                xline(ax, 0, Color=[1 0.7 0], HitTest="off", Tag="LineScanCursor");
            end
            [scale, units] = space_scale(app, "Real");
            if isempty(scale), scale = 1; end
            ax.UserData = struct("AlongX", alongX, "Count", n, "Scale", scale, "Units", units);
            ax.Visible = "on";
            set(ax.Children, "Visible", "on")
            set(findobj(ax, "Tag", "LineScanSignal"), XData=(0:n-1)*scale, YData=double(values(:)).')
            ax.XLim = [-0.5 n-0.5]*scale;
            finite = values(isfinite(values));
            limits = [0 1];
            if ~isempty(finite)
                [limits(1), limits(2)] = bounds(double(finite));
            end
            pad = 0.05*diff(limits);
            if pad == 0
                pad = 0.05*max(abs(limits(1)), 1);
            end
            ax.YLim = limits + [-pad pad];
            label = "Position (y)";
            if alongX
                label = "Frame";
            end
            if units ~= "px"
                label = "Position (" + units + ")";
            end
            xlabel(ax, label)
            ylabel(ax, fig.Name)
            uistack(ax, "top")
            update_line_cursors(app)

            function selectPosition(~, ~)
                position = min(max(quant4d.internal.roundEven(ax.CurrentPoint(1,1)/ax.UserData.Scale), 0), ax.UserData.Count-1) + 1;
                if app.RealROIShape.Value ~= "point"
                    mock_UI_callbacks(app, app.RealROIShape, "point")
                end
                control = app.RealROIFrameY;
                if ax.UserData.AlongX
                    control = app.RealROIFrameX;
                end
                control.Value = position;
                move_real_ROI(app, control, struct("Source", control, "EventName", "ValueChanged", ...
                    "Value", position))
            end
        end

        function update_line_cursors(app)
            for id = reshape(app.core.ui_groups.image_id(app.core.ui_groups.image_space == "Real"), 1, [])
                fig = app.core.figures.(id);
                ax = findobj(fig, "Tag", "LineScanAxes", "Visible", "on");
                if isempty(ax)
                    continue
                end
                frame = app.RealROIFrameY.Value;
                if ax.UserData.AlongX
                    frame = app.RealROIFrameX.Value;
                end
                position = min(max(frame-1,0),ax.UserData.Count-1);
                set(findobj(ax, "Tag", "LineScanCursor"), Value=position*ax.UserData.Scale, ...
                    Label=string(frame))
            end
        end

        function draw_scale_bar(app, id)
            % Scale bar in the bottom-right corner of image window `id`, about a fifth of its
            % width, rounded to 1, 2 or 5 x 10^n (see quant4d.niceLength and quant4d.scaleBarGeometry)
            ax = app.core.image_axes.(id);
            space = ax.UserData.space;
            if ~ismember(space, ["Diffraction" "Real"])
                return
            end
            bar = findobj(ax, "Tag", "ScaleBar");
            label = findobj(ax, "Tag", "ScaleBarText");
            show = app.core.component(space+"ScaleBar").Value && isfield(app.core.images, id) && ~isempty(app.core.images.(id));
            [per_pixel, units] = space_scale(app, space);
            if ~show || isempty(per_pixel)
                set([bar; label], "Visible", "off")
                return
            end
            px = getpixelposition(ax);
            g = quant4d.scaleBarGeometry(ax.XLim, ax.YLim, ax.XDir, ax.YDir, ax.View(1), px(3:4), per_pixel, units);
            if isempty(g)
                set([bar; label], "Visible", "off")
                return
            end
            if isempty(bar)
                bar = rectangle(ax, "FaceColor", "w", "EdgeColor", "k", "LineWidth", 0.8, ...
                                "PickableParts", "none", "HitTest", "off", "Tag", "ScaleBar");
                label = text(ax, 0, 0, "", "Color", "w", "FontWeight", "bold", "FontSize", 9, ...
                             "HorizontalAlignment", "center", "VerticalAlignment", "bottom", ...
                             "BackgroundColor", "k", "Margin", 1, ...
                             "PickableParts", "none", "HitTest", "off", "Tag", "ScaleBarText");
                label.BackgroundColor(4) = 0.5;
                try set([bar; label], "XLimInclude", "off", "YLimInclude", "off"); catch; end
                % Zoom and pan. The listener lives in the bar's UserData, so it goes when a new
                % import clears the axes instead of piling up one more per import.
                bar.UserData = listener(ax, {'XLim', 'YLim'}, 'PostSet', @(~,~) draw_scale_bar(app, id));
            end
            set(bar, "Position", g.rect, "Visible", "on")
            set(label, "Position", [g.text 0], "String", g.label, "Visible", "on")
            uistack([label; bar], "top")
        end

        function notes = get_import_info(app)
            % Function to update current dataset import parameters
            %
            % Parameters:
            %   app (Quant4D)
            %
            % Returns:
            %    notes (str) : collection of import parameters for display to the user

            params = app.core.dataset_parameters;
            previous_params = app.core.tmp_variables.prev_D;

            swapped = "";
            if quant4d.internal.getfieldOr(params, "transposed", false)
                swapped = ", X and Y swapped";
            end

            % create a notes string with important info
            notes = "File: " + replace(params.file_path, "\", "\\");

            % include sub-image if applicable
            if ~isempty(params.subimage)
                notes = notes + "\nSub-dataset: " + params.subimage;
            end

            notes = notes ...
                    + "\n\n" ...
                    + "# Current Data Info #\n" ...
                    + "Byte Order: " + app.core.sys_constants.endian_text.(params.byte_orer) + "\n"...
                    + "Data Type: " + params.data_type + "\n"...
                    + "Byte Size: " + app.core.byte_size.(params.data_type) + " bytes\n" ...
                    + sprintf("Diffraction size (X×Y): %d×%d",params.n_pixels) + swapped + "\n" ...
                    + sprintf("Real-spaces size (X×Y): %d×%d\n",params.n_frames) ...
                    + "Scan step: " + describe_scan_step(app) + "\n" ...
                    + "Accelerating voltage: " + params.kV + " kV\n\n" ...
                    + "# Data Structure in File #\n" ...
                    + "Data Offset: " + previous_params.offset + " bytes\n" ...
                    + "Data Header: " + previous_params.header + "bytes\n" ...
                    + "Data Footer: " + previous_params.footer + " bytes\n" ...
                    + "Byte Order: " + app.core.sys_constants.endian_text.(previous_params.byte_orer) + "\n"...
                    + "Data Type: "+ previous_params.data_type + "\n"...
                    + "Byte Size: " + app.core.byte_size.(previous_params.data_type) + " bytes" ...
                    + "\n\n" ...
                    + "# File Meta Info Notes #\n" ...
                    + strjoin(previous_params.file_metadata,'\n') ...
                    + "\n\n" ...
                    + "# Import Option Notes #\n" ...
                    + strjoin(previous_params.import_options,'\n');

            backend = "CPU";
            if isa(app.core.data, "gpuArray")
                backend = "GPU";
            end
            if isfield(app.core.tmp_variables, "ring_cpu_fallback") && app.core.tmp_variables.ring_cpu_fallback
                backend = backend + " (annular calculation used CPU fallback)";
            end
            notes = sprintf(notes) + newline + "Dataset backend: " + backend;
        end

        function move_export_annotation(app, ~, event)
            % Update Export Data boundaries as user change the Export Data Annotations
            %
            % Parameters:
            %    app (Quant4D)
            %    source (images.roi.Rectangle) : real-space export annotations, ignored
            %    event (event.EventData)
            %
            % Returns:
            %    None
            
            debug_time = tic;
            app.core.ExportApp.export_callbacks(event)
            debug_toc(app, event, "", debug_time)
        end

        function guess_frames_from_dim3(app, dim3)
            % Guess number of real space frames in X and Y when a dataset is read
            % in as 3D, rather than 4D. 
            %
            % Parameters:
            %    app (Quant4D)
            %    dim3 (int): Total number of real-space frames in a 4D dataset that has been read in as 3D.
            %
            % Returns:
            %    None
        
            scan = quant4d.guessScanShape(dim3);   % rx*ry == dim3, as square as possible
            app.core.ImportApp.ImportFramesX.Value = scan(1);
            app.core.ImportApp.ImportFramesY.Value = scan(2);
        end

        function import_data(app, event)
            % Function to prepare for dataset import, read the file, and
            % switch the UI to `Alignment` mode
            %
            % Parameters:
            %    app (Quant4D)
            %    event (event.EventData)
            %
            % Returns:
            %    None


            debug_time = tic;

            if ~isfile(app.core.dataset_parameters.file_path)
                notification_dialog(app, "warn", "File: '"+app.core.dataset_parameters.file_path+"' is not found!",'File Unfound!');
                return
            end

            % Set save/export filenames etc.
            app.core.ExportApp.SaveDirectoryPath.Value = quant4d.internal.cleanPath(app.core.dataset_parameters.file_directory);
            app.core.ExportApp.SaveImagePrefix.Value = app.core.dataset_parameters.file_name + "_";
            app.core.ExportApp.ExportFilename.Value = app.core.dataset_parameters.file_name + "_export";

            % Start file reading here
            quant4d.internal.trace("import: read the file")
            try
                err = read_file(app, event);
            catch ME
                % Kill the reading progress update timer
                try stop(app.core.tmp_variables.tmr), delete(app.core.tmp_variables.tmr); catch; end
                try delete(app.core.tmp_variables.progress_dialog); catch; end
                try unload_data(app); catch; end
                stk = "";
                for i = 1:numel(ME.stack)
                    stk = sprintf("%s\n%s, Line: %d", stk, ME.stack(i).name, ME.stack(i).line);
                end
                notification_dialog(app, ...
                    "error", ...
                    sprintf('%s\n%s\n%s%s', ME.identifier, ME.message, ME.Correction, stk), ...
                    "Error during Import!");
                enable_windows(app,true)
                rethrow(ME)
            end
            % If aborted or errors occurred during file reading, reset app like just opened without import
            if err == -1
                reset_Quant4D(app, event);
                return;
            end

            debug_toc(app, event, "", debug_time)

            % Swap Dataset: the detectors kept are for swapped diffraction axes
            if quant4d.internal.getfieldOr(app.core.dataset_parameters, "transpose_import", false)
                app.core.dataset_parameters = rmfield(app.core.dataset_parameters, "transpose_import");
                if diff(app.core.dataset_parameters.n_pixels) == 0
                    app.core.SettingsApp.swap_diffraction_data()
                end
            end

            % Prepare imported data
            quant4d.internal.trace("import: prepare the data")
            if app.core.dataset_parameters.keep_parameters
                % Enter alignment mode
                app.Mode.Value = "Alignment";

                % Not re-initializing and just to update all images if "swap data"
                mock_UI_callbacks(app, app.UpdateImages)
                mock_UI_callbacks(app, app.Mode)

                % Swap byte check
                app.core.SettingsApp.dataset_options_callbacks(event)

            else
                prepare_data(app, event)

            end

            quant4d.internal.trace("import: update the windows")
            update_import_prompt(app, true)

            % Calibration of the loaded data in Settings > Windows
            show_scan_step(app)
            app.core.SettingsApp.show_diffraction_scale()
            refresh_scale_bars(app)

            import_finished(app)
            quant4d.internal.trace("import: finished")
        end

        function err = read_file(app, event)
            % Function to read the dataset from file
            %
            % Parameters:
            %    app (Quant4D)
            %    event (event.EventData)
            %
            % Returns:
            %    err (int | bool) : error code, default: false, -1 if an error has occurred

            debug_time = tic;
            err = false;

            % Use local variables
            ordering = app.core.ImportApp.ImportAxisOrder.Value;
            offset = app.core.dataset_parameters.offset;
            header = app.core.dataset_parameters.header;
            footer = app.core.dataset_parameters.footer;
            byte_order = app.core.dataset_parameters.byte_orer;
            dtype = app.core.dataset_parameters.data_type;
            b_size = app.core.dataset_parameters.byte_size;
            n_pixels_total = app.core.dataset_parameters.n_pixels_total;
            pixels_binning = app.core.dataset_parameters.pixels_binning;
            n_frames_total = app.core.dataset_parameters.n_frames_total;
            frames_sampling = app.core.dataset_parameters.frames_sampling;
            pixels_start = app.core.dataset_parameters.pixels_start;
            n_pixels = app.core.dataset_parameters.n_pixels;
            frames_start = app.core.dataset_parameters.frames_start;
            n_frames = app.core.dataset_parameters.n_frames;

            % the type in the file; data_type and byte_size follow the data in memory
            app.core.dataset_parameters.file_data_type = dtype;

            % convert to single/double if int/uint
            dtype1 = dtype;
            if contains(dtype,'int')
                if b_size > 4
                    dtype1 = "double";
                    b_size1 = 8;
                else
                    dtype1 = "single";
                    b_size1 = 4;
                end
                app.core.dataset_parameters.data_type = dtype1;
                app.core.dataset_parameters.byte_size = b_size1;
            end
                
            % Progress window: readHDF5 reports per scan row, readRaw per probe position
            % ("kr" files) or per detector pixel read ("rk" files)
            if ~isempty(app.core.dataset_parameters.h5ds)
                frame_size = prod(n_pixels)*pixels_binning^2*n_frames(1)*b_size;
                [app.core.tmp_variables.progress_dialog, app.core.tmp_variables.tmr] = import_export_progress(app, "Import", n_frames(2), frame_size);
            elseif startsWith(ordering, "kr")
                frame_size = prod(n_pixels)*pixels_binning^2*b_size;
                [app.core.tmp_variables.progress_dialog, app.core.tmp_variables.tmr] = import_export_progress(app, "Import", prod(n_frames), frame_size);
            else
                frame_size = prod(n_frames_total)*b_size;
                [app.core.tmp_variables.progress_dialog, app.core.tmp_variables.tmr] = import_export_progress(app, "Import", prod(n_pixels*pixels_binning), frame_size);
            end

            if ~isempty(app.core.dataset_parameters.h5ds) % HDF5 import
                % 4-D (ry, rx, ky, kx) or 3-D (N, ky, kx) datasets; see quant4d.readHDF5
                [data_tmp, cancelled] = quant4d.readHDF5(app.core.dataset_parameters.file_path, ...
                    app.core.dataset_parameters.h5ds, ...
                    ScanSize = n_frames_total, ...
                    PixelStart = pixels_start, NumPixels = n_pixels, Binning = pixels_binning, ...
                    FrameStart = frames_start, NumFrames = n_frames, Sampling = frames_sampling, ...
                    Progress = @(done, ~) import_progress(app, done));
                if cancelled
                    err = -1;
                else
                    app.core.data = reshape(data_tmp, prod(n_pixels), prod(n_frames));
                end

            elseif app.core.dataset_parameters.memory_type == "Physical Memory"
                % Raw binary in any axis order; sizes and ranges are detector [kx ky] and
                % scan [rx ry] whatever the file order (decision D1). `dtype` is the class
                % stored in the file; readRaw returns single/double. See quant4d.readRaw
                [data_tmp, cancelled] = quant4d.readRaw(app.core.dataset_parameters.file_path, ...
                    [n_pixels_total n_frames_total], ...
                    Order = ordering, DataType = dtype, ByteOrder = byte_order, ...
                    Offset = offset, Header = header, Footer = footer, ...
                    PixelStart = pixels_start, NumPixels = n_pixels, Binning = pixels_binning, ...
                    FrameStart = frames_start, NumFrames = n_frames, Sampling = frames_sampling, ...
                    Progress = @(done, ~) import_progress(app, done));
                if cancelled
                    err = -1;
                else
                    app.core.data = reshape(data_tmp, prod(n_pixels), prod(n_frames));
                end

            elseif app.core.dataset_parameters.memory_type== "Virtual Mapping"
                % Virtual memory mapping

                % Create a memory mapped file, rather than reading the file directly into memory
                if ~strcmp(app.core.sys_constants.system_endianness, byte_order)
                    error("Dataset's endianness is different to that of the system!")
                end

                if header == 0 && footer == 0
                    app.core.memfile = memmapfile(app.core.dataset_parameters.file_path, ...
                        'Offset', offset, ...
                        'Format', {dtype1,[prod(n_pixels), prod(n_frames)],'data'}, ...
                        'Repeat', 1);
                    app.core.data = app.core.memfile.Data.data;
                else
                    error("Virtual memory with header/footer > 0 not supported yet.")
                end
            end

            % remove temporary data reference
            clear data_tmp

            % Delete the interruptible progress window
            delete(app.core.tmp_variables.progress_dialog)

            % Move to GPU if enabled
            if app.core.dataset_parameters.gpu > 0 && err == 0
                app.core.tmp_variables.progress_dialog = progress_dialog(app, "Moving dataset to GPU memory ...", "GPU Transfer");
                app.core.data = gpuArray(app.core.data);
                delete(app.core.tmp_variables.progress_dialog)
            end

            % Check data NaN/Inf, without asking to sway byte-order
            selection = check_NaN(app, app.core.data(:), true);
            if strcmp(selection,'Set NaNs to 0')
                clean_dataset_nonfinite(app)
            end

            debug_toc(app, event, "", debug_time)

        end

        function keep_going = import_progress(app, done)
            % Progress callback for quant4d.readRaw / quant4d.readHDF5: updates the
            % import progress bar and cancels the import when Cancel is pressed
            %
            % Parameters:
            %    app (Quant4D)
            %    done (int) : blocks read so far
            %
            % Returns:
            %    keep_going (bool) : false once Cancel has been pressed

            app.core.tmp_variables.frame_number(1) = done;
            keep_going = isvalid(app.core.tmp_variables.progress_dialog) && ~app.core.tmp_variables.progress_dialog.Cancelled;
        end

        function prepare_data(app, event)
            % Initialize GUI/Image/app.common_parameters defaults based
            % on the specifics of the imported dataset.
            %
            % Parameters:
            %    app (Quant4D)
            %    event (event.EventData)
            %
            % Returns:
            %    None

            app.core.tmp_variables.progress_dialog = progress_dialog(app, 'Preparing data ...', "Data Preparation", false, app.core.figures.Preview);

            % Detector controls

            % Reset alignments
            app.core.common_parameters.scan_direction_initialized = false;
            app.core.common_parameters.com_radius_init = false;
            app.scan_sign_label.Text = "";

            % Prepare to enter alignment mode
            app.Mode.Value = "Alignment";
            app.AnnularRadiusLink.Value = false;

            set([app.NSeg, ...
                app.NRung, ...
                app.DetectorRotationSlider, ...
                app.DetectorRotationSpinner, ...
                app.ScanDirectionSlider, ...
                app.ScanDirectionSpinner], ...
                {"Value"}, ...
                {4; ...
                1; ...
                0; ...
                0; ...
                0; ...
                0})

            set([app.VirtualApertureSymmetry, ...
                app.VirtualApertureInvert, ...
                app.VirtualApertureMirror, ...
                app.VirtualApertureMirrorRotation], ...
                {"Value"}, ...
                {1; ...
                0; ...
                0; ...
                0})

            % Alignments

            % Exact center of the Diffraction image
            app.core.common_parameters.diffraction_center = app.core.dataset_parameters.n_pixels/2 + 0.5;

            % Exact center of the Real-space image
            app.core.common_parameters.real_space_center = app.core.dataset_parameters.n_frames/2 + 0.5;

            % Convergence angle default = 1
            app.Alpha.Value = 1;

            % Set virtual aperture (x,y) default location to diffraction center
            app.core.common_parameters.virtual_aperture_center = app.core.common_parameters.diffraction_center;

            % Axes limits, restrict to avoid rounding to pixels outside the image
            app.core.common_parameters.diffraction_axes_limit = [0.51, app.core.dataset_parameters.n_pixels(1) + .49, 0.51, app.core.dataset_parameters.n_pixels(2) + .49];
            app.core.common_parameters.real_axes_limit = [0.51, app.core.dataset_parameters.n_frames(1) + .49, 0.51, app.core.dataset_parameters.n_frames(2) + .49];
            set(app.core.ui_groups.diffraction_axes, ...
                "XLim" , app.core.common_parameters.diffraction_axes_limit(1:2), ...
                "YLim",app.core.common_parameters.diffraction_axes_limit(3:4));
            set(app.core.ui_groups.real_axes, ...
                "XLim", app.core.common_parameters.real_axes_limit(1:2), ...
                "YLim",app.core.common_parameters.real_axes_limit(3:4));

            % iCoM/dCoM bandpass, as the Python version: spatial frequencies kept, in pixels
            % of the scan's Fourier transform (one cycle per scan width); [0, corner of the
            % transform] = no filter. See show_bandpass
            set(app.core.SettingsApp.BandpassFilterPanel, "Tooltip", "Bandpass, lowpass or highpass filter for " + ...
                "iCoM/dCoM (iDPC/dDPC): spatial frequencies kept, in pixels of the scan's Fourier " + ...
                "transform, 1/Å or mrad.")
            set([app.core.SettingsApp.BandpassFilterLow; app.core.SettingsApp.BandpassFilterHigh], "RoundFractionalValues", "off")
            app.core.SettingsApp.BandpassFilter.MinorTicks = [];
            app.core.common_parameters.bandpass = [0 bandpass_max(app)];
            app.core.SettingsApp.show_bandpass()

            % Transmitted Beam controls
            if event.Source ~= app.SwapRealspaceXYMenu
                % Keep transmitted beam alignment if swapping Real-space X/Y
                app.core.common_parameters.transmitted_beam_init = false;

                % set transmitted beam radius, x, y limits and values
                set([app.TransBeamR; ...
                    app.TransBeamX; ...
                    app.TransBeamXSpinner; ...
                    app.TransBeamY; ...
                    app.TransBeamYSpinner], ...
                    {"Limits"}, ...
                    {[eps(), max(app.core.dataset_parameters.n_pixels)]; ...
                    [0, app.core.dataset_parameters.n_pixels(1)]; ...
                    [0, app.core.dataset_parameters.n_pixels(1)]; ...
                    [0, app.core.dataset_parameters.n_pixels(2)]; ...
                    [0, app.core.dataset_parameters.n_pixels(2)]}, ...
                    {"Value"}, ...
                    {min(app.core.dataset_parameters.n_pixels)/10; ...
                    app.core.common_parameters.diffraction_center(1); ...
                    app.core.common_parameters.diffraction_center(1); ...
                    app.core.common_parameters.diffraction_center(2); ...
                    app.core.common_parameters.diffraction_center(2)});

                % Update Transmitted Beam dependent variables
                transmitted_beam_callbacks(app, event)
            end

            % Real-space ROI controls
            set([app.RealROIFrameX; ...
                app.RealROIFrameY], ...
                {"Limits"}, ...
                {[1 app.core.dataset_parameters.n_frames(1)]; ...
                [1 app.core.dataset_parameters.n_frames(2)]}, ...
                {"Value"}, ...
                {app.core.common_parameters.real_space_center(1); ...
                app.core.common_parameters.real_space_center(2)})
            app.RealROIInvert.Value = false;
            app.RealROIShape.Value = "full";
            % a new dataset starts with the mean pattern of the whole scan (the preview may have
            % left the point-ROI list, where only sum applies)
            if isfield(app.core.tmp_variables, "pattern_before_point")
                app.core.tmp_variables = rmfield(app.core.tmp_variables, "pattern_before_point");
            end
            configure_pattern_modes(app, false)
            app.diffraction_dropdown.Value = 'mean';

            % Export controls
            app.core.ExportApp.export_callbacks(struct("Source", app.core.ExportApp.ExportPartialPixels, "EventName", [], "Value", 0))
            app.core.ExportApp.export_callbacks(struct("Source", app.core.ExportApp.ExportPartialFrames, "EventName", [], "Value", 0))

            % Image display contrasts and vector field
            for ax = app.core.ui_groups.image_axes'
                ax.UserData.brightness = 50;
                ax.UserData.contrast = 50;
                ax.UserData.gamma = 1;
                ax.UserData.mask_opacity = 0;
                ax.UserData.vector_field = false;
            end

            % Update all images
            mock_UI_callbacks(app, app.UpdateImages)

            % Close progress bar and Enable panel objects
            delete(app.core.tmp_variables.progress_dialog);

            % Enter initializing alignment
            mock_UI_callbacks(app, app.Mode)
            % Show the brightness/contrast/gamma controls.
            figure(app.Quant4D_Fig)
            open_settings_tab(app, app.core.SettingsApp.DisplayTab)
        end

        function output = switch_on_off(~, status)
        % Wrapper function for MATLAB's `OnOffSwitchState()`
        %
        % Parameters:
        %    app (Quant4D) : ignored
        %    status (int | bool) : 0 or false = off; 1 or true = on
        %
        % Returns:
        %    output (str) : "on", "off"

            output = string(matlab.lang.OnOffSwitchState(status));
        end

        function set_external_source(app, event, object, varargin)
            % Set properties of objects that are not `source` if it is a changing event
            %
            % Parameters:
            %    app (Quant4D)
            %    event (event.EventData)
            %    object: UI component, annotation, list of objects with a common property
            %    varargin : property/value pair(s) (i.e. "Value", 1)
            %
            % Returns:
            %    None

            % Get source
            source = event.Source;

            % If not a changing event, set source as well
            if is_static_event(app, event) || isempty(source)
                source = {[]};
            end

            % Convert source to string if it is a character string
            if ischar(source)
                source = string(source);
            end

            % get index of objects that are NOT source
            object = object(:);
            source_index = object ~= source;

            % set properties and values for each object
            for i = 1:numel(varargin)/2
                prop = varargin{2*i-1};
                val = varargin{2*i};
                
                if iscell(prop) && all(numel(object) == numel(prop))
                    prop = prop(source_index);
                end
                
                if iscell(val) && all(numel(object) == numel(val))
                    val = val(source_index);
                end

                set(object(source_index),prop,val);
            end
        end

        function R = rotation_matrix(~, degrees)
            % Rotation matrix, for degree input
            %
            % Parameters:
            %    app (Quant4D) : ignored
            %    degrees (double) : angle in degrees
            %
            % Returns:
            %    R (array) : 2D rotation matrix

            R = [cosd(degrees), sind(degrees);
                -sind(degrees), cosd(degrees)];
        end

        function status = is_static_event(~, event)
            % Function to test whether an event is NOT "MovingROI" or
            % "ValueChanging"; return `true` for `[]` etc. This helps
            % to reduce computational load, especially on image refresh.
            %
            % Parameters:
            %    app (Quant4D) : ignored
            %    event (event.EventData)
            %
            % Returns:
            %    status (bool) : true if `event` is static; else false

            status = isempty(event) || ...
                     ~(isfield(event,"EventName") || ...
                     isprop(event,"EventName")) || ...
                     isempty(event.EventName) || ...
                     ~ismember(event.EventName, ["MovingROI" "ValueChanging"]);
        end

        function h = h5_datasets(~,file)
            % Return all h5 Datasets with some key info
            %
            % Parameters:
            %    app (Quant4D) : ignored
            %    file (str) : file path from app.ImportFilePath.Value
            %
            % Returns:
            %    h (struct) : h5 Dataset information, including Name, Dataspace, Datatype, offset, size, byte_ordering, and type.

            h5_info = h5info(file);
            h = struct("Name", {}, ...
                       "Dataspace", {}, ...
                       "Datatype", {}, ...
                       "offset", {}, ...
                       "size", {}, ...
                       "byte_order", {}, ...
                       "type", {});

            get_groups(h5_info);
            type_details();

            % End of main function
            function get_groups(g)
                for i = 1:length(g)
                    datasets(g(i).Name, g(i).Datasets);
                    get_groups(g(i).Groups);
                end
            end

            function datasets(p, d)
                if p(end) ~= '/'
                    p(end + 1) = '/';
                end

                for i = 1:length(d)
                    h(end + 1).Name = strcat(p, d(i).Name); %#ok<*AGROW>
                    h(end).Dataspace = d(i).Dataspace;
                    h(end).Datatype = d(i).Datatype;
                end
            end

            function type_details()
                fid = H5F.open(file);
                for j = 1:length(h)
                    dset_id = H5D.open(fid, h(j).Name);
                    h(j).size = H5D.get_storage_size(dset_id);
                    try
                        h(j).offset = H5D.get_offset(dset_id);
                    catch
                        h(j).offset = -1;
                    end

                    type_id = H5D.get_type(dset_id);

                    byte_order = H5T.get_order(type_id);
                    % Byte order
                    switch byte_order
                        case 0
                            h(j).byte_order = 'H5T_ORDER_LE';
                        case 1
                            h(j).byte_order = 'H5T_ORDER_BE';
                        case 2
                            h(j).byte_order = 'H5T_ORDER_VAX';
                        case 3
                            % Not yet exists in MatLab
                            h(j).byte_order = 'H5T_ORDER_MIXED';
                        case 4
                            h(j).byte_order = 'H5T_ORDER_NONE';
                        case (-1)
                            h(j).byte_order = 'H5T_ORDER_ERROR';
                    end

                    data_type = h(j).Datatype;
                    switch data_type.Class
                        case 'H5T_FLOAT'
                            if data_type.Size == 4
                                h(j).type = "single";
                            elseif data_type.Size == 8
                                h(j).type = "double";
                            end

                        case 'H5T_INTEGER'
                            h(j).type = sprintf('int%d', data_type.Size * 8);
                            if ~H5T.get_sign(type_id)
                                h(j).type = strcat('u', h(j).type);
                            end
                    end
                    H5T.close(type_id);
                    H5D.close(dset_id);
                end
                h(end + 1).Name = '/';
                h(end).offset = 0;
                h(end).size = H5F.get_filesize(fid);
                H5F.close(fid);
            end
        end

        function debug_toc(app, event, notes, tic_start)
            % Function to debug and time functions
            %
            % Parameters:
            %    app (Quant4D)
            %    event (event.EventData)
            %    notes (str) : debugging information
            %    tic_start (uint64) : stopwatch timer start
            %
            % Returns:
            %    None

            if app.core.debug
                source_name = "";
                event_name = "";

                if ~isempty(event)
                    % Find name of the source field_name` by comparing the source with fieldnames of `app`
                    if (isfield(event, "Source") || isprop(event, "Source")) && ~isempty(event.Source)
                        field_name = fieldnames(app);
                        for i = 1:length(field_name)
                            if ~isa(app.(field_name{i}), 'gpuArray') && isequal(app.(field_name{i}), event.Source)
                                source_name = field_name{i};
                                break;
                            end
                        end
                    end

                    % Get EventName
                    if (isfield(event, "EventName") || ...
                        isprop(event, "EventName")) && ...
                        ~isempty(event.EventName)
                        event_name = event.EventName;
                    end
                end

                % caller(2).name`: caller of the function on dbstack
                caller = dbstack;

                % print debug notes to Command Window
                fprintf('%s, %s, %s, %s: %.3f s\n', caller(2).name, source_name, event_name, notes, toc(tic_start));
            end
        end

        function change_icon_background(app, source)
            % state button background color change to highlight when it
            % is/isn't enabled
            %
            % Parameters:
            %    app (Quant4D)
            %    source (matlab.ui.control.Button) : UI State Button
            %
            % Returns:
            %    None

            if source.Value
                % the Python version's "on" accent (phosphor_soft), dark or light with the window's theme
                fig = ancestor(source, "figure");
                dark = ~isempty(fig) && isprop(fig, "Theme") && ~isempty(fig.Theme) && ...
                       fig.Theme.BaseColorStyle == "dark";
                source.BackgroundColor = app.core.sys_constants.state_on_color(1 + dark, :);
            else
                source.BackgroundColor = min(1, app.core.sys_constants.background_color + 0.02);
            end
        end

        function get_memory(app)
            % Function to Check usable system memory and make sure the
            % file will fit
            %
            % Parameters:
            %    app (Quant4D)
            %
            % Returns:
            %    None

            if ispc
                [~,tmp] = memory;
                app.core.sys_constants.total_memory = tmp.PhysicalMemory.Total;
                app.core.sys_constants.free_memory = tmp.PhysicalMemory.Available;

            elseif ismac
                [~,app.core.sys_constants.total_memory] = system('sysctl -n hw.memsize');
                app.core.sys_constants.total_memory = str2double(app.core.sys_constants.total_memory);
                [~,page_memory_size] = system("vm_stat | grep 'page size' | awk '{print $8}'");
                page_memory_size = str2double(page_memory_size);
                [~,wired_memory] = system("vm_stat | grep 'wired' | awk '{print $4}'");
                wired_memory = str2double(wired_memory)*page_memory_size;
                app.core.sys_constants.free_memory = app.core.sys_constants.total_memory - wired_memory;
            
            elseif isunix % memory output is in kB => multiply by 1024 for consistency 
                [~,app.core.sys_constants.total_memory] = system("cat /proc/meminfo | grep MemTotal: | awk '{print $2}'");
                app.core.sys_constants.total_memory = str2double(app.core.sys_constants.total_memory)*1024; 
                [~,app.core.sys_constants.free_memory] = system("cat /proc/meminfo | grep MemAvailable: | awk '{print $2}'");
                app.core.sys_constants.free_memory = str2double(app.core.sys_constants.free_memory)*1024;
            end
        end

        function [wait_bar, tmr] = import_export_progress(app, process, n_frames, frame_size)
            % Function for progress bar of data import/export, with a `timer()` to update its progress per second
            %
            % Parameters:
            %    app (Quant4D)
            %    process (str) : "Import", "Export"
            %    n_frames (int) : total number of Real space frames (i.e. rx*ry)
            %    frame_size (int) : frame size in bytes
            %
            % Returns:
            %    wait_bar (quant4d.ProgressDialog) : dialog to display progress
            %    tmr (timer) : 1 Hz timer to update progress bar information (i.e. import rate)


            % `process` will be 'Import'/'Export', and used for texts like "Import/Export" + "ing/ed"
            wait_bar = progress_dialog(app, sprintf("\n%sing ...\n",process), "Data "+process, true, app.core.figures.Preview);

            % Total time and global variable for processed frames of
            % [this second, last second]
            total_time = tic;
            app.core.tmp_variables.frame_number = [0 0];
            
            % `timer()` to run the sub function per second
            tmr = timer("TimerFcn", @(~,~)update_waitbar(app, wait_bar), ...
                        "ExecutionMode", "fixedDelay", ...
                        "Name", process);
            
            % Start the timer now
            tmr.start();
            
            % Kill the timer when progress windows closes
            wait_bar.DeleteFcn = {@(~,~,t) kill_timer(app,t), tmr};

            function update_waitbar(app, wait_bar)
                % Update progress per second

                % Current  and previous frame number
                current_frame = app.core.tmp_variables.frame_number(1);
                previous_frame = app.core.tmp_variables.frame_number(2);

                % Estimate remaining time based on fraction of frames
                % processed since timer executes @ 1 Hz
                if current_frame == previous_frame
                    remaining_time = 0;
                else
                    remaining_time = (n_frames - current_frame) / ...
                                     (current_frame - previous_frame);
                end

                % update the progress dialog (the timer can fire once more after it closed)
                if ~isvalid(wait_bar)
                    return
                end
                wait_bar.update(current_frame/n_frames, ...
                        sprintf("%sed frames: %d/%d\nSpeed: %.2f MiB/s\nElapsed: %s \t|\t Remaining: %s", ...
                                process, current_frame, n_frames, (current_frame - previous_frame) * frame_size/1024^2, ...
                                duration(seconds(floor(toc(total_time))),'Format','mm:ss'), ...
                                duration(floor(seconds(remaining_time)),'Format','mm:ss') ...
                                )...
                         );
                
                % move current frame number to previous frame number slot
                app.core.tmp_variables.frame_number(2) = current_frame;
            end

            function kill_timer(app, tmr)
                % Function to kill the timer and keep windows disabled when
                % progress windows is closed

                if isvalid(tmr)          % a failed import may have deleted it already
                    stop(tmr);
                    delete(tmr);
                end
                app.enable_windows(false)
            end
        end

        function mask = import_mask(app, space)
            % Function to import mask for given (diffraction/real) space
            %
            % Parameters:
            %    app (Quant4D)
            %    space (str) : "Real", "Diffraction"
            %
            % Returns:
            %    mask (array) : array imported by user to mask Real or Diffraction space


            % get `data_size` from `space`: "n_pixels" or "n_frames"
            if space == "Real"
                space_name = "Real-space";
                data_size = app.core.dataset_parameters.n_frames;
            else % "Diffraction"
                space_name = "Diffraction";
                data_size = app.core.dataset_parameters.n_pixels;
            end

            mask = [];
            message = "";
            file_types = '*.tif;*.tiff;*.png;*.jpg;*.jpeg;*.bmp;*.gif';
            
            % open file selection UI
            [file,fpath] = uigetfile({file_types, ['Supported Types (' file_types ')']; ...
                                      '*.*','All Files (*.*)'}, ...
                                      sprintf("Select a mask image with shape [%d,%d]",data_size), ...
                                      "MultiSelect", "off");
            raise_windows(app);
            
            % get file extension
            try
                [~,~,extension] = fileparts(file);
            catch
                extension = "";
            end
            
            % force lowercase
            switch lower(extension)
                case {'.tif';'.tiff';'.png';'.jpg';'.jpeg';'.bmp';'.gif'}
                    % permute mask, `imread()` transposes images implicitly
                    mask = permute(imread([fpath,file]), [2 1 3]);
                    
                    % Check size/orientation
                    mask_size = size(mask, [1 2]);
                    
                    % If dimension mismatch
                    if ~isequal(mask_size, data_size)
                        % If dimension transposed
                        if isequal(mask_size, flip(data_size))
                            mask = permute(mask, [2 1 3]);
                            message = message + ...
                                sprintf("Image size [%d,%d] transposed to fit data's %s size [%d,%d].\n", mask_size, space_name, data_size);
                        else
                            notification_dialog(app, "warn", sprintf("Image size [%d,%d] does not fit data's %s size [%d,%d]!", ...
                                mask_size, space_name, data_size),"Dimension Mismatch");
                            return
                        end
                    end
                    % Convert to double
                    mask = double(mask);
                
                case ""
                    % Canceled, etc. -> return now
                    return
                
                otherwise
                    notification_dialog(app, "warn", "File type '*"+extension+"' currently not supported!", "Import Failed");
                    return
            end

            % check for NaNs and Infs, set any to 0
            if any(isnan(mask(:)) | isinf(mask(:)))
                mask(isnan(mask) | isinf(mask)) = 0;
                message = message + "NaN/Inf found in image, and set to 0.\n";
            end

            % Convert RGB to gray scale
            if size(mask,3) > 1
                mask = rgb2gray(mask);
                message = message + "Converted from RGB to grayscale.\n";
            end

            % Try to scale the maximum to 1
            mask_max = max(mask(:));
            if mask_max ~= 0 && mask_max ~= 1
                mask = mask/mask_max;
                message = message+"The maximum was "+mask_max+"; now scaled to 1, by `IMG = IMG/"+mask_max+"`.\n";
            end

            % Notification only when the image was changed to fit (feedback 2026-12-22: no
            % "check the mask image" dialog, and the mask window is not raised over the work)
            if message ~= ""
                notification_dialog(app, "help", sprintf("Please note:\n"+message), 'Mask Imported');
            end
        end

        function plot_all_patterns(app, event, roiOnly)
            % Wrapper function for (re)plotting all images
            %
            % Parameters:
            %    app (Quant4D)
            %    event (event.EventData)
            %    roiOnly (logical) : update images affected by a real-space ROI move
            %
            % Returns:
            %    None

            debug_time = tic;

            if nargin < 3
                roiOnly = false;
            end
            groups = app.core.ui_groups;
            affected = contains(groups.image_type, ["Primary";"Mask"]) | ...
                (ismember(app.Mode.Value, ["CoM" "DPC"]) & ...
                groups.image_type == "CoM" & groups.image_id ~= "ColorWheel");
            if roiOnly
                % ROI movement changes the diffraction pattern and the real
                % mask overlay. Other diffraction images are unchanged.
                affected = affected & (groups.image_id == "Diffraction" | groups.image_space == "Real");
            end
            static = is_static_event(app, event);
            for id = groups.image_id(affected)'
                if static || app.core.figures.(id).Visible
                    app.core.SettingsApp.plot_image(event, id, roiOnly)
                end
            end

            debug_toc(app, event, "", debug_time)
        end

        function status = is_different_to_previous(app, name, value)
            % Function to check whether the given name value is changed
            % compared to the previous value, and store the new value
            %
            % Parameters:
            %    app (Quant4D)
            %    name (str) : field name in app.previous_values
            %    value : value of app.previous_values.(name) to be tested for update
            %
            % Returns:
            %    status (bool) : Whether app.previous_values.(name) ~= value

            status = ~isfield(app.core.previous_values, name) || ...
                     ~isequal(app.core.previous_values.(name), value);
            if status
                app.core.previous_values.(name) = value;
            end
        end

        function mock_UI_callbacks(app, source, value)
            % Function to mock UI callbacks.
            %
            % Parameters:
            %    app (Quant4D)
            %    source : UI elements
            %    value (str) : additional information to be passed along to further function calls
            %
            % Returns:
            %    None

            arguments
                app {mustBeA(app, "Quant4D")}
                source
                value {mustBeText} = "";
            end
            
            % Set value if passed in
            if ~strcmp(value, "")
                if isequal(source, app.Mode) && value == "Preview"
                    mode_preview_item(app, true)    % the list only offers it while previewing
                end
                source.Value = value;
            end
            
            switch source
                case app.UpdateImages
                    % Update all images
                    update_images(app, struct("Source", source, "EventName", "ButtonPushed"))

                case app.core.SettingsApp.DisplayImage
                    % Update Display UI or Select current image
                    app.core.SettingsApp.display_callbacks(struct("Source", source, "EventName", "ValueChanged"))

                case app.core.ExportApp.SaveImagePrefix
                    % Update image saving prefix
                    app.core.ExportApp.save_callbacks(struct("Source", source, "EventName", "ValueChanged"))

                case {app.core.SettingsApp.ShowDiffractionAxes, app.core.SettingsApp.ShowRealAxes}
                    % Update axes annotations
                    app.core.SettingsApp.axis_direction_callbacks(struct("Source", source,"EventName", "ButtonPushed"))

                case app.RealROIShape
                    % Update real-space controls
                    realspace_ROI_callbacks(app, struct("Source", source, "EventName", "ValueChanged"));

                case app.CustomDetectorTable
                    % Update Custom Detectors for Main Table selection change
                    custom_detector_callbacks(app, struct("Source", source,"EventName", "SelectionChanged"))

                case app.CustomDetectorDetailsTable
                    % Mock Custom Detector Detail Table edit to update ROI/images
                    custom_detector_callbacks(app,struct("Source", source, "EventName", "CellEdit"))

                case app.core.ExportApp.SaveTabGroup
                    % Mock changing Save/Export tabs in Save window
                    app.core.ExportApp.export_callbacks(struct("Source", source, "EventName", "SelectionChanged"))

                case app.core.ImportApp.ImportFileSelect
                    % Mock import file select button
                    app.core.ImportApp.import_select_file(struct("Source", source, "EventName", "ButtonPushed"));

                case app.ShowImportWindow
                    % Mock user clicking "Import" button on main UI
                    app.core.ImportApp.import_callbacks(struct("Source", source, "EventName", "ButtonPushed"));

                case app.Mode
                    % Mock detector mode changed
                    detector_mode_callbacks(app, struct("Source", source, "EventName", "ValueChanged"));

                case app.PreviewButton
                    % Mock "Import Preview" button
                    preview_callbacks(app, struct("Source", source,"EventName", "ButtonPushed"))

                case app.ShowSaveWindow
                    % Mock user clicking "Save" button on main UI
                    app.core.ExportApp.save_callbacks(struct("Source", source, "EventName", "ButtonPushed"));
            end
        end

        function selection = notification_dialog(app, icon, msg, title_name, option)
            % Wrapper for notification dialog; use `sprintf()` before calling this function to process "\n" in `message`
            %
            % Parameters:
            %    app (Quant4D)
            %    icon (str) : "quest", "list", "help", "warn", "error", "none", ""
            %    msg (str) : dialog message
            %    title_name (str) : dialog title
            %    option : dialog selection options
            %
            % Returns:
            %    selection (str | int) : user response

            arguments
                app; 
                icon {mustBeText, mustBeMember(icon,{'quest', 'list', 'help', 'warn', 'error', 'none', ''})} = '';
                msg {mustBeText} = "";
                title_name {mustBeText} = "";
                option = ["OK", "Cancel"];
            end

            selection = "";

            % a batch run: no dialog, the message goes to the batch log
            if app.quiet_dialogs
                app.dialog_messages(end+1, 1) = strip(string(title_name) + ": " + replace(string(msg), newline, " "));
                if icon == "list"
                    selection = [];
                end
                return
            end

            % Quant4D's title-bar icon rather than MATLAB's on the dialog
            restore_icon = quant4d.dialogIcon(); %#ok<NASGU>
            
            % Set global default UI font size temporarily
            font_size = 9.5;
            default_font_size = get(0, 'DefaultUIControlFontSize');
            set(0, 'DefaultUIControlFontSize', font_size)
            beep

            switch icon
                case "quest"
                    % `questdlg()` will block all windows and background process
                    if numel(option) > 2
                        selection = questdlg(msg, ...
                                             title_name, ...
                                             option(1), ...
                                             option(2), ...
                                             option(3), ...
                                             option(1));
                    else
                        selection = questdlg(msg, ...
                                             title_name, ...
                                             option(1), ...
                                             option(2), ...
                                             option(1));
                    end
                
                case "list"
                    % `listdlg()` will block all windows and background process
                    selection = listdlg("ListString", option, ...
                                        "SelectionMode", "single", ...
                                        "PromptString", cellstr(split(msg,newline)), ...
                                        "Name", title_name, ...
                                        "ListSize", [300 150]);
                
                case {"help", "warn", "error", "none",""}
                    % The only way to set font size here is Tex; escape
                    % special characters in Tex; Tex is only used for font size
                    msg = "\fontsize{" + font_size + "}" + regexprep(msg, "([\\^_{}])", "\\$1");

                    % Disable windows because `msgbox()` cannot block `uifigure()` windows
                    enable_windows(app,false)
                    f = msgbox(msg, ...
                               title_name, ...
                               icon, ...
                               struct('WindowStyle','modal','Interpreter','tex'));
                    if isprop(f, "Icon")
                        f.Icon = quant4d.windowIcon("app");
                    end

                    % Enable windows when the notification is gone
                    f.DeleteFcn = {@(~,~) enable_windows(app,true)};

                    % ensure the message is brought to the front
                    figure(f)

                    % Block background process until `msgbox()` is gone
                    uiwait(f)
            end
            
            % Reset global default UI font size
            set(0, "DefaultUIControlFontSize", default_font_size)
        end

        function wait_bar = progress_dialog(app, msg, title_name, interruptible, parent)
            % Progress dialog (uiprogressdlg) in its own small, free-floating window
            %
            % Parameters:
            %    app (Quant4D)
            %    msg (str) : dialog message
            %    title_name (str) : dialog title
            %    interruptible (bool) : can the dialog be interrupted (Cancel button)
            %    parent (matlab.ui.Figure) : window to centre the dialog over (default: Diffraction);
            %                                if hidden, the first visible app window, else the screen
            %
            % Returns:
            %    wait_bar (quant4d.ProgressDialog) : dialog to display progress
            
            arguments
                app;
                msg {mustBeText} = "";
                title_name {mustBeText} = ""; 
                interruptible (1,1) {mustBeNumericOrLogical} = false;
                parent = app.core.figures.Diffraction;
            end

            % Disable all windows
            enable_windows(app,false)

            % Set mouse cursor to "busy"
            set(app.core.ui_groups.all_figures, "Pointer", "watch")

            if ~interruptible
                title_name = "(Uninterruptible) "+title_name;
            end

            % uiprogressdlg in its own uifigure rather than waitbar(), whose Java figure
            % ran out of memory on Windows without a GPU; not inside an app window, which
            % can be too narrow (clipping) or hidden.
            % Uninterruptible: indeterminate bar without a Cancel button.
            wait_bar = quant4d.ProgressDialog([parent; app.core.ui_groups.all_figures(:)], msg, title_name, interruptible);

            % For uninterruptible process:
            if ~interruptible
                % Enable windows and reset mouse pointer when the progress dialog is gone
                wait_bar.DeleteFcn = @(~,~) enable_windows(app,true);
            end
        end

        function unload_data(app, swap_data)
            % Function to unload data and clean all images; swap_data
            % keeps all previous parameters and simply swaps out data
            %
            % Parameters:
            %    app (Quant4D)
            %    swap_data (bool) : swap dataset (true), unload all data (false)
            %
            % Returns:
            %    None

            arguments
                app
                swap_data (1,:) {mustBeNumericOrLogical} = false;
            end

            % Disable windows for the data unload process
            enable_windows(app,false)

            app.core.closeAnalysis()
            for id = reshape(app.core.ui_groups.image_id, 1, [])
                delete(findobj(app.core.figures.(id), "Tag", "LineScanAxes"))
            end

            % reset main UI title
            app.Quant4D_Fig.Name = 'Quant4D';

            % Whether or not to swap dataset only, without changing
            % any existing parameters
            if ~swap_data
                % Clear all Axes
                arrayfun(@(x) cla(x), app.core.ui_groups.image_axes);
                cla(app.core.SettingsApp.HistogramAxes);
                
                % Clear all parameters, data structures, etc. 
                app.core.common_parameters = []; 
                app.core.annotations = [];
                app.core.images = [];
                app.core.masks = [];
                app.core.image_displays = [];
                app.CustomDetectorTable.Data(:,:) = [];
            end

            % Remove all data from GPU if in use
            try
                if app.core.dataset_parameters.gpu > 0
                    reset(parallel.gpu.GPUDevice.getDevice(app.core.dataset_parameters.gpu));
                    gpuDevice([]);
                end
            catch
            end

            % Clear data, parameters and Axes
            app.core.data = [];
            app.core.memfile = [];
            app.core.dataset_parameters = [];
            app.core.previous_values = [];
        end

        function annotation_shortcut(app, fig, event)
            if ~app.core.enabled || (isfield(app.core.tmp_variables, "drawing") && app.core.tmp_variables.drawing)
                return
            end
            if shortcut_key(app, fig, event)
                return
            end
            key = lower(string(event.Key));
            modifiers = string(event.Modifier);
            if fig == app.Quant4D_Fig
                if key == "delete" && isempty(event.Modifier) && ...
                        isequal(fig.CurrentObject, app.CustomDetectorTable)
                    delete_custom_selection(app)
                end
                return
            end

            id = string(fig.UserData.id);
            arrows = struct("leftarrow", [-1 0], "rightarrow", [1 0], "uparrow", [0 1], "downarrow", [0 -1]);
            if isfield(arrows, key) && all(ismember(modifiers, "shift"))
                % the arrow keys move the selected annotation (Shift: ten pixels; feedback 2026-12-22)
                nudge_selected_annotation(app, id, arrows.(key)*(1 + 9*any(modifiers == "shift")))
            elseif key == "f" && any(ismember(modifiers, ["control" "command"])) && ...
                    ismember(fig.UserData.space, ["Diffraction" "Real" "Preview"])
                open_image_analysis(app, id, "FFT of Region")
            elseif ismember(key, ["l" "m"]) && any(ismember(modifiers, ["control" "command"])) && ...
                    ~any(modifiers == "shift") && ismember(fig.UserData.space, ["Diffraction" "Real"])
                % Ctrl+L: Line Profile; Ctrl+M: Measure (feedback 2026-12-23), as the Python version
                tools = struct("l", "Line Profile", "m", "Measure");
                open_image_analysis(app, id, tools.(key))
            elseif key == "delete" && isempty(event.Modifier)
                delete_selected_annotation(app, id)
            end
        end

        function moved = nudge_selected_annotation(app, id, step)
            % Move the selected ROI of image window `id` by `step` = [right up] pixels on screen, as a
            % drag would: its ROIMoved listener (UserData.Move) runs, or the analysis tools refresh.
            moved = false;
            ax = app.core.image_axes.(id);
            rois = findobj(ax, "-regexp", "Type", "^images\.roi\.");
            rois = rois(arrayfun(@(r) isprop(r, "Selected") && r.Selected, rois));
            if isempty(rois)
                return
            end
            roi = rois(1);
            if isprop(roi, "InteractionsAllowed") && ~ismember(string(roi.InteractionsAllowed), ["all" "translate"])
                return
            end
            d = step;
            if ax.XDir == "reverse", d(1) = -d(1); end
            if ax.YDir == "reverse", d(2) = -d(2); end           % images: y grows downwards
            evt = struct("EventName", "ROIMoved", "Source", roi);
            if isprop(roi, "Center") && ~isa(roi, "images.roi.Rectangle")
                evt.PreviousCenter = roi.Center;
                roi.Center = roi.Center + d;
                evt.CurrentCenter = roi.Center;
            end
            if isprop(roi, "Position") && ~(isprop(roi, "Center") && ~isa(roi, "images.roi.Rectangle"))
                evt.PreviousPosition = roi.Position;
                if isa(roi, "images.roi.Rectangle")
                    roi.Position(1:2) = roi.Position(1:2) + d;
                else
                    roi.Position = roi.Position + d;
                end
                evt.CurrentPosition = roi.Position;
            elseif isprop(roi, "Position")
                evt.PreviousPosition = evt.PreviousCenter;
                evt.CurrentPosition = evt.CurrentCenter;
            end
            for name = ["Radius" "SemiAxes" "RotationAngle"]
                if isprop(roi, name)
                    evt.("Previous" + name) = roi.(name);
                    evt.("Current" + name) = roi.(name);
                end
            end
            listener = [];
            if isstruct(roi.UserData) && isfield(roi.UserData, "Move") && isa(roi.UserData.Move, "event.listener")
                listener = roi.UserData.Move;
            end
            if ~isempty(listener) && isvalid(listener)
                listener.Callback(roi, evt)
            else
                refresh_image_analysis(app, id, true)
            end
            moved = true;
        end

        function delete_selected_annotation(app, id)
            if isfield(app.core.analysis, id)
                tools = struct2cell(app.core.analysis.(id));
                for k = 1:numel(tools)
                    tool = tools{k};
                    if isvalid(tool) && ~isempty(tool.ROI) && isvalid(tool.ROI) && tool.ROI.Selected
                        delete(tool)
                        return
                    end
                end
            end
            if app.RealROIShape.Value ~= "full" && isfield(app.core.annotations, "RealROI") && ...
                    isfield(app.core.annotations.RealROI, id)
                roi = app.core.annotations.RealROI.(id);
                if isvalid(roi) && roi.Selected
                    mock_UI_callbacks(app, app.RealROIShape, "full")
                    return
                end
            end
            if id == "Diffraction"
                delete_custom_selection(app)
            end
        end

        function delete_custom_selection(app)
            if app.Mode.Value == "Custom" && ~isempty(app.CustomDetectorTable.Selection)
                custom_detector_callbacks(app, struct("Source", app.CustomDetectorDeleteMask))
            end
        end

        function finish_roi_drawing(app)
            if isvalid(app) && isvalid(app.Quant4D_Fig)
                app.core.tmp_variables.drawing = false;
                enable_windows(app,true)
            end
        end

        function handled = shortcut_key(app, source, event)
            % The main window's menu handles its own accelerators. Use the same
            % menu entries for keys received by the other app windows.
            handled = true;
            key = lower(string(event.Key));
            modifiers = lower(string(event.Modifier));
            control = any(ismember(modifiers, ["control" "command"]));
            shifted = any(modifiers == "shift");
            if control && ~shifted && key == "w" && source ~= app.Quant4D_Fig
                % Ctrl+W closes Settings, Import, Save, an image or analysis window (feedback
                % 2026-12-22), through its close request, as its title bar's close button does
                close(source)
            elseif isempty(modifiers) && key == "f1"
                main_menu_selected(app, struct("Source", app.Quant4DHelpMenu))
            elseif isempty(modifiers) && key == "f5" && app.UpdateImages.Enable
                mock_UI_callbacks(app, app.UpdateImages)
            elseif control && ~shifted && key == "home"
                apply_layout(app, "Default");      % Window > Layouts > Default (feedback 2026-12-23)
            elseif control && ~any(modifiers == "alt")
                if shifted && any(key == ["1" "2"])
                    % Menu accelerators cannot include Shift: Ctrl+Shift+1 and Ctrl+Shift+2 show
                    % the mask windows, handled here for every window (the main window included)
                    if key == "1"
                        menu = app.ShowDiffractionMaskMenu;
                    else
                        menu = app.ShowRealSpaceMaskMenu;
                    end
                else
                    if key == "slash" && ~shifted
                        show_shortcuts(app)     % Ctrl+/ : the shortcut list (no menu accelerator can be "/")
                        return
                    end
                    if key == "z" && shifted || key == "y" && ~shifted && source ~= app.Quant4D_Fig
                        redo_step(app)          % Ctrl+Shift+Z (no accelerator has Shift); Ctrl+Y elsewhere
                        return
                    elseif key == "z" && ~shifted && source ~= app.Quant4D_Fig && ~can_select_text(source.CurrentObject)
                        undo_step(app)          % in the main window the Edit menu's accelerator does it
                        return
                    end
                    switch key
                        case "o"
                            if ~shifted && source == app.Quant4D_Fig
                                handled = false;      % the menu accelerator (Ctrl+O) handles it
                                return
                            end
                            if shifted
                                menu = app.SwapDatasetMenu;
                            else
                                menu = app.ImportDatasetMenu;
                            end
                        case "s"
                            if ~shifted && source == app.Quant4D_Fig
                                handled = false;      % the menu accelerator (Ctrl+S) handles it
                                return
                            end
                            if shifted
                                menu = app.AutoSaveImagesMenu;
                            else
                                menu = app.SaveImagesMenu;
                            end
                        otherwise
                            if shifted || source == app.Quant4D_Fig || ...
                                    (key == "a" && can_select_text(source.CurrentObject))
                                handled = false;
                                return
                            end
                            imageMenus = reshape(app.core.ui_groups.image_window_menus, 1, []);
                            menus = [imageMenus, app.ShowAllImagesMenu, app.HideAllImagesMenu, ...
                                app.UpdateAllImagesMenu, app.CustomApertureMathsMenu, app.QuitMenu];
                            menu = menus(strcmpi(key, {menus.Accelerator}));
                    end
                end
                if isempty(menu) || ~menu.Enable
                    handled = false;
                elseif any(menu == app.core.ui_groups.image_window_menus)
                    image_menu_selected(app, struct("Source", menu))
                else
                    main_menu_selected(app, struct("Source", menu))
                end
            else
                handled = false;
            end

            function editable = can_select_text(component)
                editable = isa(component, "matlab.ui.control.EditField") || ...
                    isa(component, "matlab.ui.control.NumericEditField") || ...
                    isa(component, "matlab.ui.control.TextArea") || ...
                    isa(component, "matlab.ui.control.Spinner") || ...
                    isa(component, "matlab.ui.control.Table") || ...
                    (isa(component, "matlab.ui.control.DropDown") && component.Editable);
            end
        end

        function reset_display(app)
            % Brightness, contrast and gamma of the selected image back to their
            % defaults (double-click on the histogram), as the Python version
            id = app.core.SettingsApp.DisplayImage.Value;
            app.core.image_axes.(id).UserData.brightness = 50;
            app.core.image_axes.(id).UserData.contrast = 50;
            app.core.SettingsApp.display_callbacks(struct("Source", app.core.SettingsApp.DisplayGammaReset, "EventName", "ButtonPushed"))
        end

        function histogram_clicked(app, source, event)
            % A double-click on the histogram, its bars or its handles resets the display
            if isprop(event, "SelectionType")
                double_click = string(event.SelectionType) == "double";
            else
                double_click = string(ancestor(source, "figure").SelectionType) == "open";
            end
            if double_click && app.core.SettingsApp.DisplayContrast.Enable
                reset_display(app)
            end
        end

        function place_gamma_handle(app, low, high, gamma)
            % Put the histogram's gamma handle on the gamma curve at the middle of the
            % display window [low high]; it only moves up and down
            if ~isfield(app.core.annotations, "hist") || ~isfield(app.core.annotations.hist, "Gamma") || ...
               ~isvalid(app.core.annotations.hist.Gamma)
                return
            end
            y_lim = app.core.SettingsApp.HistogramAxes.YLim;
            x_mid = (low + high)/2;
            point = app.core.annotations.hist.Gamma;
            point.Position = [x_mid, y_lim(1) + 0.5^gamma*diff(y_lim)];
            if all(isfinite([x_mid y_lim]))
                point.DrawingArea = [x_mid, y_lim(1), 0, diff(y_lim)];
            else
                point.DrawingArea = "auto";
            end
            point.Visible = app.core.SettingsApp.DisplayGamma.Enable && high > low;
        end

        function move_histogram_gamma(app, source, event)
            % The gamma handle was dragged: gamma = log(height fraction)/log(1/2), within
            % the gamma spinner's limits; the curve follows live
            y_lim = app.core.SettingsApp.HistogramAxes.YLim;
            fraction = min(max((event.CurrentPosition(2) - y_lim(1))/diff(y_lim), 1e-6), 1 - 1e-6);
            limits = app.core.SettingsApp.DisplayGammaSpinner.Limits;
            gamma = min(max(log(fraction)/log(0.5), max(limits(1), 1e-3)), limits(2));

            id = app.core.SettingsApp.DisplayImage.Value;
            app.core.image_axes.(id).UserData.gamma = gamma;

            curve = [];
            if isfield(app.core.annotations.hist, "gamCrv")
                curve = app.core.annotations.hist.gamCrv;
            end
            if ~isempty(curve) && isvalid(curve) && numel(curve.XData) > 1 && curve.XData(end) > curve.XData(1)
                x = curve.XData;
                curve.YData = ((x - x(1))/(x(end) - x(1))).^gamma*diff(y_lim) + y_lim(1);
            end

            app.core.SettingsApp.display_callbacks(struct("Source", source, "EventName", event.EventName))
        end

        function pick_beam(app, click)
            % Alignment mode: a double-click on the diffraction pattern makes the disk
            % under it the transmitted beam: the disk there is fitted (quant4d.fitDisk, which also
            % finds weak and uneven disks), starting from the current beam radius and, in case that
            % is far off, from the detected circle around the click; failing that, the detected
            % circle nearest the click is taken; with none there either, the beam centre goes to
            % the click and keeps its radius. As the Python version.
            n = app.core.dataset_parameters.n_pixels;
            pattern = app.core.images.Diffraction*(-1)^app.core.SettingsApp.DispColorMapInvert.Value;
            r_range = [1, max(2, ceil(min(n)/4))];
            state = warning("off");
            restore = onCleanup(@() warning(state));
            try
                [centers, radii] = imfindcircles(pattern, r_range, "Sensitivity", 0.9);
                if isempty(centers)
                    [centers, radii] = imfindcircles(imgaussfilt(pattern, 5), r_range, "Sensitivity", 0.9);
                end
            catch
                centers = zeros(0, 2);
                radii = zeros(0, 1);
            end
            centers = fliplr(centers);          % imfindcircles on the X x Y array: [y x]
            k = quant4d.pickDisk(centers, radii, click);

            stored = quant4d.internal.gather(app.core.images.Diffraction).';     % as stored, never inverted
            fit = struct("found", false);
            if app.TransBeamR.Value > 1
                fit = quant4d.fitDisk(stored, click, app.TransBeamR.Value, Adapt=true);
            end
            if k && norm(centers(k, :) - click) <= radii(k)
                % with a beam radius far too small the fit settles on a detail inside the disk: a
                % clearly better fit that confirms the detected circle wins
                other = quant4d.fitDisk(stored, centers(k, :), radii(k));
                slack = max(1, 0.1*radii(k));
                if other.found && other.coverage >= 0.9 && abs(other.radius - radii(k)) <= slack && ...
                        norm(other.center - centers(k, :)) <= slack && ...
                        (~fit.found || other.score > 1.5*fit.score)
                    fit = other;
                end
            end
            if fit.found
                set_beam(fit.center, fit.radius)
            elseif k
                set_beam(centers(k, :), radii(k))
            else
                set_beam(click, app.TransBeamR.Value)
            end

            function set_beam(xy, r)
                app.TransBeamR.Value = min(max(r, app.TransBeamR.Limits(1)), app.TransBeamR.Limits(2));
                app.TransBeamX.Value = min(max(xy(1), app.TransBeamX.Limits(1)), app.TransBeamX.Limits(2));
                app.TransBeamY.Value = min(max(xy(2), app.TransBeamY.Limits(1)), app.TransBeamY.Limits(2));
                transmitted_beam_callbacks(app, struct("Source", "", "EventName", ""));
            end
        end

        function add_equal_sides_menu(app, roi)
            % "Fix Circle" (ellipse) / "Fix Square" (rectangle) on a real-space ROI's
            % right-click menu: makes the sides equal (the longer one) and keeps them so,
            % on every real-space window, as the Python version
            if isa(roi, "images.roi.Ellipse")
                label = "Fix Circle";
            else
                label = "Fix Square";
            end
            if isempty(roi.ContextMenu)
                roi.ContextMenu = uicontextmenu(ancestor(roi, "figure"));
            end
            uimenu(roi.ContextMenu, ...
                   "Text", label, ...
                   "Tag", "EqualSides", ...
                   "Separator", "on", ...
                   "MenuSelectedFcn", @(menu, ~) set_equal_sides(app, menu.Checked == "off"));
        end

        function set_equal_sides(app, on)
            % Fix Circle / Fix Square on (equal sides, aspect ratio fixed) or off
            rois = struct2cell(app.core.annotations.RealROI);
            rois = [rois{:}];
            roi = app.core.annotations.RealROI.Real;
            if on
                if isa(roi, "images.roi.Ellipse")
                    roi.SemiAxes = max(roi.SemiAxes)*[1 1];
                else
                    centre = roi.Position(1:2) + roi.Position(3:4)/2;
                    side = max(roi.Position(3:4));
                    roi.Position = [centre - side/2, side, side];
                end
                % the other windows and the diffraction pattern follow
                move_real_ROI(app, roi, struct("Source", roi, "EventName", "ROIMoved"))
            end
            for r = rois
                if isprop(r, "FixedAspectRatio")
                    r.FixedAspectRatio = on;
                end
                set(findobj(r.ContextMenu, "Tag", "EqualSides"), "Checked", on)
            end
        end

        function raise_windows(app, top)
            % Bring the app's visible windows to the front, `top` last so it ends on top.
            % File/folder pickers on Windows leave them behind the MATLAB desktop.
            %
            % Parameters:
            %    app (Quant4D)
            %    top (matlab.ui.Figure) : window to put on top (default: main window)
            %
            % Returns:
            %    None

            arguments
                app
                top = app.Quant4D_Fig
            end

            drawnow
            for f = reshape(app.core.ui_groups.all_figures, 1, [])
                if isvalid(f) && f.Visible == "on" && f ~= top
                    figure(f)
                end
            end
            if isvalid(top) && top.Visible == "on"
                figure(top)
            end
        end

        function show_preview_windows(app)
            importer = app.core.ImportApp;
            hasFile = isfile(importer.ImportFilePath.Value);
            showImage = hasFile && importer.PreviewRequested;
            app.PreviewGrid.Visible = hasFile;
            app.ModePanel.Visible = hasFile;
            app.EmptyDatasetGrid.Visible = ~hasFile;
            if showImage
                settle_on_first_show(app, app.core.figures.Preview)
            end
            set([app.core.figures.Preview, app.core.figures.Settings], "Visible", showImage)
            if showImage && importer.Import_Fig.Visible == "on"
                figure(importer.Import_Fig)
            end
        end

        function update_import_prompt(app, loaded)
            % Only the "Import data" button of the empty-dataset page is highlighted;
            % the toolbar icon stays neutral.
            app.importPrompt = app.importPrompt && ~loaded;
            app.ShowImportWindow.BackgroundColor = min(1, app.Quant4D_Fig.Color + 0.02);
        end

        function position = center_import_window(app)
            fig = app.core.figures.Import;
            screen = app.core.sys_constants;
            % on the main window's monitor (its work area: the taskbar left out)
            area = window_work_area(app, app.Quant4D_Fig);
            figSize = fig.Position(3:4);
            inset = window_top_inset(app, fig);
            center = area(1:2) + area(3:4)/2 - [0 inset/2];
            position = quant4d.fitWindowToWorkArea([center - figSize/2, figSize], area, ...
                screen.title_height, screen.decor_height, screen.decor_width, inset);
            fig.Position = position;
        end

        function inset = window_top_inset(app, fig)
            inner = fig.Position;
            outer = fig.OuterPosition;
            inset = sum(outer([2 4])) - sum(inner([2 4]));
            screen = app.core.sys_constants;
            hasMenu = fig == app.Quant4D_Fig;
            if ispc
                % Position-driven UI figures can report an OuterPosition that omits the
                % native caption and menu. Fractional DPI then shows a rounding difference
                % even when no frame is reported. Reserve room in MATLAB's logical pixels.
                titleInset = max(32, screen.decor_height);
                menuInset = max(22, screen.menu_height);
                inset = max(inset, titleInset + hasMenu * menuInset);
            elseif inset <= 0 && fig ~= app.core.SettingsApp.Settings_Fig
                inset = screen.title_height + hasMenu * screen.menu_height;
            end
            inset = max(0, ceil(inset));
        end

        function place_settings_on_first_show(app, fig)
            if ~app.firstSettingsShow || fig.Visible ~= "on" || ...
                    ~isfield(app.core.tmp_variables, "window_positions")
                return
            end
            app.firstSettingsShow = false;
            align_settings_with_main(app)
            % and again once the window is drawn: before that its frame (and so the inset) is not
            % measured right, and it opened a title bar too low (feedback 2026-12-22, 2026-12-23)
            place_later(app, 0.4, @realign)

            function realign()
                try
                    if ~isvalid(app) || ~isvalid(fig) || fig.Visible ~= "on"
                        return
                    end
                    if quant4d.internal.interruptsApp()
                        place_later(app, 0.5, @realign)
                    else
                        align_settings_with_main(app)
                    end
                catch
                end
            end
        end

        function move_window(~, fig, position)
            % Put `fig` at `position`, also when its Position already says so: a window shown for
            % the first time can sit elsewhere on screen (Settings a menu bar lower) while its
            % Position holds the value set, and setting the same value again does not move it
            % (feedback 2026-12-23: Ctrl+Home only fixed windows that had been moved)
            if fig.Visible == "on" && max(abs(fig.Position - position)) < 0.5
                fig.Position = position + [0 1 0 0];
                drawnow nocallbacks
            end
            fig.Position = position;
        end

        function align_settings_with_main(app)
            % The Settings window beside the main window, title bars level (as the Default layout
            % places it), on the main window's monitor.
            fig = app.core.figures.Settings;
            main = app.Quant4D_Fig;
            % the main window still where the startup / Default arrangement put it: the work area's
            % top, exactly as Default places Settings (its own inset measured before it is first
            % drawn put it a title bar too low: feedback 2026-12-22, 2026-12-23)
            arranged = quant4d.internal.getfieldOr(app.core.tmp_variables, "main_arranged", []);
            atTop = isstruct(arranged) && max(abs(main.Position - arranged.position)) < 2;
            for pass = 1:2
                drawnow nocallbacks
                if atTop
                    frameTop = arranged.top;
                else
                    frameTop = sum(main.Position([2 4])) + window_top_inset(app, main);
                end
                position = fig.Position;
                position(1) = sum(main.Position([1 3])) + 1;
                position(2) = frameTop - window_top_inset(app, fig) - position(4);
                move_window(app, fig, position)
            end
            keep_window_on_screen(app, fig)
            if isfield(app.core.tmp_variables, "window_positions")
                app.core.tmp_variables.window_positions.Settings = fig.Position;
            end
        end

        function arrange_workspace(app, onPrimary)
            % Align the title bars at the work area's top edge, even though
            % only the main window has a menu bar above its client area.
            arguments
                app
                onPrimary (1,1) logical = false
            end
            screen = app.core.sys_constants;
            % the work area of the monitor the main window is on now (feedback 2026-12-22); at
            % startup the primary's, where the splash was (its design-time position can be on any
            % monitor, or none: feedback 2026-12-23)
            if onPrimary
                area = screen.screen_avail;
            else
                area = window_work_area(app, app.Quant4D_Fig);
            end
            top = sum(area([2 4]));
            figs = app.core.figures;
            % the sizes of the startup arrangement, which Windows > Layouts > Default restores
            % (feedback 2026-12-23: Default only moved the windows back to where they mostly were)
            if ~isfield(app.core.tmp_variables, "default_sizes")
                app.core.tmp_variables.default_sizes = struct("Main", app.Quant4D_Fig.Position(3:4), ...
                    "Settings", figs.Settings.Position(3:4));
            end
            mainSize = app.core.tmp_variables.default_sizes.Main;
            settingsSize = app.core.tmp_variables.default_sizes.Settings;
            imageSize = [mainSize(2) mainSize(2)];
            groups = app.core.ui_groups;
            others = ~ismember(groups.image_id, ["Diffraction" "Preview" "Real" "ColorWheel"]) & ...
                groups.image_type ~= "Mask";
            step = max(screen.title_height + screen.decor_height, 24);
            for pass = 1:2
                main = place_at_top(app.Quant4D_Fig, area(1), mainSize);
                settings = place_at_top(figs.Settings, sum(main([1 3])) + 1, settingsSize);
                diffraction = place_at_top(figs.Diffraction, sum(settings([1 3])) + 1, imageSize);
                preview = place_at_top(figs.Preview, diffraction(1), imageSize);
                next = sum(diffraction([1 3])) + 1;
                real = place_at_top(figs.Real, next, imageSize);
                importer = center_import_window(app);
                % the other images of each space staggered behind its main image, a title bar
                % apart, so each can be seen and picked (as the Python version)
                for space = ["Diffraction" "Real"]
                    anchor = diffraction;
                    if space == "Real", anchor = real; end
                    ids = groups.image_id(others & groups.image_space == space);
                    dx = step;
                    if anchor(1) + anchor(3) + numel(ids)*step > sum(area([1 3]))
                        dx = -step;                 % no room on the right: back over the screen
                    end
                    for k = 1:numel(ids)
                        position = place_at_top(figs.(ids(k)), anchor(1) + k*dx, imageSize);
                        position(2) = max(area(2), position(2) - k*step);   % down as far as fits
                        move_window(app, figs.(ids(k)), position)
                    end
                end
                if pass == 1
                    drawnow nocallbacks
                end
            end
            app.core.tmp_variables.main_arranged = struct("position", app.Quant4D_Fig.Position, "top", top);
            app.core.tmp_variables.window_positions = struct("Main", main, "Settings", settings, ...
                "Diffraction", diffraction, "Preview", preview, "Real", real, ...
                "Import", importer, "Save", figs.Save.Position);

            function position = place_at_top(fig, left, size)
                inset = window_top_inset(app, fig);
                position = [left, top-inset-size(2), size];
                position = quant4d.fitWindowToWorkArea(position, area, screen.title_height, ...
                    screen.decor_height, screen.decor_width, inset);
                % Fit can shrink an oversized window. Keep its frame at the top.
                position(2) = top - inset - position(4);
                move_window(app, fig, position)
            end
        end

        function place_app_windows(app)
            % Apply positions again after App Designer has drawn the windows.
            drawnow
            arrange_workspace(app, true)

            % Icons set while the windows were being created can stay blank in the installed app
            % although their paths are right: set them again now the windows are drawn
            quant4d.fixIconPaths(app, fileparts(mfilename('fullpath')), "Quant4D.xml", true)
            quant4d.fixIconPaths(app.core.SettingsApp, fileparts(which("Quant4DSettings")), "Quant4DSettings.xml", true)

            % Startup ends in Import/Preview mode with no file chosen yet: whatever opened the
            % preview panel, preview image or Settings window during startup, hide them again
            if app.Mode.Value == "Preview"
                show_preview_windows(app)
            end
        end

        function place_windows_after_startup(app)
            % Started when startup_function is done: a timer that fires earlier redraws in the
            % middle of the startup, and MATLAB's linkprop then stopped with "Index in position 2
            % exceeds array bounds" (seen on a slow machine).
            %
            % The windows are placed again when every one is drawn, as Ctrl+Home does: windows
            % measured before they were drawn could open a menu bar low, a different one each time
            % (feedback 2026-12-23). Twice, as a slow start draws them late; not once the user has
            % moved one.
            place_later(app, 0.5, @rearrange)
            place_later(app, 2, @rearrange)

            function rearrange()
                try
                    if ~isvalid(app)
                        return
                    end
                    if quant4d.internal.interruptsApp()
                        place_later(app, 0.5, @rearrange)
                        return
                    end
                    placed = app.core.tmp_variables.window_positions;
                    placed.Quant4D = placed.Main;
                    figs = app.core.figures;
                    figs.Quant4D = app.Quant4D_Fig;
                    for name = ["Quant4D" "Settings" "Diffraction" "Preview" "Real" "Import"]
                        if figs.(name).Visible == "on" && ~only_drawn_low(app, figs.(name), placed.(name))
                            return
                        end
                    end
                    arrange_workspace(app)
                catch
                end
            end
        end

        function enable_windows(app, state)
            % Function to enable/disable windows/UI; disable is only
            % for notification/progress bar/busy background, etc.
            %
            % Parameters:
            %    app (Quant4D)
            %    state (bool) : enable (true) or disable (false) all windows
            %
            % Returns:
            %    None
            
            arguments
                app
                state (1,1) {mustBeNumericOrLogical} = true;
            end

            % Startup runs behind the splash, before the App Designer
            % windows are ready to render enabled-state transitions.
            if app.startingUp && ~state
                return
            end
            preview_mode = app.Mode.Value == "Preview";

            % Detector Mode UI, keep disabled in Import Preview Mode unless a dataset is loaded
            app.Mode.Enable = state && (~preview_mode || ~isempty(app.core.dataset_parameters));
            app.ModeMenuButton.Enable = logical(state) && ~preview_mode;   % greyed while previewing, as Python

            % Real-space ROI controls, keep disabled in Import Preview Mode
            set(app.RealPanel, "Enable",switch_on_off(app, state && ~preview_mode))
            if state && ~preview_mode
                % re-enabling the panel can bring its controls back as they were when it was
                % disabled: an ROI from a file, loaded while the "Mask Imported" note was up,
                % kept Invert greyed (feedback 2026-12-23)
                shape = string(app.RealROIShape.Value);
                app.RealROIInvert.Enable = shape ~= "full";
                set([app.RealROIFrameLabel; app.RealXLabel; app.RealROIFrameX; app.RealYLabel; app.RealROIFrameY], ...
                    "Enable", shape == "point")
            end

            % Other UIs can be enabled in Import Preview Mode
            set([app.ShowImportWindow; app.ShowSaveWindow; app.AutoSaveImage; ...
                 app.UpdateImages; app.BrightnessButton; app.ShowSettingsWindow; ...
                 app.ModePanel], "Enable", logical(state))

            % The Settings, Save/Export and Import apps follow through the core's event
            app.core.set_enabled(state)
            update_parity_menus(app)

            % Disable all images when not "on"; visible means disable
            set(app.core.ui_groups.image_grayout, "Visible", ~state)
            
            % Also reset all windows' mouse pointer when enabling UIs
            if state
                set(app.core.ui_groups.all_figures,'Pointer','arrow');
            end
        end

        function create_other_windows(app)
            % Function to create other UI windows and Image figures
            %
            % Parameters:
            %    app (Quant4D)
            %
            % Returns:
            %    None
            
            debug_time = tic;

            % Set window position without using `movegui()`, to avoid its implicit `drawnow`
            title_height = app.core.sys_constants.title_height;
            decor_width = app.core.sys_constants.decor_width;
            
            % Available sizes of width/height/left/bottom/right/top
            screen_width = app.core.sys_constants.screen_avail(3);
            screen_height = app.core.sys_constants.screen_avail(4);
            screen_left = app.core.sys_constants.screen_avail(1)+decor_width/2;
            screen_bottom = app.core.sys_constants.screen_avail(2);
            screen_right = screen_left+screen_width-decor_width;
            screen_top = screen_bottom+screen_height-title_height; % top excluding title bar
            horizontal_center = (screen_left+screen_right)/2;
            vertical_center = (screen_bottom+screen_top)/2;

            app.CustomDetectorTable.ContextMenu = app.CDDelContext;
            app.custom_detector_duplicate = uimenu(app.CDDelContext, ...
                Text="Duplicate Selected Mask", Tag="DuplicateCustomDetector", ...
                MenuSelectedFcn=@app.custom_detector_callbacks);

            % Create other UI Windows
            % The Settings, Import and Save/Export apps were created in `startup_function()`; show their windows with the others
            app.core.figures.Settings = app.core.SettingsApp.Settings_Fig;
            app.core.figures.Import = app.core.ImportApp.Import_Fig;
            app.core.figures.Save = app.core.ExportApp.Save_Fig;
            app.core.figures.Save.Name = "Export Data";
            app.core.figures.Import.Position(1:2) = [horizontal_center vertical_center] - app.core.figures.Import.Position(3:4)/2;
            
            % Move to Save UI to the center
            app.core.figures.Save.Position(1:2) = [horizontal_center vertical_center] - app.core.figures.Save.Position(3:4)/2;
            
            % Set main windows `app.Quant4D_Fig` other properties and move to top left
            app.Quant4D_Fig.Position(1:2) = [screen_left, screen_top - app.Quant4D_Fig.Position(4)];
            app.Quant4D_Fig.SizeChangedFcn = [];
            app.Quant4D_Fig.WindowKeyPressFcn = @app.annotation_shortcut;
            % the wheel over the custom mask coordinate table steps the selected number, like a spinner
            % (CurrentPoint follows the pointer only while a motion function is set)
            app.Quant4D_Fig.WindowScrollWheelFcn = @(~, event) app.step_details_table(event.VerticalScrollCount);
            app.Quant4D_Fig.WindowButtonMotionFcn = @(~, ~) [];
            set([app.core.figures.Settings, app.core.figures.Save], "WindowKeyPressFcn", @UI_key_press);

            % When the main window `app.Quant4D_Fig` is deleted (e.g. closing), also delete the other apps and windows
            core = app.core;
            app.Quant4D_Fig.DeleteFcn = @(~,~) core.close_all();

            % Move Settings UI next to main window
            app.core.figures.Settings.Position(1:2) = [sum(app.Quant4D_Fig.Position([1,3]))+1, app.Quant4D_Fig.Position(2)];

            for f = [app.Quant4D_Fig; app.core.figures.Settings; app.core.figures.Import; app.core.figures.Save]'
                app.keep_window_on_screen(f)
            end

            image_size = min([app.Quant4D_Fig.Position(4), screen_width, screen_height]);

            % Set limits/values for image window resize options in settings window
            set([app.core.SettingsApp.SetDiffractionWindowWidth, ...
                 app.core.SettingsApp.SetDiffractionWindowHeight, ...
                 app.core.SettingsApp.SetRealWindowWidth, ...
                 app.core.SettingsApp.SetRealWindowHeight], ...
                {"Limits"}, ...
                {[1 screen_width]; ...
                 [1 screen_height]; ...
                 [1 screen_width]; ...
                 [1 screen_height]}, ...
                "Value", ...
                image_size)

            % Create Image Windows with inputs:
            %   id
            %   title
            %   space (Diffraction/Real/ColorWheel/Preview)
            %   type (Primary/Mask/CoM/Test/Preview)
            %   colormap
            %   position/size

            create_axes_figure("ColorWheel",...
                               "Color Wheel for Phase Direction", ...
                               "ColorWheel", ...
                               "CoM", ...
                               "hsv", ...
                               [horizontal_center 1 200 200]);
            axtoolbar(app.core.image_axes.ColorWheel, {"datacursor"});

            % First layout, as the Python version: the diffraction windows in a column
            % beside Settings, the real-space windows in the next, each column at the top
            % of the screen with its primary image at the corner and the others staggered
            % behind it by a title bar
            layout = quant4d.imageWindowLayout(app.core.sys_constants.screen_avail, ...
                                               app.core.figures.Settings.Position, ...
                                               image_size, title_height, decor_width);

            create_axes_figure("Diffraction", ...
                               "Diffraction", ...
                               "Diffraction", ...
                               "Primary", ...
                               "inferno", ...
                               layout.Diffraction);

            % Dropdown on the diffraction window, top left: how the patterns in the
            % real-space ROI are combined (sum, mean, max, std, ...)
            app.diffraction_dropdown = uidropdown(app.core.figures.Diffraction, ...
                "Items", {'sum', 'mean', 'max', 'min', 'std', 'sqrt', 'ln', 'log10'}, ...
                "Value", 'mean', ...
                "Tooltip", "Pattern: how the diffraction patterns of the real-space ROI are combined (sum, mean, max, min, std). NOTE: max, min and std can be significantly slower when interacting with a real-space ROI!", ...
                "ValueChangedFcn", @app.move_real_ROI, ...
                "Position", [0, app.core.figures.Diffraction.Position(4) - 22, 65, 22]);

            create_axes_figure("DiffractionMask", ...
                               "Diffraction Mask", ...
                               "Diffraction", ...
                               "Mask", ...
                               "gray", ...
                               layout.DiffractionMask);

            % Diffraction preview image for import
            create_axes_figure("Preview", ...
                               "Preview", ...
                               "Preview", ...
                               "Preview", ...
                               "inferno", ...
                               app.core.figures.Diffraction.Position);
            
            % Real-space images in the next column (see `layout` above)
            image_left = sum(app.core.figures.Diffraction.Position([1,3]))+1;
            image_bottom = app.Quant4D_Fig.Position(2);
            
            ids = ["Real"; "CoMPhMag"; "CoMPh"; "CoMMag"; "CoMX"; "CoMY"; "dCoM"; "iCoM"; "RealMask"];
            titles = ["Real-space"; "CoM Phase (Magnitude-shaded)"; "CoM Phase"; "CoM Magnitude"; "CoM X"; "CoM Y"; "dCoM"; "iCoM"; "Real-space Mask"];
            space = "Real";
            types = ["Primary"; "CoM"; "CoM"; "CoM"; "CoM"; "CoM"; "CoM"; "CoM"; "Mask"];
            cmaps = ["gray"; "hsv"; "hsv"; "gray"; "gray"; "gray"; "gray"; "gray"; "gray"];
            
            % Real-space image figures
            for i_figure = 1:numel(ids)
                create_axes_figure(ids(i_figure), ...
                                   titles(i_figure), ...
                                   space, ...
                                   types(i_figure), ...
                                   cmaps(i_figure), ...
                                   layout.(ids(i_figure)));
            end

            % Variable names, image names and image types (tag) for all patterns'/images' figures/axes/images
            app.core.ui_groups.image_id = string(fieldnames(app.core.image_axes));                            % ID/fieldnames under `app.image_axes` `app.figures` `app.images` `app.image_dispays` etc
            app.core.ui_groups.image_space = string(structfun(@(x) x.UserData.space, app.core.image_axes));   % Spaces ("Real"/"Diffraction")
            app.core.ui_groups.image_type = string(structfun(@(x) x.UserData.type, app.core.image_axes));     % Types ("Primary", "CoM" related, "Mask")
            app.core.ui_groups.image_name = string(structfun(@(x) x.UserData.name, app.core.image_axes));     % Names/Titles
            
            % AND their Axes/Figure objects, as well as the gray overlay to disable them
            app.core.ui_groups.image_axes = arrayfun(@(x) app.core.image_axes.(x), app.core.ui_groups.image_id);
            app.core.ui_groups.image_figures = arrayfun(@(x) app.core.figures.(x), app.core.ui_groups.image_id);
            app.core.ui_groups.image_grayout = arrayfun(@(x) app.core.figures.(x).UserData.grayout, app.core.ui_groups.image_id); % Set them visible to disable the axes
            
            % Variable names for all diffraction-sized figures/axes/images AND THEN their Axes objects
            app.core.ui_groups.diffraction_id = app.core.ui_groups.image_id(app.core.ui_groups.image_space == "Diffraction");
            app.core.ui_groups.diffraction_axes = arrayfun(@(x) app.core.image_axes.(x), app.core.ui_groups.diffraction_id);
            
            % Variable names for all real-space-sized figures/axes/images AND THEN their Axes objects
            app.core.ui_groups.real_id = app.core.ui_groups.image_id(app.core.ui_groups.image_space == "Real");
            app.core.ui_groups.real_axes = arrayfun(@(x) app.core.image_axes.(x), app.core.ui_groups.real_id);

            % set title bar icons
            % (the Python version's window icons, icons/windows: app, settings, import, export,
            % diffraction, real space, masks, CoM)
            window_icon = @quant4d.windowIcon;
            app.Quant4D_Fig.Icon = window_icon("app");
            app.core.figures.Settings.Icon = window_icon("settings");
            app.core.figures.Save.Icon = window_icon("export");
            app.core.figures.Import.Icon = window_icon("import");
            app.core.figures.ColorWheel.Icon = window_icon("com");
            set(arrayfun(@(x) app.core.figures.(x), app.core.ui_groups.real_id), 'Icon', window_icon("realspace"))
            com_id = app.core.ui_groups.real_id(startsWith(app.core.ui_groups.real_id, ["CoM" "iCoM" "dCoM"]));
            set(arrayfun(@(x) app.core.figures.(x), com_id), 'Icon', window_icon("com"))
            app.core.figures.Diffraction.Icon = window_icon("diffraction");
            app.core.figures.Preview.Icon = window_icon("diffraction");
            app.core.figures.DiffractionMask.Icon = window_icon("mask");
            app.core.figures.RealMask.Icon = window_icon("mask");

            % Button icons and images, which App Designer stores relative to the app
            quant4d.fixIconPaths(app, fileparts(mfilename('fullpath')), "Quant4D.xml")
            
            % Group all "Show ... Window" buttons related to CoM/DPC
            app.core.ui_groups.CoM_buttons = findall(app.core.SettingsApp.MomentWindowsGrid, "Type", "uistatebutton");
            
            % (The detector panels were moved into the main window at the start of `startup_function()`)
            
            % Group all window `figure` `uifigure`
            app.core.ui_groups.all_figures = [app.Quant4D_Fig; structfun(@(f) f, app.core.figures)];

            setup_window_buttons(app)
            setup_state_buttons(app)
            setup_real_roi_numbers(app)
            setup_com_controls(app)
            apply_main_theme(app, string(getpref("Quant4D", "Theme", "auto")))
            debug_toc(app, [], "", debug_time)


            %%% Sub functions of `otherFigures()`
            % Keyboard shortcuts for main UI windows
            function UI_key_press(source, event)
                debug_time = tic;
                if strcmp(event.Key, "escape")
                    close(source)
                    return
                end
                shortcut_key(app, source, event);
                debug_toc(app, event, "", debug_time)
            end

            % Hide window instead of closing it
            function hide_window(source, ~)
                if isvalid(app)
                    if isfield(source.UserData, "id")
                        note_window_choice(app, source.UserData.id, false)    % closed by the user
                    end
                    source.Visible = "off";
                else
                    delete(source);
                end
            end

            % Create Image Window/Axes
            function create_axes_figure(id, name, space, ax_type, color_map, position)
                fig = uifigure("Visible", "off", ...
                               "Name", name, ...
                               "Position", position, ...
                               "MenuBar", "none", ...
                               "NumberTitle", "off", ...
                               "IntegerHandle", "off", ...
                               "Color", app.core.sys_constants.background_color, ...
                               "WindowButtonDownFcn", @clicked_window, ...
                               "WindowScrollWheelFcn", @scroll_figure, ...
                               "CloseRequestFcn", @hide_window, ...
                               "KeyPressFcn", @figure_key_press, ...
                               "WindowKeyPressFcn", @app.annotation_shortcut, ...
                               "AutoResizeChildren", 'off', ...
                               "SizeChangedFcn", @resize_figure, ...
                               "Tag", space + " " + ax_type);

                % allow for custom axes toolbar
                enableLegacyExplorationModes(fig)

                % An overlay on figure to cover axes; disables the axes when visible
                grayout = annotation(fig, ...
                                     "rectangle", [0 0 1 1], ...
                                     "Visible", "off", ...
                                     "FaceColor", [0.96 0.96 0.96], ...
                                     "FaceAlpha", 0.7);

                % Not `Clipping` axes to let images expand beyond the axes when zooming in
                ax = axes(fig, ...
                          "Color", "k", ...
                          "Colormap", quant4d.mplColormap(color_map), ...
                          "CLimMode", "manual", ...
                          "Units", "normalized", ...
                          "Position", [0 0 1 1], ...
                          "DataAspectRatio", [1 1 1], ...
                          "XTick", [], ...
                          "YTick", [], ...
                          "XColor", "k", ...
                          "YColor", "k", ...
                          "Box", 1, ...
                          "Clipping", 0, ...
                          "NextPlot", "add", ...
                          "Interactions", [], ...
                          "Tag", space + " " + ax_type);
                
                % Toolbar & its `restoreview()`
                tool_bar = axtoolbar(ax, {"export", "datacursor", "pan", "zoomin", "zoomout", "restoreview"});
                %tool_bar.Children(end).ButtonPushedFcn = @restore_view;
                
                % override `Save as` button to open Save/Export UI
                set(findobj(tool_bar,'Tooltip','Save as'), 'ButtonPushedFcn', @(~,~)app.mock_UI_callbacks(app.ShowSaveWindow))

                % Data Tips
                cursor_mode = datacursormode(fig);
                cursor_mode.UpdateFcn = @show_value;
                set(cursor_mode.UIContextMenu.Children,"Visible", "off")
                
                % Image properties
                if color_map == "gray"
                    vector_color = "r";
                else
                    vector_color = "w";
                end

                ax.UserData = struct("id", id, ...
                                     "name", name, ...
                                     "space", space, ...
                                     "type", ax_type, ...
                                     "colormap", color_map, ...
                                     "invert", false, ...
                                     "mask_opacity", 0, ...
                                     "brightness", 50,...
                                     "contrast", 50,...
                                     "gamma", 1,...
                                     "vector_field", false,...
                                     "vector_color", vector_color);

                fig.UserData = struct("id", id, ...
                                      "name", name, ...
                                      "space", space, ...
                                      "type", ax_type, ...
                                      "grayout", grayout);

                % add references to fig and ax to their respective lists
                app.core.figures.(id) = fig;
                app.core.image_axes.(id) = ax;

                if ismember(space, ["Real", "Diffraction"]) && ismember(ax_type, ["Primary", "Mask", "CoM"])
                    menu = uicontextmenu(fig);
                    % the Python version's menu and order (feedback 2026-12-23). The keys are part of
                    % the text: the image window's key handler acts on them (annotation_shortcut), an
                    % Accelerator here would be a second one. A real-space ROI is deleted from its own
                    % right-click menu.
                    if ismac
                        ctrl = "Cmd+";
                    else
                        ctrl = "Ctrl+";
                    end
                    uimenu(menu, Text="Reset View", Tag="ResetImageView", ...
                        Tooltip="Show the whole image (Home)", ...
                        MenuSelectedFcn=@(~,~) reset_image_view(app, id));
                    uimenu(menu, Text="Line Profile  (" + ctrl + "L)", Tag="LineProfile", Separator="on", ...
                        Tooltip="Draw a line on the image and plot the intensity along it (+/- change its width)", ...
                        MenuSelectedFcn=@(~,~) open_image_analysis(app, id, "Line Profile"));
                    uimenu(menu, Text="FFT of Region  (" + ctrl + "F)", Tag="RegionFFT", ...
                        Tooltip="Draw a rectangle on the image and show the FFT of what is inside it", ...
                        MenuSelectedFcn=@(~,~) open_image_analysis(app, id, "FFT of Region"));
                    uimenu(menu, Text="Measure  (" + ctrl + "M)", Tag="Measure", ...
                        Tooltip="Draw a line on the image: its length (calibrated), direction and, in mrad, the lattice spacing", ...
                        MenuSelectedFcn=@(~,~) open_image_analysis(app, id, "Measure"));
                    uimenu(menu, Text="Region Statistics", Tag="RegionStats", ...
                        Tooltip="Draw a rectangle on the image: pixel count, area, sum, mean, std, median, min and max inside it", ...
                        MenuSelectedFcn=@(~,~) open_image_analysis(app, id, "Region Statistics"));
                    menu.ContextMenuOpeningFcn = @(~,~) update_image_menu(app, id, menu);
                    ax.ContextMenu = menu;
                end

                % listener for window activation when title bar is clicked
                addlistener(fig, 'FigureActivated', @clicked_window);

                %% Sub sub functions
                % "restoreview" goes back to the limits of the actual image, nothing more/less.
                function restore_view(~, event)
                    axis(event.Axes, app.core.common_parameters.(lower(event.Axes.UserData.space)+"_axes_limit"))
                    event.Axes.Position = [0 0 1 1];
                    app.diffraction_dropdown.Position = [0, app.core.figures.Diffraction.Position(4) - app.diffraction_dropdown.Position(4), 65, 22];
                end

                % Modify Data Tips to show the raw value from `app.images.(...)`
                function data_tip = show_value(~, event)
                    x = event.Position(1);
                    y = event.Position(2);
                    value = strtrim(sprintf('%14.7g',app.core.images.(event.Target.Parent.UserData.id)(x,y)));
                    data_tip = sprintf('Value: \\bf%s\n\\rmX: \\bf%g\\rm, Y: \\bf%g', value, x, y);
                    calibrated = calibrated_text(app, string(event.Target.Parent.UserData.id), x, y);
                    if strlength(calibrated)
                        data_tip = sprintf('%s\n%s', data_tip, calibrated);
                    end
                end

                % Select image in Display/contrast panel unless DisplayLock
                % is selected, which leaves the selected window fixed,
                % which is especially useful for watching image statistics
                % change as a detector or ROI moves
                function clicked_window(source, event)
                    % late activation events can arrive after the app was closed
                    if ~isvalid(app), return, end
                    id = string(source.UserData.id);
                    if ~isa(event, "matlab.ui.eventdata.WindowMouseData")
                        refresh_image_analysis(app, id, true)
                    end

                    % Click and drag on the image (not on an ROI or other annotation) pans it
                    if isa(event, "matlab.ui.eventdata.WindowMouseData") && source.SelectionType == "normal"
                        lineAx = findobj(source, "Tag", "LineScanAxes", "Visible", "on");
                        if ~isempty(lineAx) && (isequal(event.HitObject, lineAx) || ...
                                isequal(ancestor(event.HitObject, "axes"), lineAx))
                            return
                        end
                        start_pan(source, event.HitObject)
                    end

                    % Alignment mode: double-click a disk on the diffraction pattern to
                    % make it the transmitted beam, as the Python version
                    if id == "Diffraction" && isa(event, "matlab.ui.eventdata.WindowMouseData") && ...
                       source.SelectionType == "open" && app.Mode.Value == "Alignment" && ...
                       isfield(app.core.images, "Diffraction") && ~isempty(app.core.images.Diffraction)
                        pick_beam(app, app.core.image_axes.Diffraction.CurrentPoint(1, 1:2))
                    end
                    if ~app.core.SettingsApp.DisplayLock.Value && app.core.SettingsApp.DisplayImage.Value ~= id && ismember(id, app.core.SettingsApp.DisplayImage.ItemsData)
                        % The window is already being activated: tell display_callbacks
                        % not to call figure() on it again. With uifigures, figure()
                        % and FigureActivated are asynchronous, so raising the window
                        % here made two windows re-activate each other endlessly.
                        app.core.tmp_variables.selected_by_activation = true;
                        try
                            mock_UI_callbacks(app, app.core.SettingsApp.DisplayImage, id)
                        catch err
                            app.core.tmp_variables.selected_by_activation = false;
                            rethrow(err)
                        end
                        app.core.tmp_variables.selected_by_activation = false;
                    end
                end

                % Pan an image window by click and drag: only from the image itself or the
                % empty axes, so ROIs and other annotations keep their own dragging, and
                % not while the user is drawing an ROI
                function start_pan(fig, hit)
                    ax = app.core.image_axes.(string(fig.UserData.id));
                    on_image = isequal(hit, ax) || ...
                               (isa(hit, "matlab.graphics.primitive.Image") && isequal(ancestor(hit, "axes"), ax));
                    drawing = isfield(app.core.tmp_variables, "drawing") && app.core.tmp_variables.drawing;
                    if isempty(hit) || ~on_image || drawing
                        return
                    end
                    grab = ax.CurrentPoint(1, 1:2);
                    fig.Pointer = "fleur";
                    fig.WindowButtonMotionFcn = @(~, ~) pan_motion(ax, grab);
                    fig.WindowButtonUpFcn = @(f, ~) stop_pan(f);
                end

                % Keep the grabbed point under the cursor (data units, so reversed or
                % rotated axes pan the right way)
                function pan_motion(ax, grab)
                    shift = ax.CurrentPoint(1, 1:2) - grab;
                    ax.XLim = ax.XLim - shift(1);
                    ax.YLim = ax.YLim - shift(2);
                end

                function stop_pan(fig)
                    fig.WindowButtonMotionFcn = "";
                    fig.WindowButtonUpFcn = "";
                    fig.Pointer = "arrow";
                end

                % ensure that the diffraction dropdown stays pinned to the
                % upper left corner of the diffraction figure/axis during
                % resizing
                function resize_figure(source, ~)
                    % (the dropdown is created after the window, whose first resize can come first)
                    if source == app.core.figures.Diffraction && ~isempty(app.diffraction_dropdown) && isvalid(app.diffraction_dropdown)
                        app.diffraction_dropdown.Position = [0, app.core.figures.Diffraction.Position(4) - app.diffraction_dropdown.Position(4), 65, 22];
                    end
                    if isvalid(app) && isfield(app.core.ui_groups, "image_id")
                        draw_scale_bar(app, string(source.UserData.id))
                    end
                end

                % Keyboard shortcuts for
                function figure_key_press(fig, event)
                    debug_time = tic;
                    
                    % calling figure parameters
                    id = string(fig.UserData.id);
                    if isfield(app.core.analysis, id)
                        children = app.core.analysis.(id);
                        if isfield(children, "LineProfile") && isvalid(children.LineProfile) && ...
                                children.LineProfile.key(event)
                            return
                        end
                    end
                    if isempty(app.core.common_parameters) || ...
                            ~isempty(findobj(fig, "Tag", "LineScanAxes", "Visible", "on"))
                        return
                    end
                    space = fig.UserData.space;
                    ax = app.core.image_axes.(id);
                    if space == "ColorWheel"
                        return
                    end

                    % Ctrl + {+ =} zoom in, Ctrl + {- _} zoom out (main keyboard or keypad), Home shows
                    % the whole image, as the Python version. Without Ctrl the same keys change a
                    % line profile's width (handled above, `ImageAnalysis.key`). Panning is by
                    % dragging only (no arrow keys), as in Python.
                    key = event.Key;
                    modified = any(ismember(string(event.Modifier), ["control", "command"]));
                    if ~modified && ismember(key, {'equal', 'add', 'hyphen', 'subtract'})
                        return      % bare zoom keys do nothing here: zooming needs Ctrl
                    end
                    if modified && ismember(key, {'equal', 'add'})
                        key = 'add';
                    elseif modified && ismember(key, {'hyphen', 'subtract'})
                        key = 'subtract';
                    end

                    switch key
                        case 'subtract'
                            scroll_figure(fig, struct("VerticalScrollCount", 1));
                        case 'add'
                            scroll_figure(fig, struct("VerticalScrollCount", -1));
                        case 'home'
                            % the whole image (before a dataset is loaded: the image that is shown)
                            whole = full_axes_limit(app, ax);
                            if ~isempty(whole)
                                ax.XLim = whole(1:2);
                                ax.YLim = whole(3:4);
                            end
                        otherwise
                            return
                    end

                    debug_toc(app, event, "", debug_time)
                end

                % function to allow the user to zoom via the mouse scroll
                % wheel without having to click the zoom in/out icons on
                % the axes toolbar; all axes in a given space are linked,
                % so this will carry across to all axes in that space
                function scroll_figure(source, event)
                    zoom_ax = source.CurrentAxes;
                    % zoom in/out by 10% (5% on either side) with each
                    % mouse wheel scroll; VerticalScrollCount == -1 for an
                    % upward scroll and == 1 for a downward scroll
                    zoom_amount = 0.05*[-1 1]*event.VerticalScrollCount;
                    zoom_ax.XLim = zoom_ax.XLim + diff(zoom_ax.XLim)*zoom_amount;
                    zoom_ax.YLim = zoom_ax.YLim + diff(zoom_ax.YLim)*zoom_amount;

                    % get axis limits for the given space
                    lim = full_axes_limit(app, zoom_ax);
                    if isempty(lim)
                        return
                    end

                    % check limits
                    zoom_range_x = diff(zoom_ax.XLim);
                    zoom_range_y = diff(zoom_ax.YLim);
                    ax_range_x = diff(lim(1:2));
                    ax_range_y = diff(lim(3:4));

                    % x
                    switch sum(isbetween(zoom_ax.XLim, lim(1), lim(2)))
                        case 0
                            % both limits are out of bounds
                            zoom_ax.XLim = clip(zoom_ax.XLim, lim(1), lim(2));
                        case 1
                            % one limit is out of bounds
                            
                        case 2
                            % all good
                    end

                    % y
                    switch sum(isbetween(zoom_ax.YLim,lim(3),lim(4)))
                        case 0
                            % both limits are out of bounds
                            zoom_ax.YLim = clip(zoom_ax.YLim, lim(3), lim(4));
                        case 1
                            % one limit is out of bounds

                        case 2
                            % all good
                    end
                    
                end
            end
        end

        function clean_dataset_nonfinite(app)
            if ~isempty(app.core.memfile)
                notification_dialog(app, "warn", ...
                    "Import into Physical Memory to edit nonfinite samples in a mapped dataset.", ...
                    "Dataset Is Read-Only");
                return
            end
            app.core.zeroNonfinite();
        end

        function selection = check_NaN(app, image, preview)
            % Function to check NaN/Inf in data/image
            %
            % Parameters:
            %    app (Quant4D)
            %    image (array) : image to be checked for the presence of NaNs
            %    preview (bool) : 
            %
            % Returns:
            %    selection

            arguments
                app
                image {mustBeNumericOrLogical} = 0;
                preview (1,1) {mustBeNumericOrLogical} = true;
            end
            
            selection="";
            if quant4d.internal.hasNonfinite(image)
                title_text = 'NaN/Inf in Data!';
                message = "There are NaN/Inf values in the data! Which may " + ...
                          "indicate the data structure is not correctly set " + ...
                          "(e.g. wrong Data Type, Byte Order, Data Offset, " + ...
                          "Data Header/Footer, etc).\n\nIf any data are " + ...
                          "corrupt, NaN and Inf values can be set to 0.";

                if preview
                    selection = app.core.ImportApp.confirm_nonfinite(message, title_text);

                elseif app.core.dataset_parameters.pixels_binning > 1 || (app.core.dataset_parameters.footer + app.core.dataset_parameters.header) > 0
                    selection = notification_dialog(app, ...
                                                    'quest', ...
                                                    sprintf(message+"\n\nRe-importing with corrected configuration is suggested."), ...
                                                    title_text, ...
                                                    ["Continue", "Set NaNs to 0"]);
                
                else
                    selection = notification_dialog(app, ...
                                                    'quest', ...
                                                    sprintf(message+"\n\nDo you want to swap the byte-order?"), ...
                                                    title_text, ...
                                                    ["Yes, try to swap the byte-order", "No"]);
                    
                    % Select the Data Info tab and bring Settings to the front
                    app.core.SettingsApp.SettingsTabGroup.SelectedTab = app.core.SettingsApp.InfoTab;
                    figure(app.Quant4D_Fig)
                    figure(app.core.figures.Settings) 
                    
                    % Execute the swap byte order callbacks
                    if startsWith(selection, "Yes")
                        app.core.SettingsApp.dataset_options_callbacks(struct("Source",app.SwapByteOrderMenu,"EventName", "ButtonPushed"))
                    end
                end
            end
        end

        function get_screen_info(app)
            % Function to check the size of various screen attributes.
            %
            % Parameters:
            %    app (Quant4D)
            %
            % Returns:
            %    None

            % Screen size, work area and window decorations (works without Java)
            info = quant4d.screenInfo();
            for name = ["screen_size" "monitor_positions" "screen_pixel_scale" "title_height" "menu_height" "decor_height" "decor_width" "screen_avail" "work_areas"]
                app.core.sys_constants.(name) = info.(name);
            end
        end

        function get_sys_constants(app)
            % Function to get/set system constants 
            %
            % Parameters:
            %    app (Quant4D)
            %
            % Returns:
            %    None

            % Default app background color
            app.core.sys_constants.background_color = app.Quant4D_Fig.Color;

            % highlight state buttons when enabled
            app.core.sys_constants.highlight_color = [0.702, 1.00, 0.702];
            % state buttons that are on (light; dark): the Python version's checked buttons (#DCE9B4; #3D4B17)
            app.core.sys_constants.state_on_color = [220 233 180; 61 75 23]/255;
            
            % Warning color
            app.core.sys_constants.warning_color = [1.00, 0.65, 0.00];
            
            % Get native endianness
            [~,~,endian] = computer();
            app.core.sys_constants.system_endianness = lower(endian);
            app.core.sys_constants.endian_text = struct("l",'Little Endian',"b",'Big Endian');
        end

        function save_vector_field(app)
            % Function to save vector field images.
            %
            % Parameters:
            %    app (Quant4D)
            %
            % Returns:
            %    None

                % Create temporary figure with axes
                fig = figure("Visible", "on");
                ax = axes(fig);
                ax.NextPlot = "replace";
                imagesc(ax, app.core.images.CoMPh, "AlphaData", app.core.images.CoMMagNorm);
                set(ax, ...
                    "DataAspectRatio", [1 1 1], ...
                    "XTick", [], ...
                    "YTick", [], ...
                    "YDir", "reverse", ...
                    "Color", "k");
                axis(ax, app.core.common_parameters.real_axes_limit);
                colormap(ax, quant4d.mplColormap("hsv"));

                % get the vector field sampling (1:1, 1:2, etc)
                vec = app.core.image_axes.CoMPhMag.UserData.vector_field;

                set(ax, "NextPlot", "add");
                quiver(ax, ...
                       1:vec:app.core.dataset_parameters.n_frames(1),...
                       1:vec:app.core.dataset_parameters.n_frames(2),...
                       -app.core.images.CoMX(1:vec:end,1:vec:end)./vec,...
                       -app.core.images.CoMY(1:vec:end,1:vec:end)./vec,...
                       1/vec,"w");
                set(ax, ...
                    "DataAspectRatio", [1 1 1], ...
                    "XTick", [], ...
                    "YTick", [], ...
                    "YDir", "reverse", ...
                    "NextPlot", "replace");
                axis(ax, app.core.common_parameters.real_axes_limit);

                % Save as a .png, .fig, and .pdf (vector image, not pixelated)
                %fig.InvertHardcopy = "off";
                exportgraphics(fig,strcat(app.core.ExportApp.SaveImagePrefix.Value, "VectField.png"), "Resolution", 1000, "BackgroundColor", "k");
                saveas(fig,strcat(app.core.ExportApp.SaveImagePrefix.Value, "VectField.fig"));
                exportgraphics(fig,"VectField_vector.pdf", 'ContentType', 'vector', "BackgroundColor","K")
                fig.Visible = "off";

                % write vector field to a comma-separated text file
                writematrix([-app.core.images.CoMX(1:vec:end,1:vec:end)./vec ...
                             -app.core.images.CoMY(1:vec:end,1:vec:end)./vec], ...
                             strcat(app.core.ExportApp.SaveImagePrefix.Value, "vector_field.txt"));
                
                close(fig);
        end

        function clear_detectors(app)
            % Function to delete plotted detectors if they exist.
            %
            % Parameters:
            %    app (Quant4D)
            %
            % Returns:
            %    None

            % Transmitted Beam alignment
            delete(findobj(app.core.image_axes.Diffraction, "Tag","TransBeamAnnot"))

            % Annular detectors and Segmented detectors
            delete(findobj(app.core.image_axes.Diffraction, '-regexp', "Tag", "AnnDetrAnnot"))
            delete(findobj(app.core.image_axes.Diffraction, "Tag", "SegDetrAnnot"))

            % Virtual apertures
            delete(findobj(app.core.image_axes.Diffraction, "Tag", "VrApertAnnot"))

            % Custom detectors - hide Custom ROIs only
            set(findobj(app.core.image_axes.Diffraction.Children, '-regexp', "Tag", "Custom "), "Visible", false);

            % Scan direction alignment
            delete(findobj(app.core.image_axes.Diffraction, "Tag", "ScanDirAnnot"))
        end

        function draw_real_ROI(app, event, roi_type)
            % Function to draw Real-space ROI of various shapes on real space image(s)
            %
            % Parameters:
            %    app (Quant4D)
            %    event (event.EventData)
            %    roi_type (str) : "full", "point", "ellipse", "rectangle", "poly", "file"
            %
            % Returns:
            %    None

            arguments
                app
                event
                roi_type {mustBeText, mustBeMember(roi_type,{'full', 'point', 'ellipse', 'rectangle', 'poly', 'file'})} = 'full';
            end

            % Delete all previous ROIs
            delete(findobj(app.core.ui_groups.real_axes, "Tag",'Real-space ROI'))

            % set roi polygon color
            color = [1 0.5 0.5];

            % Special case for drawing polygon ROI
            if roi_type == "poly"
                % List for available real-space images
                real_space_images = app.core.ui_groups.image_space == "Real" & ...
                                   app.core.ui_groups.image_type ~= "Mask" & ...
                                   ismember(app.core.ui_groups.image_id,app.core.SettingsApp.DisplayImage.ItemsData);

                if sum(real_space_images) == 1
                    selection = 1;
                else
                    selection = notification_dialog(app, ...
                                              'list', ...
                                              sprintf("Select a Real-space Image to draw a polygon ROI.\n\n" + ...
                                                "Press 'Esc' to cancel during drawing. Please refer to MATLAB's 'drawpolygon' for more tips.\n"), ...
                                              "Draw Polygon ROI", ...
                                              app.core.ui_groups.image_name(real_space_images));
                end
                
                % Revert to "full" is canceled
                if isempty(selection)
                    mock_UI_callbacks(app, app.RealROIShape, "full");
                    return;
                end
                
                % Bring selected image window to front
                options = app.core.ui_groups.image_id(real_space_images);
                selection_index = options(selection);
                ax = app.core.image_axes.(selection_index);
                figure(app.core.figures.(selection_index))
                
                % The windows are not greyed out while drawing: callbacks ignore input meanwhile
                % (see `tmp_variables.drawing`)
                % Draw temporary polygon for positions; no click-and-drag panning meanwhile
                app.core.tmp_variables.drawing = true;
                tmp_polygon = drawpolygon(ax, "Color", color);
                app.core.tmp_variables.drawing = false;
                polygon_position = tmp_polygon.Position;
                delete(tmp_polygon)

                % Revert to "full" is canceled
                if isempty(polygon_position)
                    mock_UI_callbacks(app, app.RealROIShape, "full");
                    return;
                end
            end
            
            % Draw ROIs on Real-space images, except the mask image
            real_space_limits = [diff(app.core.image_axes.Real.XLim), diff(app.core.image_axes.Real.YLim)]; 
            pos = [app.RealROIFrameX.Value app.RealROIFrameY.Value];

            for selection_index = app.core.ui_groups.image_id(app.core.ui_groups.image_space == "Real" & app.core.ui_groups.image_type ~= "Mask")'
                switch roi_type
                    case "full"
                        roi = drawrectangle(app.core.image_axes.(selection_index), ...
                                            "Position", [1 1 real_space_limits], ...
                                            "Visible", 0, ...
                                            "EdgeAlpha", 0, ...
                                            "FaceAlpha", 0);
                    
                    case "point"
                        % kept on the scan's frames (feedback 2026-12-23: it could be dragged off)
                        roi = drawpoint(app.core.image_axes.(selection_index), ...
                                        "Position",pos, ...
                                        "DrawingArea", [0.5 0.5 app.core.dataset_parameters.n_frames]);
                    
                    case "ellipse"
                        roi = drawellipse(app.core.image_axes.(selection_index), ...
                                          "Center", pos, ...
                                          "SemiAxes", min(0.1*real_space_limits)*[1 1], ...
                                          "FaceAlpha", 0);
                    
                    case "rectangle"
                        roi = drawrectangle(app.core.image_axes.(selection_index), ...
                                            "Position", [pos-0.1*real_space_limits, 0.2*real_space_limits], ...
                                            "Rotatable", true, ...
                                            "FaceAlpha",0);
                    
                    case "poly"
                        roi = drawpolygon(app.core.image_axes.(selection_index), ...
                                          "Position", polygon_position, ...
                                          "FaceAlpha", 0);
                    
                    case "file"
                        roi = drawrectangle(app.core.image_axes.(selection_index), ...
                                            "Position", [1 1 real_space_limits], ...
                                            "Visible", 0, ...
                                            "EdgeAlpha", 0, ...
                                            "FaceAlpha",0);
                        % no outline on the real-space image (feedback 2026-12-22): the mask
                        % window and the mask opacity show the file's ROI
                end

                set(roi, ...
                    "Deletable", true, ...
                    "Color", color, ...
                    "Tag", "Real-space ROI");

                roi.UserData.Move = addlistener(roi, "MovingROI", @app.move_real_ROI);
                addlistener(roi, "ROIMoved", @app.move_real_ROI);
                addlistener(roi, "DeletingROI", @app.move_real_ROI);
                app.core.annotations.RealROI.(selection_index) = roi;
                % chosen: selected, so the arrow keys move it at once (feedback 2026-12-23)
                if ismember(roi_type, ["point" "ellipse" "rectangle" "poly"])
                    roi.Selected = true;
                end

                % Right-click "Fix Circle" / "Fix Square", as the Python version
                if ismember(roi_type, ["ellipse" "rectangle"])
                    add_equal_sides_menu(app, roi)
                end
            end

            move_real_ROI(app, app.core.annotations.RealROI.Real, event)
            % the real-space window forward, to take the arrow keys
            if ismember(roi_type, ["point" "ellipse" "rectangle" "poly"]) && ~app.startingUp && ...
                    app.core.figures.Real.Visible == "on" && isa(event, "matlab.ui.eventdata.ValueChangedData")
                figure(app.core.figures.Real)
            end
        end

        function move_real_ROI(app, source, event)
            % Function to move Real-space ROIs on real space image(s)
            %
            % Parameters:
            %    app (Quant4D)
            %    source (images.roi.Rectangle | images.roi.Point | images.roi.Ellipse | images.roi.Polygon) : Real-space ROIs
            %    event (event.EventData)
            %
            % Returns:
            %    None

            debug_time = tic;
            
            % if the user deletes the ROI, revert to `Full Image`
            if strcmp(event.EventName, 'DeletingROI')
                app.RealROIShape.Value = "full";
                mock_UI_callbacks(app, app.RealROIShape, "full");
                return;
            end

            % Update panel values for individual probe positions
            roi = app.core.annotations.RealROI.Real;
            x = app.RealROIFrameX.Value;
            y = app.RealROIFrameY.Value;
            
            switch source
                case app.RealROIFrameX
                    % Force X >= 1
                    x = max(1, event.Value);
                
                case app.RealROIFrameY
                    % Force Y >= 1
                    y = max(1, event.Value);

                case app.diffraction_dropdown
                
                otherwise % E.g. ROIs
                    roi = source;
                    switch app.RealROIShape.Value
                        case {'rectangle', 'full', 'file'}
                            position = source.Position(1:2) + source.Position(3:4)/2;
                            x = position(1);
                            y = position(2);
                        case 'point'
                            x = source.Position(1);
                            y = source.Position(2);
                        case 'ellipse'
                            x = source.Center(1);
                            y = source.Center(2);
                        case 'poly'
                            % avoid any warnings that arise when:
                            % 'Polyshape has duplicate vertices,
                            % intersections, or other inconsistencies
                            % that may produce inaccurate or unexpected
                            % results. Input data has been modified to
                            % create a well-defined polyshape.'
                            warning('off','MATLAB:polyshape:repairedBySimplify');
                            [x, y] = centroid(polyshape(source.Position));
                    end
            end

            x = round(x);
            y = round(y);
            % on the scan: frames 1..n (feedback 2026-12-23)
            nFrames = app.core.dataset_parameters.n_frames;
            x = min(max(x, 1), nFrames(1));
            y = min(max(y, 1), nFrames(2));

            % A point ROI sits on whole frames, dragged or typed (feedback 2026-12-22)
            if app.RealROIShape.Value == "point" && isa(roi, "images.roi.Point") && ~isequal(roi.Position, [x y])
                roi.Position = [x y];
            end
            % Shift while rotating an ROI turns it in 45° steps (feedback 2026-12-22)
            if isa(event, "event.EventData") && isprop(event, "CurrentRotationAngle") && ...
                    isprop(roi, "RotationAngle") && event.CurrentRotationAngle ~= event.PreviousRotationAngle && ...
                    any(string(ancestor(roi, "figure").CurrentModifier) == "shift")
                roi.RotationAngle = mod(45*round(roi.RotationAngle/45), 360);
            end
            
            % Update UI
            set_external_source(app, event,[app.RealROIFrameX, app.RealROIFrameY],{"Value"},{x;y})
            update_line_cursors(app)
            
            % Only update ROIs on other visible figures; update all when not in "changing" Event
            roi_struct = structfun(@(i) i, app.core.annotations.RealROI);
            roi_struct = roi_struct(arrayfun(@(i) ancestor(i,'figure').Visible, roi_struct) | is_static_event(app, event));
            
            % Sync existing properties of positions etc.
            for prop = ["Position" "Center" "SemiAxes" "RotationAngle"]
                if isprop(roi, prop)
                    set_external_source(app, event, roi_struct, prop, roi.(prop));
                end
            end

            configure_pattern_modes(app, app.RealROIShape.Value == "point" && ~app.RealROIInvert.Value)

            % Update images
            if app.core.SettingsApp.to_update_image(event)
                % generate a mask for displaying diffraction pattern
                switch app.RealROIShape.Value
                    case "full"
                        mask_real = true(app.core.dataset_parameters.n_frames);
                    
                    case 'point'
                        mask_real = false(app.core.dataset_parameters.n_frames);
                        mask_real(x, y) = true;
                    
                    case 'file'
                        mask_real = app.core.images.RealROIFile;
                    
                    otherwise
                        mask_real = createMask(app.core.annotations.RealROI.Real, app.core.image_displays.Real)';
                end

                % Convert to single/double
                mask_real = cast(mask_real,app.core.dataset_parameters.data_type);

                % Invert mask?
                if app.RealROIInvert.Value
                    mask_real = max(mask_real,[], "all") - mask_real;
                end

                % Store the mask for plotting/saving
                app.core.images.RealMask = mask_real;
                app.core.masks.real = mask_real;

                mode = string(app.diffraction_dropdown.Value);
                full = app.RealROIShape.Value == "full";
                roiMove = ismember(event.EventName, ["MovingROI" "ROIMoved"]);
                pattern = app.core.diffractionPattern(mask_real, mode, full, roiMove);
                app.core.images.Diffraction = reshape(pattern, app.core.dataset_parameters.n_pixels);

                plot_all_patterns(app, event, roiMove)
            end
            refresh_real_roi_numbers(app)       % the ROI's numbers in the row and the flap

            debug_toc(app, event, "", debug_time)
        end

        function configure_pattern_modes(app, singleFrame)
            % A point ROI (one frame): mean, max, min and std would only repeat the frame (or give
            % zeros), so the pattern shows the frame itself (sum) and the choice comes back with a
            % larger ROI, as in the Python version. Every mode stays in the list: a MATLAB drop-down
            % cannot grey out single items, and taking them out made them look missing.
            dropdown = app.diffraction_dropdown;
            allModes = {'sum', 'mean', 'max', 'min', 'std', 'sqrt', 'ln', 'log10'};
            frameOnly = {'mean', 'max', 'min', 'std'};
            if ~isequal(dropdown.Items, allModes)
                value = dropdown.Value;
                dropdown.Items = allModes;
                if ismember(value, allModes)
                    dropdown.Value = value;
                end
            end
            mode = dropdown.Value;
            wasPoint = isfield(app.core.tmp_variables, "pattern_before_point");
            if singleFrame && ~wasPoint
                app.core.tmp_variables.pattern_before_point = mode;
                if ismember(mode, frameOnly)
                    dropdown.Value = 'sum';
                end
            elseif ~singleFrame && wasPoint
                if strcmp(mode, 'sum')
                    dropdown.Value = app.core.tmp_variables.pattern_before_point;
                end
                app.core.tmp_variables = rmfield(app.core.tmp_variables, "pattern_before_point");
            end
        end

        function get_fields(app, tree_node, variable_struct)
            % Function to recursively get all fields on a TreeNode so the
            % user can view important internal variables and values
            %
            % Parameters:
            %    app (Quant4D)
            %    tree_node (TreeNode) : matlab.ui.container.TreeNode
            %    variable_struct (struct) : structure containing variables or parameters
            %
            % Returns:
            %    None

            if ~isstruct(variable_struct)
                return
            end
            
            fnames = fieldnames(variable_struct);

            for i_field = 1:numel(fnames)
                field_name = fnames{i_field};

                % struct arrays (e.g. sys_constants.gpu: empty with no GPU,
                % 1xN with several GPUs) - show the first element's layout
                if isempty(variable_struct)
                    item = [];
                else
                    item = variable_struct(1).(field_name);
                end

                % recursively interrogate struct
                if isa(item,'struct')
                    % only add uitreenode if it doesn't already exists
                    parent = findobj(tree_node,'Text',field_name,'Type','uitreenode');
                    if isempty(parent) || ~isvalid(parent)
                        parent = uitreenode(tree_node, "Text", field_name);
                    end
                    get_fields(app, parent, item)
                end

                % only add uitreenode if it doesn't already exists
                h = findobj(tree_node,'Text',field_name,'Type','uitreenode');
                if isempty(h) || ~isvalid(h)
                    uitreenode(tree_node, "Text", field_name);
                end
            end
        end

        function mode_preview_item(app, show)
            % Add (show = true) or remove the Import Preview item of the mode list: the app shows
            % it while previewing, but it is not a mode to pick (the Import window starts it)
            %
            % Parameters:
            %    app (Quant4D)
            %    show (logical)
            %
            % Returns:
            %    None

            items = string(app.Mode.Items);
            data = string(app.Mode.ItemsData);
            keep = data ~= "Preview";
            items = items(keep);
            data = data(keep);
            if show
                items = ["Import Preview" items];
                data = ["Preview" data];
            end
            value = app.Mode.Value;
            if ~show && value == "Preview"
                return                              % never take away the current value
            end
            app.Mode.Items = cellstr(items);
            app.Mode.ItemsData = cellstr(data);
            app.Mode.Value = value;
        end

        function [frame, err] = preview_frame(app, probe_position)
            % Function to import a single detector frame for previewing
            %
            % Parameters:
            %    app (Quant4D)
            %    probe_position ([int int]) : probe position to be previewed
            %
            % Returns:
            %    frame (array) : detector frame, cropped and binned as set by the user
            %    err (int) : fseek status for error handling

            % one probe position, cropped/binned like the import; see quant4d.readRaw
            pv = app.core.tmp_variables.Preview;
            err = 0;
            try
                frame = quant4d.readRaw(pv.file_path, [pv.n_pixels_total pv.n_frames_total], ...
                    Order = app.core.ImportApp.ImportAxisOrder.Value, DataType = pv.data_type, ...
                    ByteOrder = pv.byte_orer, Offset = pv.offset, Header = pv.header, Footer = pv.footer, ...
                    PixelStart = pv.pixels_start, NumPixels = pv.n_pixels, Binning = pv.pixels_binning, ...
                    FrameStart = probe_position, NumFrames = [1 1]);
            catch
                frame = [];
                err = -1;
            end
        end


        %% Sessions (.q4d.json, shared with Python Quant4D), undo/redo and window layouts
        function setup_session_menus(app)
            % File > Open Session, Save Session, Restore Autosaved Session; Edit > Undo, Redo;
            % Window > Layouts; the autosave (every 2 min) and undo (every 0.5 s) timers
            % All of these are in the App Designer layout (Quant4D.xml) and only connected here:
            % a menu added at run time goes to the end of its menu, and reordering menus at run
            % time leaves the window blank or menus empty
            m = struct();
            m.open = app.OpenSessionMenu;
            m.save = app.SaveSessionMenu;
            m.restore = app.RestoreAutosaveMenu;
            set(m.open, "Tag", "OpenSessionMenu", "MenuSelectedFcn", @(~,~) open_session(app))
            set(m.save, "Tag", "SaveSessionMenu", "MenuSelectedFcn", @(~,~) save_session(app))
            set(m.restore, "Tag", "RestoreAutosaveMenu", "MenuSelectedFcn", @(~,~) restore_autosave(app))
            app.FileMenu.MenuSelectedFcn = @(~,~) enable_session_menus(app);

            m.edit = app.EditMenu;
            m.undo = app.UndoMenu;
            m.redo = app.RedoMenu;
            set(m.edit, "Tag", "EditMenu")
            set(m.undo, "Tag", "UndoMenu", "MenuSelectedFcn", @(~,~) undo_step(app))
            set(m.redo, "Tag", "RedoMenu", "MenuSelectedFcn", @(~,~) redo_step(app))

            m.layouts = app.LayoutsMenu;
            m.layouts.Tag = "LayoutsMenu";
            app.session_menus = m;
            refresh_layouts_menu(app)
            enable_session_menus(app)

            if isempty(app.background_timers)
                app.background_timers = [ ...
                    timer("Name", "Quant4D autosave", "ExecutionMode", "fixedSpacing", "Period", 120, ...
                          "StartDelay", 120, "BusyMode", "drop", "TimerFcn", @(~,~) quant4d.internal.callIfValid(app, @autosave_session)), ...
                    timer("Name", "Quant4D undo", "ExecutionMode", "fixedSpacing", "Period", 0.5, ...
                          "StartDelay", 1, "BusyMode", "drop", "TimerFcn", @(~,~) quant4d.internal.callIfValid(app, @record_undo))];
                start(app.background_timers)
            end
        end

        function enable_session_menus(app)
            m = app.session_menus;
            if ~isfield(m, "save")
                return
            end
            m.save.Enable = ~isempty(app.core.data);
            m.restore.Enable = isfile(autosave_path(app));
        end

        function path = save_session(app, path)
            % Save the analysis (capture_state) and where its dataset is to a .q4d.json file;
            % asks where when `path` is not given. Returns the path written ("" if none).
            arguments
                app
                path string = strings(0, 1)
            end
            if isempty(app.core.data)
                notification_dialog(app, "warn", "Import a dataset first: a session is the analysis of a dataset.", "No Dataset")
                path = "";
                return
            end
            if isempty(path)
                [folder, name] = fileparts(string(app.core.dataset_parameters.file_path));
                if ispref("Quant4D", "SessionFolder") && isfolder(getpref("Quant4D", "SessionFolder"))
                    folder = string(getpref("Quant4D", "SessionFolder"));
                end
                [file, folder] = uiputfile({'*.q4d.json', 'Quant4D session (*.q4d.json)'; '*.json', 'JSON'}, ...
                                           "Save Session", fullfile(folder, name + ".q4d.json"));
                if isequal(file, 0)
                    path = "";
                    return
                end
                path = string(fullfile(folder, file));
            end
            if ~endsWith(lower(path), ".json")
                path = path + ".q4d.json";
            end
            quant4d.internal.writeSessionFile(path, quant4d.internal.stateJson("encode", capture_state(app)));
            setpref("Quant4D", "SessionFolder", char(fileparts(path)));
            app.session_path = path;
        end

        function ok = open_session(app, path, opts)
            % Open a session file: apply it to the loaded dataset, or import the session's dataset
            % (opts.dataset instead, if given) with the session's import settings and apply it then.
            % A dataset that has moved is looked for beside the session file, then asked for
            % (unless opts.ask is false).
            arguments
                app
                path string = strings(0, 1)
                opts.dataset string = strings(0, 1)
                opts.ask (1,1) logical = true
            end
            ok = false;
            if isempty(path)
                folder = pwd;
                if ispref("Quant4D", "SessionFolder") && isfolder(getpref("Quant4D", "SessionFolder"))
                    folder = getpref("Quant4D", "SessionFolder");
                end
                [file, folder] = uigetfile({'*.q4d.json;*.json', 'Quant4D session (*.q4d.json)'}, "Open Session", folder);
                if isequal(file, 0)
                    return
                end
                path = string(fullfile(folder, file));
            end
            try
                state = quant4d.internal.stateJson("decode", fileread(path));
            catch problem
                notification_dialog(app, "warn", "The session could not be opened:" + newline + problem.message, "Open Session");
                return
            end
            setpref("Quant4D", "SessionFolder", char(fileparts(path)));
            ds = quant4d.internal.getfieldOr(state, "dataset", struct());
            if ~isstruct(ds)
                ds = struct();
            end
            target = string(quant4d.internal.getfieldOr(ds, "path", ""));
            if ~isempty(opts.dataset)
                target = opts.dataset;
            end
            if ~isempty(app.core.data) && same_file(string(app.core.dataset_parameters.file_path), target) && ...
                    quant4d.internal.sameDataset(target, ds)
                % the same file: applied now if imported the same way (size, parts, sub-image);
                % another import of it is imported again with the session's settings
                loaded = capture_dataset_state(app);
                if quant4d.internal.sameImport(loaded.import, quant4d.internal.getfieldOr(ds, "import", struct()))
                    ok = apply_session_now(app, state, path);
                    return
                end
            end
            target = quant4d.internal.findSessionDataset(path, target, opts.ask);
            if strlength(target) == 0
                notification_dialog(app, "warn", "The session's dataset was not found:" + newline + ...
                    string(quant4d.internal.getfieldOr(ds, "path", "(none recorded)")), "Open Session");
                return
            end

            % import it with the session's settings, then apply the session (import_finished)
            mock_UI_callbacks(app, app.ShowImportWindow)
            imp = app.core.ImportApp;
            state = imp.select_for_session(target, state);
            job = @(a) apply_session_now(a, state, path);
            jobs = {};
            if isfield(app.core.tmp_variables, "after_import")
                jobs = app.core.tmp_variables.after_import;
            end
            app.core.tmp_variables.after_import = [jobs, {job}];
            imp.import_callbacks(struct("Source", imp.ImportData, "EventName", "ButtonPushed"))
            if isfield(app.core.tmp_variables, "after_import")
                % the import did not run (e.g. settings the file cannot have): forget the job
                app.core.tmp_variables = rmfield(app.core.tmp_variables, "after_import");
                notification_dialog(app, "warn", "The session's dataset could not be imported with the " + ...
                    "session's settings; check them in the Import window.", "Open Session");
                return
            end
            ok = true;

            function tf = same_file(a, b)
                tf = strlength(a) > 0 && strlength(b) > 0 && isfile(a) && isfile(b);
                if tf
                    da = dir(a); db = dir(b);
                    tf = strcmp(fullfile(da.folder, da.name), fullfile(db.folder, db.name));
                end
            end
        end

        function ok = apply_session_now(app, state, path)
            ok = false;
            try
                apply_state(app, state);
            catch problem
                notification_dialog(app, "warn", "The session does not fit the dataset:" + newline + problem.message, "Open Session");
                return
            end
            app.session_path = string(path);
            ok = true;
        end

        function path = autosave_path(~)
            % Quant4D_autosave.q4d.json in MATLAB's preferences folder
            path = string(fullfile(prefdir, "Quant4D_autosave.q4d.json"));
        end

        function saved = autosave_session(app)
            % Save the analysis to autosave_path if it changed since the last autosave
            saved = false;
            if ~isvalid(app) || isempty(app.core) || isempty(app.core.data)
                return
            end
            % busy (an import or a calculation under a progress dialog, whose redraws let the
            % timer run): the state may be half set up, so wait for the next tick
            busy = ~app.core.enabled || (isfield(app.core.tmp_variables, "progress_dialog") && ...
                isa(app.core.tmp_variables.progress_dialog, "handle") && isvalid(app.core.tmp_variables.progress_dialog));
            if busy
                return
            end
            try
                text = string(quant4d.internal.stateJson("encode", capture_state(app)));
                if isfield(app.core.tmp_variables, "autosaved") && app.core.tmp_variables.autosaved == text
                    return
                end
                quant4d.internal.writeSessionFile(autosave_path(app), text);
                app.core.tmp_variables.autosaved = text;
                saved = true;
            catch problem
                warning("Quant4D:autosave", "Autosave failed: %s", problem.message)
            end
        end

        function ok = restore_autosave(app)
            ok = false;
            if ~isfile(autosave_path(app))
                notification_dialog(app, "warn", "There is no autosaved session.", "Restore Autosaved Session");
                return
            end
            ok = open_session(app, autosave_path(app));
        end

        %% Undo / redo: snapshots of the calibration, detector, mask and ROI settings
        function pause_undo(app, value)
            % Record no undo steps (value = true) while the dataset and its settings are changed
            if isvalid(app) && ~isempty(app.core) && isvalid(app.core)
                app.core.tmp_variables.restoring_undo = value;
            end
        end

        function ids = axis_formulas(app, masks)
            % IDs of the Math masks in `masks` (capture_state) that need checking once the
            % diffraction axes are swapped
            ids = strings(1, 0);
            formulas = strings(1, 0);
            for k = 1:numel(masks)
                if string(masks{k}.type) == "Math"
                    ids(end+1) = string(masks{k}.id); %#ok<AGROW>
                    formulas(end+1) = string(masks{k}.formula); %#ok<AGROW>
                end
            end
            if ~isempty(ids) && isfield(app.core.masks, "Custom") && isstruct(app.core.masks.Custom)
                ids = quant4d.internal.axisFormulas(ids, formulas, app.core.masks.Custom);
            else
                ids = strings(1, 0);
            end
        end

        function added = record_undo(app)
            % Take a snapshot when the state has settled (the same at two checks in a row, so a
            % drag is one step); called by the undo timer. Returns true when a step was added.
            added = false;
            if ~isvalid(app) || isempty(app.core) || isempty(app.core.data) || ~app.core.enabled || ...
                    (isfield(app.core.tmp_variables, "restoring_undo") && app.core.tmp_variables.restoring_undo)
                return
            end
            try
                [text, dataset] = undo_snapshot(app);
            catch
                return
            end
            h = app.undo_history;
            if dataset ~= h.dataset
                h = struct("undo", {strings(0, 1)}, "redo", {strings(0, 1)}, "current", text, "pending", text, "dataset", dataset);
                app.undo_history = h;
                update_undo_menus(app)
                return
            end
            if text ~= h.pending
                h.pending = text;              % changed: wait until it stays put
                app.undo_history = h;
                return
            end
            if text ~= h.current
                h.undo(end+1, 1) = h.current;
                h.undo = h.undo(max(1, end-49):end);     % 50 steps
                h.redo = strings(0, 1);
                h.current = text;
                added = true;
            end
            app.undo_history = h;
            if added
                update_undo_menus(app)
            end
        end

        function ok = undo_step(app)
            ok = step(app, "undo");
        end

        function ok = redo_step(app)
            ok = step(app, "redo");
        end

        function update_undo_menus(app)
            m = app.session_menus;
            if ~isfield(m, "undo") || ~isvalid(m.undo)
                return
            end
            h = app.undo_history;
            m.undo.Enable = ~isempty(h.undo);
            m.redo.Enable = ~isempty(h.redo);
            what = "";
            if ~isempty(h.undo), what = quant4d.internal.changedSection(h.undo(end), h.current); end
            m.undo.Text = strtrim("Undo " + what);
            what = "";
            if ~isempty(h.redo), what = quant4d.internal.changedSection(h.current, h.redo(end)); end
            m.redo.Text = strtrim("Redo " + what) + " (Ctrl+Shift+Z)";
        end

        %% Window > Layouts (MATLAB preference "Quant4D"/"Layouts")
        function names = layout_names(~)
            layouts = quant4d.internal.loadLayouts();
            names = sort(string(fieldnames(layouts)));
            names = reshape(names, 1, []);
        end

        function save_layout(app, name)
            name = strtrim(string(name));
            if strlength(name) == 0 || name == "Default"
                error("Quant4D:layout", "A layout cannot be called ""%s""", name)
            end
            layouts = quant4d.internal.loadLayouts();
            key = matlab.lang.makeValidName(name);
            layouts.(key) = struct("name", name, "windows", capture_window_state(app));
            setpref("Quant4D", "Layouts", jsonencode(layouts));
            refresh_layouts_menu(app)
        end

        function ok = apply_layout(app, name)
            ok = false;
            name = string(name);
            if name == "Default"
                arrange_workspace(app)          % the arrangement made at startup
                ok = true;
                return
            end
            layouts = quant4d.internal.loadLayouts();
            key = matlab.lang.makeValidName(name);
            if ~isfield(layouts, key)
                return
            end
            wins = layouts.(key).windows;
            if isempty(app.core.data)
                % no dataset: move the windows but leave which are shown alone
                for f = string(fieldnames(wins))'
                    if isfield(wins.(f), "shown"), wins.(f) = rmfield(wins.(f), "shown"); end
                end
            end
            apply_window_state(app, wins)
            ok = true;
        end

        function delete_layout(app, name)
            layouts = quant4d.internal.loadLayouts();
            key = matlab.lang.makeValidName(string(name));
            if isfield(layouts, key)
                layouts = rmfield(layouts, key);
                setpref("Quant4D", "Layouts", jsonencode(layouts));
            end
            refresh_layouts_menu(app)
        end

        function refresh_layouts_menu(app)
            m = app.session_menus;
            if ~isfield(m, "layouts") || ~isvalid(m.layouts)
                return
            end
            delete(m.layouts.Children)
            uimenu(m.layouts, "Text", "Default", "MenuSelectedFcn", @(~,~) apply_layout(app, "Default"), ...
                "Tooltip", "The startup arrangement (Ctrl+Home; Cmd+Home on macOS)");
            layouts = quant4d.internal.loadLayouts();
            keys = string(fieldnames(layouts));
            names = strings(size(keys));
            for k = 1:numel(keys)
                names(k) = string(layouts.(keys(k)).name);
            end
            names = sort(names);
            for name = reshape(names, 1, [])
                uimenu(m.layouts, "Text", name, "MenuSelectedFcn", @(~,~) apply_layout(app, name));
            end
            uimenu(m.layouts, "Text", "Save Current Layout", "Separator", "on", ...
                "MenuSelectedFcn", @(~,~) ask_layout_name(app));
            if ~isempty(names)            % an empty submenu would be an entry that does nothing
                del = uimenu(m.layouts, "Text", "Delete Layout");
                for name = reshape(names, 1, [])
                    uimenu(del, "Text", name, "MenuSelectedFcn", @(~,~) delete_layout(app, name));
                end
            end
        end

        function [text, dataset] = undo_snapshot(app)
            state = capture_state(app, ["calibration" "mode" "annular" "virtual" "custom" "roi"]);
            ds = quant4d.internal.getfieldOr(state, "dataset", struct());
            dataset = string(jsonencode(struct("path", quant4d.internal.getfieldOr(ds, "path", ""), ...
                "size_bytes", quant4d.internal.getfieldOr(ds, "size_bytes", []), "mtime", quant4d.internal.getfieldOr(ds, "mtime", []), ...
                "detector", app.core.dataset_parameters.n_pixels, ...      % Swap Diffraction X/Y starts again
                "transposed", quant4d.internal.getfieldOr(app.core.dataset_parameters, "transposed", false))));
            state = rmfield(state, intersect(fieldnames(state), {'dataset', 'app_version'}));
            % the bandpass limits count cycles per scan width, which Swap Real X/Y changes
            state.dataset = struct("import", struct("scan", reshape(double(app.core.dataset_parameters.n_frames), 1, [])));
            text = string(quant4d.internal.stateJson("encode", state));
        end

        function ok = step(app, direction)
            record_undo(app);                    % a change not yet recorded is the step to undo
            record_undo(app);
            h = app.undo_history;
            from = h.(direction);
            ok = ~isempty(from);
            if ~ok
                return
            end
            other = setdiff(["undo" "redo"], direction);
            h.(other)(end+1, 1) = h.current;
            target = from(end);
            h.(direction) = from(1:end-1);
            app.undo_history = h;
            app.core.tmp_variables.restoring_undo = true;
            cleanup = onCleanup(@() set_restoring(app, false));
            apply_state(app, quant4d.internal.stateJson("decode", target), ...
                        ["calibration" "mode" "annular" "virtual" "custom" "roi"]);
            clear cleanup
            try
                settled = undo_snapshot(app);    % as the app has it now (rounding may differ slightly)
            catch
                settled = target;
            end
            app.undo_history.current = settled;
            app.undo_history.pending = settled;
            update_undo_menus(app)

            function set_restoring(app, value)
                if isvalid(app)
                    app.core.tmp_variables.restoring_undo = value;
                end
            end
        end

        function ask_layout_name(app)
            answer = inputdlg("Name of this layout:", "Save Layout");
            if isempty(answer) || strlength(strtrim(string(answer{1}))) == 0
                return
            end
            try
                save_layout(app, answer{1})
            catch problem
                notification_dialog(app, "warn", problem.message, "Save Layout");
            end
        end

        %% File > Open Recent, Help > Keyboard Shortcuts and the calibrated cursor readout
        function setup_extra_menus(app)
            % Connect File > Open Recent and Help > Keyboard Shortcuts (both in Quant4D.xml)
            app.recent_menu = app.OpenRecentMenu;
            app.recent_menu.Tag = "OpenRecentMenu";
            refresh_recent_menu(app)
            app.shortcuts_menu = app.KeyboardShortcutsMenu;
            set(app.shortcuts_menu, "Tag", "KeyboardShortcutsMenu", "MenuSelectedFcn", @(~,~) show_shortcuts(app))
        end

        function refresh_recent_menu(app)
            % Rebuild File > Open Recent from the stored list (quant4d.internal.recentFiles)
            if isempty(app.recent_menu) || ~isvalid(app.recent_menu)
                return
            end
            delete(app.recent_menu.Children)
            entries = quant4d.internal.recentFiles("list");
            for k = 1:numel(entries)
                path = string(entries(k).path);
                [~, name, ext] = fileparts(path);
                uimenu(app.recent_menu, "Text", sprintf("%d  %s%s", k, name, ext), ...
                    "Tooltip", path, "UserData", path, "Enable", isfile(path), ...
                    "MenuSelectedFcn", @(~,~) open_recent(app, path));
            end
            if isempty(entries)
                uimenu(app.recent_menu, "Text", "(No recent files)", "Enable", "off");
            end
            uimenu(app.recent_menu, "Text", "Clear Recent", "Separator", "on", ...
                "Enable", ~isempty(entries), "Tag", "ClearRecentMenu", ...
                "MenuSelectedFcn", @(~,~) clear_recent(app));
        end

        function open_recent(app, path)
            % Open the Import window on a recent file; a file imported before (and unchanged)
            % gets its earlier import settings filled in
            path = string(path);
            if ~isfile(path)
                notification_dialog(app, "warn", "File: '" + path + "' is not found!", 'File Unfound!');
                refresh_recent_menu(app)
                return
            end
            mock_UI_callbacks(app, app.ShowImportWindow)
            imp = app.core.ImportApp;
            imp.ImportFilePath.Value = char(path);
            imp.import_select_file(struct("Source", imp.ImportFilePath, "Value", imp.ImportFilePath.Value, ...
                                          "EventName", "ValueChanged"))
        end

        function clear_recent(app)
            quant4d.internal.recentFiles("clear");
            refresh_recent_menu(app)
        end

        function import_finished(app)
            % A dataset was imported: add it to File > Open Recent and run the jobs waiting for it
            % (app.core.tmp_variables.after_import: function handles taking the app, e.g. a
            % session waiting for its dataset)
            try
                quant4d.internal.recentFiles("note", capture_dataset_state(app));
                refresh_recent_menu(app)
            catch problem
                warning("Quant4D:recentFiles", "Could not update the recent files: %s", problem.message)
            end
            if isfield(app.core.tmp_variables, "after_import")
                jobs = app.core.tmp_variables.after_import;
                app.core.tmp_variables = rmfield(app.core.tmp_variables, "after_import");
                for k = 1:numel(jobs)
                    jobs{k}(app);
                end
            end
        end

        function list = shortcut_list(app)
            % Every keyboard shortcut: the menu accelerators (read from the menus, so the list
            % follows them) and the keys handled by key listeners. A table with Key, Action, Where.
            if ismac
                ctrl = "Cmd+";
            else
                ctrl = "Ctrl+";
            end
            keys = strings(0, 1); actions = strings(0, 1); where = strings(0, 1);
            function add(key, action, place)
                keys(end+1, 1) = key; actions(end+1, 1) = action; where(end+1, 1) = place;
            end
            menus = findall(app.Quant4D_Fig, "Type", "uimenu");
            for m = reshape(menus, 1, [])
                if strlength(string(m.Accelerator))
                    path = string(m.Text);
                    p = m.Parent;
                    while isa(p, "matlab.ui.container.Menu")
                        path = string(p.Text) + " > " + path;
                        p = p.Parent;
                    end
                    add(ctrl + upper(string(m.Accelerator)), strrep(path, "&", ""), "Every window");
                end
            end
            add(ctrl + "Shift+O", "File > Swap Dataset", "Every window");
            add(ctrl + "Shift+S", "File > Save the images again (auto-save)", "Every window");
            add(ctrl + "Shift+1", "Window > Diffraction mask", "Every window");
            add(ctrl + "Shift+2", "Window > Real-space mask", "Every window");
            add(ctrl + "/", "Help > Keyboard Shortcuts (this list)", "Every window");
            add(ctrl + "Shift+Z", "Edit > Redo", "Every window");
            add("F1", "Help > Quant4D Help", "Every window");
            add("F5", "Update the images (Refresh)", "Every window");
            add(ctrl + "F", "FFT of Region", "Image windows");
            add(ctrl + "L", "Line Profile", "Image windows");
            add(ctrl + "M", "Measure", "Image windows");
            add(ctrl + "Home", "Window > Layouts > Default", "Every window");
            add("Delete", "Remove the selected annotation; a real-space selection returns to Full Image", "Image windows");
            add("Delete", "Remove the selected mask (detector table focused)", "Custom Detectors");
            add(ctrl + "+ / " + ctrl + "=", "Zoom in", "Image windows");
            add(ctrl + "- / " + ctrl + "_", "Zoom out", "Image windows");
            add("Home", "Show the whole image", "Image windows");
            add("+ / -", "Line profile averaging width", "Line profile");
            add("Home", "Show the whole profile or FFT", "Line profile and FFT windows");
            add("Escape", "Close the analysis window", "Analysis windows");
            add("Delete", "Close the analysis window and remove its line or rectangle", "Analysis windows");
            list = table(keys, actions, where, 'VariableNames', {'Key', 'Action', 'Where'});
            list = unique(list, "rows", "stable");
        end

        function show_shortcuts(app)
            % Help > Keyboard Shortcuts: a searchable list of every shortcut
            if ~isempty(app.shortcuts_window) && isvalid(app.shortcuts_window)
                figure(app.shortcuts_window)
                return
            end
            list = shortcut_list(app);
            fig = uifigure("Name", "Keyboard Shortcuts", "Position", [200 200 560 440], ...
                           "Tag", "KeyboardShortcuts");
            try quant4d.figureTheme(fig); catch; end
            grid = uigridlayout(fig, [2 1], "RowHeight", {22, '1x'});
            search = uieditfield(grid, "Placeholder", "Search shortcuts", "Tag", "ShortcutSearch");
            tbl = uitable(grid, "Data", list, "ColumnWidth", {130, 'auto', 120}, ...
                          "RowName", {}, "Tag", "ShortcutTable");
            search.ValueChangingFcn = @(~, event) filter(event.Value);
            search.ValueChangedFcn = @(source, ~) filter(source.Value);
            fig.WindowKeyPressFcn = @(~, event) close_on_escape(event);
            app.shortcuts_window = fig;

            function filter(text)
                text = lower(strtrim(string(text)));
                if strlength(text) == 0
                    tbl.Data = list;
                    return
                end
                keep = contains(lower(list.Key), text) | contains(lower(list.Action), text) | ...
                       contains(lower(list.Where), text);
                tbl.Data = list(keep, :);
            end
            function close_on_escape(event)
                control = any(ismember(string(event.Modifier), ["control" "command"]));
                if string(event.Key) == "escape" || (control && string(event.Key) == "w")
                    delete(fig)         % Esc, or Ctrl+W as the other tool windows (2026-12-22)
                end
            end
        end

        function text = calibrated_text(app, id, x, y)
            % Where image pixel (x, y) of window `id` is in physical units, as Python Quant4D's
            % cursor readout (callbacks/readout.py): "" when that space is not calibrated.
            %   diffraction: k=(kx, ky) mrad  |k|=... mrad  phi=...deg  d=... A (from the voltage)
            %   real space : r=(x, y) unit (the scan position)
            text = "";
            id = string(id);
            if isempty(app.core.dataset_parameters) || ~isfield(app.core.image_axes, id)
                return
            end
            space = app.core.image_axes.(id).UserData.space;
            if ~ismember(space, ["Diffraction" "Real"])
                return
            end
            [per_pixel, units] = space_scale(app, space);
            if isempty(per_pixel) || units == "px"
                return
            end
            g = @(v) sprintf("%.4g", v);
            if space == "Diffraction"
                kx = (double(x) - app.TransBeamX.Value) * per_pixel;
                ky = (double(y) - app.TransBeamY.Value) * per_pixel;
                k = hypot(kx, ky);
                text = "k=(" + g(kx) + ", " + g(ky) + ") mrad  |k|=" + g(k) + " mrad  φ=" + ...
                       sprintf("%.1f", atan2d(ky, kx)) + "°";
                kV = quant4d.internal.getfieldOr(app.core.dataset_parameters, "kV", 0);
                if k > 0 && ~isempty(kV) && kV > 0
                    d = quant4d.electronWavelength(double(kV)) / (k * 1e-3);    % small angles: d = λ/θ
                    text = text + "  d=" + g(d) + " Å";
                end
            else
                [~, unitText] = quant4d.scanUnits(units);
                text = "r=(" + g((double(x) - 1) * per_pixel) + ", " + g((double(y) - 1) * per_pixel) + ") " + unitText;
            end
        end

        %% Analysis state: capture and apply the whole analysis (sessions, undo, layouts, batch)
        function [centre, radius] = find_beam(app)
            % The transmitted beam in the current diffraction pattern, without asking (batch runs):
            % the circle imfindcircles finds nearest the pattern's centre, as auto_align takes.
            % centre is 1-based [x y]; both are [] when no circle is found.
            centre = [];
            radius = [];
            try
                image = app.core.images.Diffraction * (-1)^app.core.SettingsApp.DispColorMapInvert.Value;
                range = [1 round(max(app.core.dataset_parameters.n_pixels)/2)];
                state = warning("off");
                restore = onCleanup(@() warning(state));
                [c, r] = imfindcircles(image, range);
                if isempty(c)
                    [c, r] = imfindcircles(imgaussfilt(image, 5), range);
                end
            catch
                return
            end
            if isempty(c)
                return
            end
            c = fliplr(c);
            [~, k] = min(sqrt(sum((c - app.core.common_parameters.diffraction_center).^2, 2)));
            centre = c(k, :);
            radius = r(k);
        end

        function log = run_batch(app, state, files, out, opts)
            % Run analysis `state` (see capture_state) over `files`, into folder `out`; see
            % quant4d.batch for the options and the files written. Returns the log table.
            arguments
                app
                state (1,1) struct
                files string
                out (1,1) string
                opts.Images string = strings(1, 0)
                opts.Formats string = "tif"
                opts.RefindBeam (1,1) logical = true
                opts.OnError (1,1) string {mustBeMember(opts.OnError, ["skip" "stop"])} = "skip"
                opts.Progress = []
                opts.Hide (1,1) logical = false
                opts.Session string = strings(1, 0)        % the session's file: not written over
            end
            formats = replace(lower(erase(opts.Formats, ".")), "tiff", "tif");
            if isempty(formats) || ~all(ismember(formats, ["tif" "png"]))
                error("Quant4D:batch", "Formats must be ""tif"" and/or ""png""");
            end
            if ~isfolder(out)
                mkdir(out);
            end
            files = reshape(files, 1, []);
            stems = quant4d.internal.batchNames(files, out, [files, reshape(opts.Session, 1, [])]);
            columns = ["file" "status" "seconds" "beam_x" "beam_y" "outputs" "message"];
            rows = strings(0, numel(columns));
            quiet = app.quiet_dialogs;
            app.quiet_dialogs = true;
            restore = onCleanup(@() set_quiet(app, quiet));
            for i = 1:numel(files)
                if ~isempty(opts.Progress) && isequal(opts.Progress(i - 1, numel(files), files(i)), false)
                    break
                end
                app.dialog_messages = strings(0, 1);
                row = [files(i) "" "" "" "" "" ""];
                started = tic;
                try
                    [outputs, beam] = batch_one(app, state, files(i), fullfile(out, stems(i)), opts.Images, formats, opts.RefindBeam, opts.Hide);
                    row(2) = "ok";
                    row(4:5) = compose("%.3f", beam);
                    row(6) = strjoin(outputs, ";");
                catch problem
                    row(2) = "error";
                    app.dialog_messages = [string(problem.message); app.dialog_messages];
                end
                row(3) = compose("%.2f", toc(started));
                row(7) = strjoin(unique(app.dialog_messages(strlength(app.dialog_messages) > 0), "stable"), " | ");
                rows(end+1, :) = row; %#ok<AGROW>
                if row(2) == "error" && opts.OnError == "stop"
                    break
                end
            end
            quant4d.internal.writeBatchLog(fullfile(out, "batch_log.csv"), columns, rows);
            log = array2table(rows, "VariableNames", columns);
            if ~isempty(opts.Progress)
                opts.Progress(numel(files), numel(files), "");
            end

            function set_quiet(app, value)
                if isvalid(app)
                    app.quiet_dialogs = value;
                end
            end
        end

        function [outputs, beam] = batch_one(app, state, file, target, images, formats, refind, hide)
            % One file of run_batch: import, find the beam, apply, save (as <target>_<image>.tif, ...)
            if ~isfile(file)
                error("Quant4D:batch", "file not found");
            end
            % import with the session's settings, as open_session does
            mock_UI_callbacks(app, app.ShowImportWindow)
            imp = app.core.ImportApp;
            state = imp.select_for_session(file, state);
            jobs = {};
            if isfield(app.core.tmp_variables, "after_import")
                jobs = app.core.tmp_variables.after_import;
            end
            app.core.tmp_variables.after_import = [jobs, {@(a) a.mark_batch_import()}];
            app.core.tmp_variables.batch_imported = false;
            imp.import_callbacks(struct("Source", imp.ImportData, "EventName", "ButtonPushed"))
            if isfield(app.core.tmp_variables, "after_import")
                app.core.tmp_variables = rmfield(app.core.tmp_variables, "after_import");
            end
            if ~app.core.tmp_variables.batch_imported || isempty(app.core.data)
                error("Quant4D:batch", "the import did not finish (check the session's import settings against this file)");
            end
            orient_dataset(app, state)          % before the beam is looked for
            if hide
                hide_windows(app)
            end

            % the beam where it is in this file; the detectors keep their place relative to it
            use = state;
            if refind && isfield(state, "calibration") && isfield(state.calibration, "beam_centre_px")
                centre = find_beam(app);
                if isempty(centre)
                    app.dialog_messages(end+1, 1) = "beam not found: the session's beam centre was used";
                else
                    found = centre - 1;                          % the JSON's 0-based pixels
                    use = quant4d.internal.rescaleState(state, quant4d.internal.getfieldOr(state.calibration, "mrad_per_px", 0), found);
                    use.calibration.beam_centre_px = found;
                end
            end
            apply_state(app, use);
            drawnow

            % the images: those asked for (Python names accepted), or every computed one of the mode
            if isempty(images)
                ids = string(app.core.ExportApp.SaveImageList.ItemsData);
            else
                ids = reshape(string(images), 1, []);
            end
            ids = ids(arrayfun(@(i) isfield(app.core.images, i) && ~isempty(app.core.images.(i)), ids));
            if isempty(ids)
                error("Quant4D:batch", "no images were computed");
            end
            exporter = app.core.ExportApp;
            text = exporter.state_text();
            outputs = strings(1, 0);
            for id = ids
                base = target + "_" + id;
                if ismember("tif", formats)
                    t = Tiff(char(base + ".tif"), "w");
                    im = single(app.core.images.(id).');
                    tags = struct("ImageLength", size(im, 1), "ImageWidth", size(im, 2), ...
                        "Photometric", Tiff.Photometric.MinIsBlack, "BitsPerSample", 32, "SamplesPerPixel", 1, ...
                        "SampleFormat", Tiff.SampleFormat.IEEEFP, "PlanarConfiguration", Tiff.PlanarConfiguration.Chunky, ...
                        "Compression", Tiff.Compression.None);
                    if strlength(text) > 0
                        tags.ImageDescription = char(text);
                    end
                    t.setTag(tags);
                    t.write(im);
                    t.close();
                    outputs(end+1) = base + ".tif"; %#ok<AGROW>
                end
                if ismember("png", formats)
                    meta = exporter.png_metadata(id, text);
                    imwrite(exporter.displayed_rgb(id), char(base + ".png"), meta{:});
                    outputs(end+1) = base + ".png"; %#ok<AGROW>
                end
            end
            session = target + ".q4d.json";
            quant4d.internal.writeSessionFile(session, quant4d.internal.stateJson("encode", capture_state(app)));
            outputs(end+1) = session;
            outputs = arrayfun(@(p) string(regexprep(char(p), '^.*[\\/]', '')), outputs);
            beam = [app.TransBeamX.Value app.TransBeamY.Value] - 1;
        end

        function mark_batch_import(app)
            % import_finished job of a batch run: the file was imported
            app.core.tmp_variables.batch_imported = true;
        end

        function hide_windows(app)
            % A batch run that made its own app: keep its windows off the screen
            figs = struct2cell(app.core.figures);
            figs = [{app.Quant4D_Fig}; figs(:)];
            for k = 1:numel(figs)
                if isgraphics(figs{k})
                    figs{k}.Visible = "off";
                end
            end
        end

        function v = app_version(~)
            % The installed Quant4D version ("development version" when run from the source)
            v = "development version";
            try
                info = matlab.addons.installedAddons;
                k = find(info.Name == "Quant4D", 1);
                if ~isempty(k)
                    v = string(info.Version(k));
                end
            catch
            end
        end

        function state = capture_state(app, sections)
            % The app's analysis state as a struct, in the JSON schema shared with Python Quant4D
            % (callbacks/state.py): positions are 0-based pixels and frames, names are Python's
            % (quant4d.internal.stateNames).
            %
            % Parameters:
            %    app (Quant4D)
            %    sections (string) : the sections to read; all by default ("calibration" "mode"
            %        "annular" "virtual" "custom" "roi" "display" "windows")
            %
            % Returns:
            %    state (struct) : schema_version, app, dataset and the sections asked for
            arguments
                app
                sections (1,:) string = ["calibration" "mode" "annular" "virtual" "custom" "roi" "display" "windows"]
            end
            state = struct("schema_version", 1, "app", "Quant4D (MATLAB)", "app_version", app_version(app));
            if isempty(app.core.dataset_parameters) || isempty(app.core.data)
                return
            end
            state.dataset = capture_dataset_state(app);
            for name = sections
                switch name
                    case "calibration"
                        d = app.core.dataset_parameters;
                        bandpass = [];
                        if isfield(app.core.common_parameters, "bandpass")
                            bandpass = app.core.common_parameters.bandpass;
                        end
                        state.calibration = struct( ...
                            "beam_centre_px", [app.TransBeamX.Value app.TransBeamY.Value] - 1, ...
                            "beam_radius_px", app.TransBeamR.Value, ...
                            "convergence_mrad", app.Alpha.Value, "mrad_per_px", app.mradPx.Value, ...
                            "ring_step_mrad", app.AnnularStep.Value, "kV", quant4d.internal.getfieldOr(d, "kV", []), ...
                            "scan_step", quant4d.internal.getfieldOr(d, "scan_step", []), ...
                            "scan_units", quant4d.internal.getfieldOr(d, "scan_units", ""), ...
                            "bandpass", bandpass, "bandpass_units", "px");
                    case "mode"
                        state.mode = quant4d.internal.stateNames("mode", "toJson", string(app.Mode.Value));
                    case "annular"
                        r = app.AnnularRadiusRange.Value;
                        state.annular = struct("inner_px", r(1), "outer_px", r(2), ...
                            "ring_width_px", app.AnnularStep.Value/max(app.mradPx.Value, eps), ...
                            "segments", app.NSeg.Value, "rungs", app.NRung.Value, ...
                            "rotation_deg", app.DetectorRotationSlider.Value, ...
                            "scan_dir_deg", mod(app.ScanDirectionSlider.Value, 360), ...
                            "scan_y_flip", logical(app.FlipScanDirectionY.Value), ...
                            "scan_dir_unlocked", logical(app.ScanDirectionLock.Value), ...
                            "icom_background", string(app.icom_background.Value));
                    case "virtual"
                        c = app.core.common_parameters.virtual_aperture_center;
                        if ~isempty(c)
                            c = double(c) - 1;
                        end
                        state.virtual = struct("centre_px", c, "radius_px", app.VirtualApertureR.Value, ...
                            "symmetry", double(app.VirtualApertureSymmetry.Value), ...
                            "invert", logical(app.VirtualApertureInvert.Value), ...
                            "mirror", logical(app.VirtualApertureMirror.Value), ...
                            "mirror_angle_deg", app.VirtualApertureMirrorRotation.Value, ...
                            "rotation_step", double(app.VirtualApertureRotationStep.Value));
                    case "custom"
                        state.custom = capture_custom_state(app);
                    case "roi"
                        g = real_roi_geometry(app);
                        if ~isempty(g)
                            g.center = g.center - 1;
                            if isfield(g, "vertices")
                                g.vertices = g.vertices - 1;
                            end
                        end
                        fileMask = [];
                        if string(app.RealROIShape.Value) == "file" && isfield(app.core.images, "RealROIFile")
                            fileMask = app.core.images.RealROIFile;
                        end
                        state.roi = struct("shape", string(app.RealROIShape.Value), ...
                            "invert", logical(app.RealROIInvert.Value), "geometry", g, ...
                            "pattern", string(app.diffraction_dropdown.Value), "file_mask", fileMask);
                    case "display"
                        disp = struct();
                        for id = reshape(app.core.ui_groups.image_id, 1, [])
                            u = app.core.image_axes.(id).UserData;
                            entry = struct("cmap", quant4d.internal.getfieldOr(u, "colormap", "gray"), ...
                                "invert", logical(quant4d.internal.getfieldOr(u, "invert", false)), ...
                                "maskOpa", quant4d.internal.getfieldOr(u, "mask_opacity", 0), ...
                                "brightness", quant4d.internal.getfieldOr(u, "brightness", 50), ...
                                "contrast", quant4d.internal.getfieldOr(u, "contrast", 50), ...
                                "gamma", quant4d.internal.getfieldOr(u, "gamma", 1), ...
                                "vecField", double(quant4d.internal.getfieldOr(u, "vector_field", 0)));
                            color = quant4d.internal.getfieldOr(u, "vector_color", []);
                            if numel(color) == 3
                                entry.vecColor = sprintf("#%02x%02x%02x", round(255*color));
                            end
                            disp.(id) = entry;
                        end
                        state.display = disp;
                    case "windows"
                        state.windows = capture_window_state(app);
                end
            end
        end

        function apply_state(app, state, sections)
            % Set the app from an analysis state (see capture_state), then update the images.
            %
            % The dataset is not loaded here: the state is applied to the dataset that is open, which
            % must have the detector size the state was made for.  Custom masks are restored for
            % Circle, Polygon and Math types (other types are listed in a warning and skipped).
            %
            % Parameters:
            %    app (Quant4D)
            %    state (struct) : an analysis state (quant4d.internal.stateJson("decode", text))
            %    sections (string) : the sections to set; by default all the state has
            %
            % Raises:
            %    Quant4D:state : no dataset, another detector size, or an unknown mode
            arguments
                app
                state struct
                sections (1,:) string = ["calibration" "mode" "annular" "virtual" "custom" "roi" "display" "windows"]
            end
            if isempty(app.core.dataset_parameters) || isempty(app.core.data)
                error("Quant4D:state", "Import a dataset first")
            end
            state = quant4d.internal.migrateState(state);
            check_state_shape(app, state)
            sections = sections(arrayfun(@(s) isfield(state, s) && ~isempty(state.(s)), sections));
            geometry = ["calibration" "mode" "annular" "virtual" "custom" "roi"];
            if any(ismember(setdiff(geometry, "roi"), sections))
                orient_dataset(app, state)
            end

            if ismember("calibration", sections)
                c = state.calibration;
                quant4d.internal.setIf(app.Alpha, quant4d.internal.getfieldOr(c, "convergence_mrad", []))
                r = quant4d.internal.getfieldOr(c, "beam_radius_px", []);
                if ~isempty(r)
                    app.TransBeamR.Limits(2) = max(app.TransBeamR.Limits(2), r);
                    app.TransBeamR.Value = r;
                    app.TransBeamRSpinner.Value = r;
                end
                b = quant4d.internal.getfieldOr(c, "beam_centre_px", []);
                if numel(b) == 2
                    app.TransBeamX.Value = clip(b(1) + 1, app.TransBeamX.Limits(1), app.TransBeamX.Limits(2));
                    app.TransBeamY.Value = clip(b(2) + 1, app.TransBeamY.Limits(1), app.TransBeamY.Limits(2));
                end
                quant4d.internal.setIf(app.AnnularStep, quant4d.internal.getfieldOr(c, "ring_step_mrad", []))
                kV = quant4d.internal.getfieldOr(c, "kV", []);
                if ~isempty(kV)
                    app.core.dataset_parameters.kV = kV;
                end
                step = quant4d.internal.getfieldOr(c, "scan_step", []);
                units = quant4d.internal.getfieldOr(c, "scan_units", "");
                if ~isempty(step) && strlength(string(units)) > 0
                    app.core.dataset_parameters.scan_step = step;
                    app.core.dataset_parameters.scan_units = string(units);
                    app.core.dataset_parameters.scan_step_file = step/max(1, quant4d.internal.getfieldOr(app.core.dataset_parameters, "frames_sampling", 1));
                end
                band = quant4d.internal.getfieldOr(c, "bandpass", []);
                if numel(band) == 2
                    app.core.common_parameters.bandpass = quant4d.internal.bandpassFor(band, ...
                        quant4d.internal.getfieldOr(quant4d.internal.getfieldOr(state, "dataset", struct()), "import", struct()), ...
                        app.core.dataset_parameters.n_frames, app.core.dataset_parameters.scan_step, ...
                        app.core.dataset_parameters.scan_units, bandpass_max(app));
                end
                app.core.common_parameters.transmitted_beam_init = true;   % first-visit defaults must not replace the state's radii
                transmitted_beam_callbacks(app, struct("Source", app.TransBeamX, "EventName", "ValueChanged", "Value", app.TransBeamX.Value))
            end
            if ismember("annular", sections)
                a = state.annular;
                lim = app.AnnularRadiusRange.Limits;
                radii = sort(clip([quant4d.internal.getfieldOr(a, "inner_px", 0) quant4d.internal.getfieldOr(a, "outer_px", lim(2))], lim(1), lim(2)));
                if radii(2) >= app.core.common_parameters.max_radius
                    radii(2) = lim(2);                % the farthest pixel's radius: the whole pattern
                end
                app.AnnularRadiusRange.Value = radii;
                background = string(quant4d.internal.getfieldOr(a, "icom_background", "plane"));
                if ~ismember(background, string(app.icom_background.ItemsData))
                    background = "plane";
                end
                app.icom_background.Value = char(background);
                quant4d.internal.setIf(app.NSeg, quant4d.internal.getfieldOr(a, "segments", []))
                quant4d.internal.setIf(app.NRung, quant4d.internal.getfieldOr(a, "rungs", []))
                quant4d.internal.setIf(app.DetectorRotationSlider, quant4d.internal.getfieldOr(a, "rotation_deg", []))
                quant4d.internal.setIf(app.DetectorRotationSpinner, quant4d.internal.getfieldOr(a, "rotation_deg", []))
                sd = quant4d.internal.getfieldOr(a, "scan_dir_deg", []);
                if ~isempty(sd)
                    sd = mod(sd, 360);
                    if sd > app.ScanDirectionSlider.Limits(2)       % a slider of -180..180
                        sd = sd - 360;
                    end
                    app.ScanDirectionSlider.Value = sd;
                    app.ScanDirectionSpinner.Value = sd;
                    app.scan_sign_label.Text = "";
                end
                app.FlipScanDirectionY.Value = logical(quant4d.internal.getfieldOr(a, "scan_y_flip", false));
                app.ScanDirectionLock.Value = logical(quant4d.internal.getfieldOr(a, "scan_dir_unlocked", app.ScanDirectionLock.Value));
                app.core.common_parameters.com_radius_init = true;            % CoM must not reset the inner radius
                if ~isempty(sd)
                    % a recorded scan direction: CoM must not auto-align it again (without one,
                    % AutoCurl still runs on the first CoM visit; feedback 2026-12-22)
                    app.core.common_parameters.scan_direction_initialized = true;
                end
            end
            if ismember("virtual", sections)
                v = state.virtual;
                c = quant4d.internal.getfieldOr(v, "centre_px", []);
                if numel(c) == 2
                    app.core.common_parameters.virtual_aperture_center = reshape(c, 1, 2) + 1;
                end
                quant4d.internal.setIf(app.VirtualApertureR, quant4d.internal.getfieldOr(v, "radius_px", []))
                sym = quant4d.internal.getfieldOr(v, "symmetry", []);
                if ~isempty(sym) && ismember(sym, app.VirtualApertureSymmetry.ItemsData)
                    app.VirtualApertureSymmetry.Value = sym;
                end
                app.VirtualApertureInvert.Value = logical(quant4d.internal.getfieldOr(v, "invert", false));
                app.VirtualApertureMirror.Value = logical(quant4d.internal.getfieldOr(v, "mirror", false));
                quant4d.internal.setIf(app.VirtualApertureMirrorRotation, quant4d.internal.getfieldOr(v, "mirror_angle_deg", []))
                quant4d.internal.setIf(app.VirtualApertureMirrorRotationSpinner, quant4d.internal.getfieldOr(v, "mirror_angle_deg", []))
                stepValue = quant4d.internal.getfieldOr(v, "rotation_step", []);
                if ~isempty(stepValue) && ismember(double(stepValue), app.VirtualApertureRotationStep.ItemsData)
                    app.VirtualApertureRotationStep.Value = double(stepValue);
                end
            end
            if ismember("mode", sections)
                mode = quant4d.internal.stateNames("mode", "fromJson", string(state.mode));
                if ~ismember(mode, string(app.Mode.ItemsData))
                    error("Quant4D:state", "Unknown detector mode %s", state.mode)
                end
                mock_UI_callbacks(app, app.Mode, mode)      % draws the mode from the values set above
            elseif any(ismember(["calibration" "annular" "virtual"], sections))
                mock_UI_callbacks(app, app.Mode)
            end
            if ismember("custom", sections)
                apply_custom_state(app, state.custom)
            end
            if ismember("roi", sections)
                apply_roi_state(app, state.roi)
            end
            if ismember("display", sections)
                apply_display_state(app, state.display)
            end
            if ismember("windows", sections)
                % which windows are shown, not where: positions belong to Window > Layouts (a
                % session may come from another screen, or from the Python version)
                apply_window_state(app, state.windows, false)
            end
            if any(ismember(geometry, sections))
                mock_UI_callbacks(app, app.UpdateImages)
            end
        end

        function orient_dataset(app, state)
            % Transpose the patterns, and the detectors in use, if `state` was saved with the
            % diffraction axes the other way round (Swap Diffraction X/Y on a square detector)
            imp = [];
            if isfield(state, "dataset") && isstruct(state.dataset) && isfield(state.dataset, "import")
                imp = state.dataset.import;
            end
            if ~isstruct(imp) || ~isfield(imp, "detector")
                return
            end
            d = app.core.dataset_parameters;
            if isequal(quant4d.internal.getfieldOr(imp, "transposed", false), true) == ...
                    quant4d.internal.getfieldOr(d, "transposed", false)
                return
            end
            if diff(d.n_pixels) ~= 0
                error("Quant4D:state", "The state's diffraction axes were swapped, which needs a square detector")
            end
            app.core.SettingsApp.swap_xy(struct("Source", app.SwapDiffractionXYMenu, "EventName", "MenuSelected"), false);
        end

        function set_real_roi_geometry(app, g)
            % Set the real-space ROI from numbers (1-based frames, as real_roi_geometry returns them),
            % then update as a drag would
            typ = string(app.RealROIShape.Value);
            if ~isfield(app.core.annotations, "RealROI") || ~isfield(app.core.annotations.RealROI, "Real") || isempty(g)
                return
            end
            roi = app.core.annotations.RealROI.Real;
            if isempty(roi) || ~isvalid(roi)
                return
            end
            s = real_roi_rotation_sign(app);
            switch typ
                case "point"
                    roi.Position = round(reshape(g.center, 1, 2));
                case "rectangle"
                    sz = max(reshape(g.size, 1, 2), 1e-3);
                    roi.Position = [reshape(g.center, 1, 2) - sz/2, sz];
                    roi.RotationAngle = mod(s*quant4d.internal.getfieldOr(g, "angle", 0), 360);
                case "ellipse"
                    roi.Center = reshape(g.center, 1, 2);
                    roi.SemiAxes = max(reshape(g.size, 1, 2), 2e-3)/2;
                    roi.RotationAngle = mod(s*quant4d.internal.getfieldOr(g, "angle", 0), 360);
                case "poly"
                    roi.Position = reshape(g.vertices, [], 2);
                otherwise
                    return
            end
            move_real_ROI(app, roi, struct("Source", roi, "EventName", "ROIMoved"))
            refresh_real_roi_numbers(app)
        end

        function ds = capture_dataset_state(app)
            % Where the dataset came from and how it was imported
            d = app.core.dataset_parameters;
            path = string(quant4d.internal.getfieldOr(d, "file_path", ""));
            info = dir(path);
            sizeBytes = []; mtime = [];
            if isscalar(info)
                sizeBytes = info.bytes;
                mtime = posixtime(datetime(info.datenum, "ConvertFrom", "datenum", "TimeZone", "local"));
            end
            pixels = reshape(double(quant4d.internal.getfieldOr(d, "n_pixels_total", [0 0])), 1, []);
            frames = reshape(double(quant4d.internal.getfieldOr(d, "n_frames_total", [0 0])), 1, []);
            pxStart = reshape(double(quant4d.internal.getfieldOr(d, "pixels_start", [1 1])), 1, []) - 1;
            frStart = reshape(double(quant4d.internal.getfieldOr(d, "frames_start", [1 1])), 1, []) - 1;
            nPx = reshape(double(quant4d.internal.getfieldOr(d, "n_pixels", pixels)), 1, []);
            nFr = reshape(double(quant4d.internal.getfieldOr(d, "n_frames", frames)), 1, []);
            transposed = quant4d.internal.getfieldOr(d, "transposed", false);
            if transposed
                % as in the file: transposed again after an import (orient_dataset)
                pixels = fliplr(pixels);
                pxStart = fliplr(pxStart);
            end
            binning = double(quant4d.internal.getfieldOr(d, "pixels_binning", 1));
            sampling = double(quant4d.internal.getfieldOr(d, "frames_sampling", 1));
            detectorPart = [];
            if any(pxStart ~= 0) || ~isequal(nPx, pixels) || binning ~= 1
                detectorPart = struct("start", pxStart, "size", nPx, "binning", binning);
            end
            scanPart = [];
            if any(frStart ~= 0) || ~isequal(nFr, frames) || sampling ~= 1
                scanPart = struct("start", frStart, "size", nFr, "sampling", sampling);
            end
            axisOrder = "kr";
            if ~isempty(app.core.ImportApp) && isvalid(app.core.ImportApp)
                axisOrder = string(app.core.ImportApp.ImportAxisOrder.Value);   % (not kept in dataset_parameters)
            end
            imp = struct("axis_order", axisOrder, ...
                "byte_order", string(quant4d.internal.getfieldOr(d, "byte_orer", "l")), ...
                "data_type", quant4d.internal.stateNames("dtype", "toJson", string(quant4d.internal.getfieldOr(d, "file_data_type", "single"))), ...
                "offset", quant4d.internal.getfieldOr(d, "offset", 0), "frame_header", quant4d.internal.getfieldOr(d, "header", 0), ...
                "frame_footer", quant4d.internal.getfieldOr(d, "footer", 0), "detector", pixels, "scan", frames, ...
                "sub_image", string(quant4d.internal.getfieldOr(d, "subimage", "")), ...
                "memory", string(quant4d.internal.getfieldOr(d, "memory_type", "Physical Memory")), ...
                "kV", quant4d.internal.getfieldOr(d, "kV", []), "scan_step", quant4d.internal.getfieldOr(d, "scan_step_file", 1), ...
                "scan_units", string(quant4d.internal.getfieldOr(d, "scan_units", "pixels")), ...
                "detector_part", detectorPart, "scan_part", scanPart);
            if transposed
                imp.transposed = true;
            end
            ds = struct("path", path, "size_bytes", sizeBytes, "mtime", mtime, "import", imp);
        end

        function c = capture_custom_state(app)
            % The custom masks: the table's settings, the geometry, the centre axis and the Math
            % formula of every mask (a File mask's image is kept as file_mask)
            masks = {};
            data = app.CustomDetectorTable.Data;
            for k = 1:height(data)
                id = string(data.ID(k));
                entry = struct("id", id, "type", string(data.Type(k)), "label", string(data.Label(k)), ...
                    "color", [1 0 0], "enabled", logical(data.Enable(k)), "shown", logical(data.Show(k)), ...
                    "weight", double(data.Weight(k)), "mirrored", false, "inverted", false, ...
                    "intra", "Union", "formula", "1", "p1", [], "p2", [], "r1", [], "r2", [], ...
                    "vertices", [], "file_mask", [], "axis", [], "axisFree", false);
                if isfield(app.core.annotations, "Custom") && isfield(app.core.annotations.Custom, id)
                    roi = app.core.annotations.Custom.(id);
                    u = roi{1}.UserData;
                    entry.color = reshape(double(quant4d.internal.getfieldOr(u, "Color", [1 0 0])), 1, 3);
                    entry.mirrored = logical(quant4d.internal.getfieldOr(u, "Mirrored", false));
                    entry.inverted = logical(quant4d.internal.getfieldOr(u, "Inverted", false));
                    entry.intra = string(quant4d.internal.getfieldOr(u, "IntraMask", "Union"));
                    entry.axisFree = logical(quant4d.internal.getfieldOr(u, "AxisFree", false));
                    if isfield(u, "Math")
                        entry.formula = string(u.Math);
                    end
                    if isfield(u, "Axis") && numel(u.Axis) == 2
                        entry.axis = reshape(double(u.Axis), 1, 2) - 1;
                    end
                    % positions 0-based, as the Python version's (x, y) handles
                    switch entry.type
                        case "Circle"
                            entry.p1 = roi{1}.Center - 1;
                            entry.r1 = roi{1}.Radius;
                        case {"Grid", "GridNoCenter"}
                            entry.p1 = roi{1}.Center - 1;
                            entry.p2 = roi{2}.Center - 1;
                            entry.r1 = roi{1}.Radius;
                        case "Bandpass"
                            entry.p1 = roi{1}.Center - 1;
                            entry.r1 = roi{1}.Radius;
                            entry.r2 = roi{2}.Radius;
                        case "Wedge"
                            entry.p1 = roi{1}.Position - 1;
                            entry.p2 = roi{2}.Position - 1;
                        case "Polygon"
                            entry.vertices = roi{1}.Position - 1;
                    end
                end
                if entry.type == "File" && isfield(app.core.masks, "CustomFile") && isfield(app.core.masks.CustomFile, id)
                    entry.file_mask = double(app.core.masks.CustomFile.(id));
                end
                masks{end+1} = entry; %#ok<AGROW>
            end
            c = struct("combine", string(app.CustomDetectorInterMask.Value), "masks", {masks});
        end

        function apply_custom_state(app, c)
            % Restore custom masks: every mask is created as the user would ("New ..."), its
            % table settings, colour and geometry are set, then it is redrawn from them, as when Mirror is
            % pressed. A File mask needs its file, so it is left out and a warning lists it, unless
            % its image is given as loaded_mask (Swap Diffraction X/Y).
            if ~isstruct(c)
                return
            end
            if string(app.Mode.Value) ~= "Custom"
                return
            end
            % remove the masks there are now
            while height(app.CustomDetectorTable.Data) > 0
                app.CustomDetectorTable.Selection = 1;
                custom_detector_callbacks(app, struct("Source", app.CustomDetectorDeleteMask, "EventName", "ButtonPushed"))
            end
            if isfield(c, "combine") && ismember(string(c.combine), string(app.CustomDetectorInterMask.Items))
                app.CustomDetectorInterMask.Value = char(c.combine);
            end
            masks = c.masks;
            if isstruct(masks)
                masks = num2cell(masks);
            end
            buttons = struct("Circle", app.CustomDetectorNewCircle, "Grid", app.CustomDetectorNewGrid, ...
                "GridNoCenter", app.CustomDetectorNewGridNoCenter, "Bandpass", app.CustomDetectorNewBandpass, ...
                "Wedge", app.CustomDetectorNewWedge, "Polygon", app.CustomDetectorNewPolygon, ...
                "Math", app.CustomDetectorNewMath, "File", app.CustomDetectorNewFromFile);
            field = @(m, name, default) quant4d.internal.getfieldOr(m, name, default);
            skipped = strings(0);
            for k = 1:numel(masks)
                m = masks{k};
                typ = string(m.type);
                if ~isfield(buttons, typ) || (typ == "File" && isempty(field(m, "loaded_mask", [])))
                    skipped(end+1) = string(m.id) + " (" + typ + ")"; %#ok<AGROW>
                    continue
                end
                % positions in the file are 0-based (Python's); the ROIs are 1-based
                p1 = point(field(m, "p1", []));
                p2 = point(field(m, "p2", []));
                r1 = double(field(m, "r1", []));
                r2 = double(field(m, "r2", []));
                vertices = double(field(m, "vertices", []));
                if typ == "Polygon"
                    if size(vertices, 2) ~= 2 || size(vertices, 1) < 3
                        skipped(end+1) = string(m.id) + " (Polygon: no vertices)"; %#ok<AGROW>
                        continue
                    end
                    app.core.tmp_variables.next_polygon = vertices + 1;   % drawn there, not by mouse
                end
                if typ == "File"
                    app.core.tmp_variables.next_file_mask = m.loaded_mask;  % used there, not a file
                end
                if typ == "Math"
                    app.core.SettingsApp.MathFormula.Value = char(string(field(m, "formula", "1")));
                end
                % the saved ID (Math formulas name masks by ID): "New" takes the ID after
                % last_custom_id, so that is set to the one before
                before = id_before(string(m.id));
                if strlength(before)
                    app.core.tmp_variables.last_custom_id = before;
                end
                custom_detector_callbacks(app, struct("Source", buttons.(typ), "EventName", "ButtonPushed"))
                row = height(app.CustomDetectorTable.Data);
                app.CustomDetectorTable.Data.Label(row) = string(field(m, "label", m.id));
                app.CustomDetectorTable.Data.Enable(row) = logical(field(m, "enabled", true));
                app.CustomDetectorTable.Data.Show(row) = logical(field(m, "shown", true));
                app.CustomDetectorTable.Data.Weight(row) = double(field(m, "weight", 1));
                id = string(app.CustomDetectorTable.Data.ID(row));
                roi = app.core.annotations.Custom.(id);
                switch typ
                    case "Circle"
                        set_circle(roi{1}, p1, r1)
                    case {"Grid", "GridNoCenter"}
                        set_circle(roi{1}, p1, r1)
                        set_circle(roi{2}, p2, r1)
                    case "Bandpass"
                        set_circle(roi{1}, p1, r1)
                        set_circle(roi{2}, p1, r2)
                    case "Wedge"
                        if ~isempty(p1), roi{1}.Position = p1; end
                        if ~isempty(p2), roi{2}.Position = p2; end
                    case "Math"
                        roi{1}.UserData.Math = string(field(m, "formula", "1"));
                end
                ax = point(field(m, "axis", []));
                if ~isempty(ax) && typ ~= "Bandpass"
                    roi{1}.UserData.Axis = ax;
                end
                % the saved colour: on every part of the mask (the redraw below takes it from
                % UserData) and on its label in the table
                color = double(field(m, "color", []));
                if numel(color) == 3 && all(isfinite(color))
                    color = min(max(reshape(color, 1, 3), 0), 1);
                    roi{1}.UserData.Color = color;
                    cellfun(@(r) set(findobj(r, "-property", "Color"), "Color", color), roi);
                    dark = color.^2*[0.299; 0.587; 0.114] < 0.25;
                    addStyle(app.CustomDetectorTable, uistyle("BackgroundColor", color, ...
                        "FontColor", [0 0 0] + dark), "cell", [row 3])
                end
                app.core.annotations.Custom.(id) = roi;
                app.CustomDetectorTable.Selection = row;
                mock_UI_callbacks(app, app.CustomDetectorTable)

                % redraw from the geometry above with the mask's options, as pressing Mirror does
                if typ ~= "Math"
                    intra = string(field(m, "intra", "Union"));
                    if ismember(intra, string(app.CustomDetectorIntraMask.Items))
                        app.CustomDetectorIntraMask.Value = char(intra);
                    end
                    app.CustomDetectorInvert.Value = logical(field(m, "inverted", false));
                    app.CustomDetectorMirror.Value = logical(field(m, "mirrored", false));
                    custom_detector_callbacks(app, struct("Source", app.CustomDetectorMirror, "EventName", "ValueChanged"))
                    if logical(field(m, "axisFree", false)) && ismember(typ, ["Circle" "Grid" "GridNoCenter" "Bandpass" "Wedge"])
                        app.CustomDetectorAxis.Value = true;
                        custom_detector_callbacks(app, struct("Source", app.CustomDetectorAxis, "EventName", "ValueChanged"))
                    end
                end
            end
            if isfield(app.core.tmp_variables, "next_polygon")
                app.core.tmp_variables = rmfield(app.core.tmp_variables, "next_polygon");
            end
            if ~isempty(skipped)
                warning("Quant4D:state", "Custom masks not restored: %s", strjoin(skipped, ", "))
            end

            function p = point(x)
                x = double(x);
                if numel(x) == 2 && all(isfinite(x))
                    p = reshape(x, 1, 2) + 1;
                else
                    p = [];
                end
            end

            function before = id_before(id)
                % "@" before "A", "Z" before "AA", ""  for an ID that is not one or two capitals
                before = "";
                if isempty(regexp(id, "^[A-Z]{1,2}$", "once"))
                    return
                end
                n = double(char(id)) - 64;
                seq = (numel(n) - 1)*n(1)*26 + n(end);          % A = 1, Z = 26, AA = 27
                if seq == 1
                    before = "@";
                else
                    k = seq - 2;                                % as "New" makes the ID after k
                    before = string(replace(char([floor(k/26), rem(k, 26) + 1] + 64), "@", ""));
                end
            end

            function set_circle(h, centre, radius)
                if ~isempty(centre)
                    h.Center = centre;
                end
                if isscalar(radius) && isfinite(radius) && radius > 0
                    h.Radius = radius;
                end
            end
        end

        function apply_roi_state(app, r)
            if ~isstruct(r)
                return
            end
            pattern = quant4d.internal.getfieldOr(r, "pattern", "");
            if strlength(string(pattern)) > 0 && ismember(string(pattern), string(app.diffraction_dropdown.Items))
                app.diffraction_dropdown.Value = char(pattern);
            end
            shape = string(quant4d.internal.getfieldOr(r, "shape", "full"));
            if shape == "file"
                mask = quant4d.internal.getfieldOr(r, "file_mask", []);
                if isempty(mask)
                    shape = "full";
                else
                    app.core.images.RealROIFile = double(mask);
                end
            end
            app.RealROIInvert.Value = logical(quant4d.internal.getfieldOr(r, "invert", false)) && shape ~= "full";
            if shape == "file"
                % the shape callback would ask for a file: draw from the mask kept above (and
                % allow Invert, as the shape callback does: feedback 2026-12-23)
                app.RealROIShape.Value = "file";
                app.RealROIInvert.Enable = true;
                change_icon_background(app, app.RealROIInvert)
                set([app.RealROIFrameLabel; app.RealXLabel; app.RealROIFrameX; app.RealYLabel; app.RealROIFrameY], ...
                    "Enable", false)
                draw_real_ROI(app, struct("Source", app.RealROIShape, "EventName", "ValueChanged"), "file");
                return
            end
            mock_UI_callbacks(app, app.RealROIShape, shape)     % draws a fresh ROI of that shape
            g = quant4d.internal.getfieldOr(r, "geometry", []);
            if isstruct(g)
                g.center = reshape(double(g.center), 1, []) + 1;
                if isfield(g, "vertices") && ~isempty(g.vertices)
                    g.vertices = double(g.vertices) + 1;
                end
                set_real_roi_geometry(app, g)
            end
        end

        function apply_display_state(app, disp)
            if ~isstruct(disp)
                return
            end
            names = fieldnames(disp);
            for k = 1:numel(names)
                id = string(names{k});
                if ~isfield(app.core.image_axes, id)
                    continue
                end
                e = disp.(names{k});
                ax = app.core.image_axes.(id);
                u = ax.UserData;
                u.colormap = char(quant4d.internal.getfieldOr(e, "cmap", quant4d.internal.getfieldOr(u, "colormap", "gray")));
                u.invert = logical(quant4d.internal.getfieldOr(e, "invert", false));
                u.mask_opacity = quant4d.internal.getfieldOr(e, "maskOpa", 0);
                u.brightness = quant4d.internal.getfieldOr(e, "brightness", 50);
                u.contrast = quant4d.internal.getfieldOr(e, "contrast", 50);
                u.gamma = quant4d.internal.getfieldOr(e, "gamma", 1);
                u.vector_field = logical(quant4d.internal.getfieldOr(e, "vecField", 0));
                hex = string(quant4d.internal.getfieldOr(e, "vecColor", ""));
                if strlength(hex) == 7
                    u.vector_color = double([hex2dec(extractBetween(hex, 2, 3)) hex2dec(extractBetween(hex, 4, 5)) ...
                                             hex2dec(extractBetween(hex, 6, 7))])/255;
                end
                ax.UserData = u;
                cm = quant4d.mplColormap(u.colormap);
                if u.invert
                    cm = flipud(cm);
                end
                colormap(ax, cm)
                if isfield(app.core.images, id) && ~isempty(app.core.images.(id))
                    app.core.SettingsApp.plot_image(struct("Source", app.UpdateImages, "EventName", "ButtonPushed"), id)
                end
            end
            mock_UI_callbacks(app, app.core.SettingsApp.DisplayImage)   % the Display tab shows the selected image's values
        end

        function w = capture_window_state(app)
            w = struct();
            figs = window_figures(app);
            names = fieldnames(figs);
            for k = 1:numel(names)
                f = figs.(names{k});
                w.(names{k}) = struct("shown", f.Visible == "on", "geometry", f.Position);
            end
        end

        function apply_window_state(app, wins, geometry)
            % Show or hide the windows as `wins` says, and (geometry true, a layout) move them
            arguments
                app
                wins
                geometry (1,1) logical = true
            end
            if ~isstruct(wins)
                return
            end
            figs = window_figures(app);
            names = fieldnames(wins);
            for k = 1:numel(names)
                if ~isfield(figs, names{k})
                    continue
                end
                e = wins.(names{k});
                f = figs.(names{k});
                g = quant4d.internal.getfieldOr(e, "geometry", []);
                if geometry && numel(g) == 4
                    f.Position = reshape(double(g), 1, 4);
                end
                id = string(names{k});
                if isfield(e, "shown") && isfield(app.core.figures, id)
                    if logical(e.shown)
                        f.Visible = "on";
                    else
                        f.Visible = "off";
                    end
                end
            end
        end

        function figs = window_figures(app)
            % The windows a layout covers, under the JSON's names
            figs = struct();
            for id = reshape(app.core.ui_groups.image_id, 1, [])
                if isfield(app.core.figures, id) && isvalid(app.core.figures.(id))
                    figs.(id) = app.core.figures.(id);
                end
            end
            figs.Main = app.Quant4D_Fig;
            others = struct("SettingsWindow", "SettingsApp", "ImportWindow", "ImportApp", "SaveWindow", "ExportApp");
            for name = string(fieldnames(others)).'
                a = app.core.(others.(name));
                if ~isempty(a) && isvalid(a)
                    props = properties(a);
                    fig = props(endsWith(props, "_Fig") | endsWith(props, "UIFigure"));
                    if ~isempty(fig)
                        figs.(name) = a.(fig{1});
                    end
                end
            end
        end

        function check_state_shape(app, state)
            if ~isfield(state, "dataset") || ~isstruct(state.dataset) || ~isfield(state.dataset, "import")
                return
            end
            imp = state.dataset.import;
            part = quant4d.internal.getfieldOr(imp, "detector_part", []);
            binning = 1;
            if isstruct(part)
                want = reshape(double(part.size), 1, []);
                binning = double(quant4d.internal.getfieldOr(part, "binning", 1));
            else
                want = reshape(double(quant4d.internal.getfieldOr(imp, "detector", [])), 1, []);
            end
            if numel(want) ~= 2 || binning ~= 1
                return
            end
            have = reshape(double(app.core.dataset_parameters.n_pixels), 1, []);
            if ~isequal(want, have)
                error("Quant4D:state", "The state was made for a %d x %d detector; this dataset's " + ...
                    "patterns are %d x %d.", want(1), want(2), have(1), have(2))
            end
        end
    end


    % Callbacks that handle component events
    methods

        % Code that executes after component creation
        function startup_function(app, debug)
            % Code that executes after component creation
            %
            % Parameters:
            %    app (Quant4D)
            %    debug (bool) : Enable (true), disable (false) timings for debugging
            %
            % Returns:
            %    None
            
            arguments
                app;
                debug (1,1) {mustBeNumericOrLogical} = false;
            end

            % Shared state: created first, as everything else reads `app.core`
            app.core = quant4d.Session();
            app.core.MainApp = app;

            % Quant4D 3.x needs MATLAB R2026b or newer. The app installer cannot
            % enforce a minimum release, so stop here with a clear message instead
            % of failing later with an obscure error.
            if isMATLABReleaseOlderThan("R2026b")
                msg = sprintf("Quant4D needs MATLAB R2026b or newer.\nThis is MATLAB R%s; please update MATLAB to use Quant4D.", ...
                              version('-release'));
                try
                    delete(app)
                catch
                    delete(findall(groot, "Type", "figure", "-and", "Name", "Quant4D"))
                end
                errordlg(msg, "Quant4D: MATLAB release not supported", "modal");
                error("Quant4D:unsupportedRelease", "%s", msg)
            end

            debug_time = tic;

            % add app to workspace for user interaction
            debug_time2 = tic;
            assignin('base', 'app', app)
            debug_toc(app, [], "assignin finished", debug_time2)

            % Non-0 values if debugging
            debug_time2 = tic;
            app.core.debug = debug;
            % The Debug menu (recovery and diagnostic commands) is only there when Quant4D(true) is launched
            app.DebugMenu.Visible = logical(debug);
            debug_toc(app, [], "debug finished", debug_time2)

            % make sure slider ticks are off
            debug_time2 = tic;
            set(findobj(app.Quant4D_Fig,'Type','uirangeslider','-or','Type','uislider'),'MinorTicks',[])
            set(findobj(app.Quant4D_Fig,'Type','uirangeslider','-or','Type','uislider'),'MajorTicks',[])
            %set(findobj(app.figures.Settings,'Type','uirangeslider','-or','Type','uislider'),'MinorTicks',[])
            %set(findobj(app.figures.Settings,'Type','uirangeslider','-or','Type','uislider'),'MajorTicks',[])
            debug_toc(app, [], "set(findobj( finished", debug_time2)

            % Group all diffraction detector panels and transfer them to the main window, then
            % delete their old container. Done first, before the window is hidden and anything
            % is drawn (the splash below draws): panels moved into an already hidden window
            % seemed never to be drawn.
            app.core.ui_groups.detector_ui = [app.PreviewGrid; ...
                                              app.AlignmentGrid; ...
                                              app.AnnularDetectorGrid; ...
                                              app.VirtualApertureGrid; ...
                                              app.CustomDetectorGrid];
            set(flip(app.core.ui_groups.detector_ui), 'Parent', app.ModePanel);
            delete(app.ModeTabGroup)

            % Hide until startup process is ready; meanwhile a small "Starting Quant4D" window
            % tells users it is opening (removed at the end of startup)
            debug_time2 = tic;
            app.Quant4D_Fig.Visible = "off";
            splash = quant4d.ProgressDialog([], "Starting Quant4D…", "Quant4D", false);
            remove_splash = onCleanup(@() delete(splash));
            debug_toc(app, [], "Visible finished", debug_time2)

            % Create the apps of the other windows now: get_memory/get_GPU below fill in their components.
            % They share state with this app through `app.core`.
            app.core.SettingsApp = Quant4DSettings(app.core);
            app.core.ImportApp = Quant4DImport(app.core);
            app.core.ExportApp = Quant4DExport(app.core);

            % get/set system info
            debug_time2 = tic;
            get_screen_info(app)
            debug_toc(app, [], "get_screen_info finished", debug_time2)
            debug_time2 = tic;
            get_sys_constants(app)
            debug_toc(app, [], "get_sys_constants finished", debug_time2)
            debug_time2 = tic;
            get_memory(app);
            debug_toc(app, [], "get_memory finished", debug_time2)
            debug_time2 = tic;
            app.core.ImportApp.get_GPU();
            debug_toc(app, [], "get_GPU finished", debug_time2)

            % Disable histogram interactions
            debug_time2 = tic;
            app.core.SettingsApp.HistogramAxes.Interactions = [];
            debug_toc(app, [], "HistogramAxes finished", debug_time2)
            
            % Setup "Custom Detector" tables
            debug_time2 = tic;
            set(app.CustomDetectorTable, ...
                'SelectionType','row', ...
                'Multiselect',0, ...
                'Data',table('Size',[0 6], ...
                             'VariableTypes',{'string','string','string','logical','logical','double'}, ...
                             'VariableNames',{'ID','Type','Label', 'Enable','Show','Weight'}));
            app.CustomDetectorDetailsTable.ColumnFormat = {'bank','bank','bank'};
            debug_toc(app, [], "CustomDetectorDetailsTable finished", debug_time2)
            
            % Create Other Panel and Image Windows
            debug_time2 = tic;
            create_other_windows(app)
            debug_toc(app, [], "create_other_windows finished", debug_time2)

            % Reset app UI and data, which enters Import Preview Mode
            debug_time2 = tic;
            reset_Quant4D(app, struct("Source", "startup_function", "EventName",[]))
            debug_toc(app, [], "reset_Quant4D finished", debug_time2)

            % make main app UI visible
            debug_time2 = tic;
            % Flush pending drawing first: under `buildtool test`, MATLAB's GUI test framework
            % locks a window as it is shown and waits for its view to report ready, which now and
            % then never happened while other windows were still being drawn (a hang inside MATLAB)
            drawnow
            app.Quant4D_Fig.Visible = "on";
            clear remove_splash   % closes the "Starting Quant4D" window
            debug_toc(app, [], "Visible finished", debug_time2)

            % File > Open Recent and Help > Keyboard Shortcuts; sessions, Edit > Undo/Redo,
            % Window > Layouts, autosave
            setup_extra_menus(app)
            setup_session_menus(app)

            % Put the app windows where `create_other_windows()` placed them, now they are drawn
            place_app_windows(app)

            % reset diffraction view type
            debug_time2 = tic;
            configure_pattern_modes(app, false)
            app.diffraction_dropdown.Value = 'mean';
            debug_toc(app, [], "diffraction_dropdown finished", debug_time2)

            % Plot axes display directions
            debug_time2 = tic;
            mock_UI_callbacks(app, app.core.SettingsApp.ShowDiffractionAxes);
            debug_toc(app, [], "ShowDiffractionAxes finished", debug_time2)
            debug_time2 = tic;
            mock_UI_callbacks(app, app.core.SettingsApp.ShowRealAxes)     % (was ShowDiffractionAxes twice: the real-space
            debug_toc(app, [], "ShowRealAxes finished", debug_time2)       %  axes kept YDir normal, row 1 at the bottom)
            
            % Link axes limits for zooming. linkprop is used instead of linkaxes, which hangs at startup on R2026b; keep the link objects in app data so they stay alive.
            debug_time2 = tic;
            setappdata(app.Quant4D_Fig, "real_axes_link", linkprop(app.core.ui_groups.real_axes, {"XLim", "YLim"}));
            debug_toc(app, [], "real_axes finished", debug_time2)
            debug_time2 = tic;
            setappdata(app.Quant4D_Fig, "diffraction_axes_link", linkprop(app.core.ui_groups.diffraction_axes, {"XLim", "YLim"}));
            debug_toc(app, [], "diffraction_axes finished", debug_time2)

            % populate variable viewer 
            debug_time2 = tic;
            app.core.SettingsApp.variable_viewer(struct())
            debug_toc(app, [], "variable_viewer finished", debug_time2)

            app.core.figures.Import.Visible = "off";
            app.startingUp = false;
            refresh_enabled_windows(app)
            place_windows_after_startup(app)
            if debug
                % The menu set visible above does not always reach the window drawn during
                % startup (it stays hidden until changed again), so change it once more now
                app.DebugMenu.Visible = "off"; drawnow
                app.DebugMenu.Visible = "on";
            end
            debug_toc(app, [], "`startup_function` finished", debug_time)
        end

        % Callback function: RealROIFrameX, RealROIFrameX, RealROIFrameY, 
        % ...and 3 other components
        % Callbacks of the real-space ROI numbers: RealROIEdit, RealROICalibrated, RealROIScanStepButton,
        % RealROICenterX/Y, RealROIWidth/Height, RealROIAngle, RealROIVertices
        function real_roi_edit_callbacks(app, event)
            switch event.Source
                case app.RealROIEdit
                    toggle_real_roi_flap(app, event)
                case app.RealROICalibrated
                    refresh_real_roi_numbers(app)
                case app.RealROIScanStepButton
                    open_scan_step(app)
                case {app.RealROICenterX, app.RealROICenterY}
                    apply_real_roi_numbers(app, "centre")
                case {app.RealROIWidth, app.RealROIHeight}
                    apply_real_roi_numbers(app, "size")
                case app.RealROIAngle
                    apply_real_roi_numbers(app, "angle")
                case app.RealROIVertices
                    clear_not_changed(app)
                    if isprop(event, "Indices") || isfield(event, "Indices")
                        typed_value = app.RealROIVertices.Data(event.Indices(1), event.Indices(2));
                        if ~isempty(rejected_entry(app, event, typed_value))
                            refresh_real_roi_numbers(app)       % puts the old numbers back
                            return
                        end
                    end
                    apply_real_roi_numbers(app, "vertices")
            end
        end

        function realspace_ROI_callbacks(app, event)
            % Function to update the real space ROI based on the selected
            % type and location from the main UI, as well as to update the
            % diffraction pattern accordingly. 
            % 
            % Parameters:
            %    app (Quant4D)
            %    event (event.EventData)
            %
            % Returns:
            %    None

            debug_time = tic;

            switch event.Source
                case app.UpdateImages
                    % Draw ROI if doesn't yet exist and update
                    % diffraction image
                    if isempty(findobj(app.core.ui_groups.real_axes, "Tag","Real-space ROI"))
                        mock_UI_callbacks(app, app.RealROIShape)
                    else
                        move_real_ROI(app, app.core.annotations.RealROI.Real, event)
                    end
                
                case app.RealROIShape
                    roi_type = app.RealROIShape.Value;
                    if roi_type == "file"
                        app.core.images.RealROIFile = import_mask(app, "Real");
                        
                        % if ROI import from file is canceled, revert 
                        if isempty(app.core.images.RealROIFile)
                            roi_type = "full";
                        end
                    end

                    % Update GUI if changed programmatically
                    app.RealROIShape.Value = roi_type;

                    % Panel enable/disable
                    set([app.RealROIFrameLabel; app.RealXLabel; app.RealROIFrameX; app.RealYLabel; app.RealROIFrameY], ...
                        "Enable", roi_type == "point")     % (the size fields and Edit: refresh_real_roi_numbers)

                    % Allow for inversion of the ROI if not full field
                    app.RealROIInvert.Enable = roi_type ~= "full";
                    
                    % If disabled, then set to off
                    app.RealROIInvert.Value = app.RealROIInvert.Value && ...
                                              app.RealROIInvert.Enable;
                    
                    % Draw ROIs
                    draw_real_ROI(app, event, roi_type);
                    refresh_real_roi_numbers(app)       % the fields of the new shape
                
                case {app.RealROIFrameX, app.RealROIFrameY}
                    % move the real space ROI according to user input
                    % on frame (x,y) spinners
                    move_real_ROI(app, event.Source, event)
                
                otherwise

                    % set state button icon color based on value
                    change_icon_background(app, app.RealROIInvert)
                        
                    % run the listener to update any/all other ROIs and
                    % the diffraction pattern
                    move_real_ROI(app, app.core.annotations.RealROI.Real, event)
            end

            debug_toc(app, event, "", debug_time)
        end

        % Value changed function: Mode
        function detector_mode_callbacks(app, event)
            % Function called when the mode changes, either by the user or
            % programmatically (i.e. Preview -> Alignment, or between any
            % of the available imaging modes). 
            % 
            % Parameters:
            %    app (Quant4D)
            %    event (event.EventData)
            %
            % Returns:
            %    None

            debug_time = tic;
            dmod = app.Mode.Value;
            if dmod ~= "Preview"
                mode_preview_item(app, false)   % Import Preview is entered from the Import window, not picked here
            end
            update_parity_menus(app)

            % Enable windows
            enable_windows(app,false)
            
            % Clear ROIs on Diffraction
            clear_detectors(app);

            % Clear Real-space images if not switching to alignment or preview
            if ~ismember(dmod, ["Alignment" "Preview"])
                delete(findobj(app.core.ui_groups.real_axes(~contains({app.core.ui_groups.real_axes.Tag}, "Mask")),'Type','image'));
            end

            % Keep the moment controls visible so their positions stay fixed across modes.
            settings = app.core.SettingsApp;
            showMoments = ismember(dmod, ["CoM" "DPC"]);
            set(app.core.ui_groups.CoM_buttons, "Enable", showMoments)
            bandpassPrefix = "CoM";
            if dmod == "DPC"
                bandpassPrefix = "DPC";
            end
            % "CoM" / "Center of Mass" everywhere except in DPC mode
            if dmod == "DPC"
                settings.MomentWindowsLabel.Text = "DPC";
            else
                settings.MomentWindowsLabel.Text = "Center of Mass";
            end
            buttons = app.core.ui_groups.CoM_buttons;
            names = @(text) cellstr(regexprep(regexprep(string(text), "(\w?)(CoM|DPC)/\1(CoM|DPC)", "$1" + bandpassPrefix), ...
                "CoM|DPC", bandpassPrefix));
            set(buttons, {"Text"}, names(get(buttons, "Text")))
            set(buttons, {"Tooltip"}, names(get(buttons, "Tooltip")))
            windowNames = replace(app.core.ui_groups.image_name, ["CoM" "DPC"], bandpassPrefix);
            set(app.core.ui_groups.image_figures, {"Name"}, cellstr(windowNames(:)))
            settings.BandpassFilterPanel.Title = "i" + bandpassPrefix + " / d" + bandpassPrefix + " bandpass filter";
            settings.BandpassFilterPanel.Enable = showMoments;

            if ismember(dmod, ["CoM" "DPC"])
                app.core.SettingsApp.DisplayImage.Items = app.core.ui_groups.image_name;
                app.core.SettingsApp.DisplayImage.ItemsData = app.core.ui_groups.image_id;

                % Substitute "CoM"/"DPC" in image names, window titles and
                % button texts
                mode_prefix = dmod(1:3);
                app.core.SettingsApp.DisplayImage.Items = replace(app.core.ui_groups.image_name, ["CoM" "DPC"], mode_prefix);
                set(app.core.ui_groups.image_figures, {"Name"},cellstr(app.core.SettingsApp.DisplayImage.Items)')
            
                % show Windows tab in the Settings UI when in DPC/CoM
                app.core.SettingsApp.SettingsTabGroup.SelectedTab = app.core.SettingsApp.WindowsTab;
                
            else
                % Image dropdown texts
                app.core.SettingsApp.DisplayImage.Items = app.core.ui_groups.image_name(app.core.ui_groups.image_type ~= "CoM");
                
                % Image dropdown values
                app.core.SettingsApp.DisplayImage.ItemsData = app.core.ui_groups.image_id(app.core.ui_groups.image_type ~= "CoM");
                
                % Image windows
                set(app.core.ui_groups.image_figures(app.core.ui_groups.image_type == "CoM"), "Visible", "off")

                % show Display tab in the Settings UI when not in DPC/CoM
                app.core.SettingsApp.SettingsTabGroup.SelectedTab = app.core.SettingsApp.DisplayTab;
            end

            % Show the primary diffraction/real-space images when the mode changes (unless the
            % user closed them), none in Preview mode
            if dmod == "Preview"
                set([app.core.figures.Diffraction; app.core.figures.Real], "Visible", "off")
            else
                show_mode_window(app, "Diffraction", true)
                show_mode_window(app, "Real", true)
            end
            
            % Special case for Import Preview Mode
            if dmod == "Preview"
                % Keep only "Preview" image
                app.core.SettingsApp.DisplayImage.Items = "Preview";
                app.core.SettingsApp.DisplayImage.ItemsData = "Preview";
                
                % Hide other UIs
                % (greyed out rather than removed: see quant4d.setTabEnabled)
                quant4d.setTabEnabled([app.core.SettingsApp.InfoTab, ...
                                       app.core.ExportApp.ExportDatasetTab], false)

                % Keep the file controls available while the preview is hidden.
                show_preview_windows(app)

            else
                % Note current mode
                app.core.common_parameters.detector_mode = app.Mode.Value;
                
                % Remove "Preview" image
                preview_index = app.core.SettingsApp.DisplayImage.ItemsData == "Preview";
                app.core.SettingsApp.DisplayImage.Items(preview_index) = [];
                app.core.SettingsApp.DisplayImage.ItemsData(preview_index) = [];
                app.core.figures.Preview.Visible = "off";
                
                % Show all UIs
                quant4d.setTabEnabled([app.core.SettingsApp.InfoTab, ...
                                       app.core.ExportApp.ExportDatasetTab], true)
            end

            % Define images in the saving list
            app.core.ExportApp.SaveImageList.Items = app.core.SettingsApp.DisplayImage.ItemsData;
            app.core.ExportApp.SaveImageList.ItemsData = app.core.ExportApp.SaveImageList.Items;
            
            % Update Image saving prefix
            mock_UI_callbacks(app, app.core.ExportApp.SaveImagePrefix)
            
            % Update diffraction axis annotations
            mock_UI_callbacks(app, app.core.SettingsApp.ShowDiffractionAxes)

            % Set detector size when transmitted beam is aligned the first time
            if isfield(app.core.common_parameters,'transmitted_beam_init') && ...
               ~app.core.common_parameters.transmitted_beam_init && ...
               dmod ~= "Alignment"
                beamRadius = app.TransBeamR.Value;
                outerRadius = max(beamRadius, (beamRadius + app.core.common_parameters.max_radius)/3);
                app.AnnularRadiusRange.Value = [beamRadius outerRadius];
                app.VirtualApertureR.Value = beamRadius;
                app.core.common_parameters.virtual_aperture_center = app.core.center;
                app.core.common_parameters.transmitted_beam_init = true;
            end

            % Diffraction detector UI
            set(app.core.ui_groups.detector_ui, "Visible", "off");
            
            settings = app.core.SettingsApp;
            settings.set_optional_tab(settings.MathTab, ...
                dmod == "Custom" && any(app.CustomDetectorTable.Data.Type == "Math"))
            app.RealPanel.Visible = "on";
            
            switch dmod
                case "Preview"
                    app.RealPanel.Visible = "off";
                    preview_callbacks(app, event)
                
                case "Alignment"
                    app.AlignmentGrid.Visible = "on";
                    transmitted_beam_callbacks(app, event)
                
                case {"Annular", "CoM", "DPC"}
                    app.AnnularDetectorGrid.Visible = "on";

                    % First CoM/DPC visit with this dataset: the detector starts at the centre
                    % (inner radius 0), as the Python version
                    if dmod ~= "Annular" && ~(isfield(app.core.common_parameters, "com_radius_init") && app.core.common_parameters.com_radius_init)
                        app.core.common_parameters.com_radius_init = true;
                        app.AnnularRadiusRange.Value = [0 app.AnnularRadiusRange.Value(2)];
                        app.InnerAnnularRadiusSpinner.Value = 0;
                    end
                    annular_detector_callbacks(app, event)

                    if dmod ~= "Annular" % 'CoM' OR 'DPC'
                        % show scan direction panel
                        app.ScanDirectionPanel.Visible = "on";

                        % if DPC show segmented detector panel, else hide
                        if dmod == "DPC"
                            app.SegmentedDetectorPanel.Visible = "on";
                        else
                            app.SegmentedDetectorPanel.Visible = "off";
                        end

                        % Plot ColorWheel
                        app.core.SettingsApp.plot_image(event, "ColorWheel")
                        
                        % First visit with this dataset: AutoCurl aligns the scan direction (the CoM
                        % images first, if the calculation policy has not made them yet)
                        if ~app.core.common_parameters.scan_direction_initialized
                            com = app.core.images;
                            if ~isfield(com, "CoMX") || isempty(com.CoMX) || ...
                                    ~isequal(size(com.CoMX), size(app.core.images.Real))
                                annular_detector_callbacks(app, struct("Source", app.UpdateImages, "EventName", "ButtonPushed"))
                            end
                            annular_detector_callbacks(app, struct("Source", app.AutoCurl, "EventName", "ButtonPushed"))
                        end

                        % iCoM and dCoM come up with the real-space image (unless the user
                        % showed or hid windows by hand), the real-space image on top; the
                        % others are a click away on Settings > Windows, as the Python version
                        ids = app.core.ui_groups.image_id(app.core.ui_groups.image_type == "CoM");
                        for id = reshape(ids, 1, [])
                            show_mode_window(app, id, ismember(id, ["iCoM" "dCoM"]))
                        end
                        if app.core.figures.Real.Visible == "on"
                            figure(app.core.figures.Real)
                        end
                    
                    else
                        % Hide segmented detector and scan direction panels
                        % if not in DPC or CoM
                        app.SegmentedDetectorPanel.Visible = "off";
                        app.ScanDirectionPanel.Visible = "off";
                    
                    end
                
                case "Virtual"
                    % Show Virtual aperture panel
                    app.VirtualApertureGrid.Visible = "on";
                    virtual_aperture_callbacks(app, event);
                
                case "Custom"
                    % Show custom detector panel
                    app.CustomDetectorGrid.Visible = "on";

                    custom_detector_callbacks(app, event)

                    % The diffraction and real-space images (above); the masks only if the
                    % user opened them
                    show_mode_window(app, "DiffractionMask", false)
                    show_mode_window(app, "RealMask", false)
            end

            refresh_real_roi_numbers(app)       % the ROI may have been redrawn or removed with the mode

            % CoM/DPC: the real-space image ends on top of the windows that opened with the mode
            % (drawn last, after the images and the Settings tab above have raised theirs)
            if ismember(dmod, ["CoM" "DPC"]) && app.core.figures.Real.Visible == "on"
                drawnow
                figure(app.core.figures.Real)
            end

            debug_toc(app, event, "", debug_time)
        end

        % Callback function: PreviewButton, PreviewFrameX, PreviewFrameY, 
        % ...and 9 other components
        function preview_callbacks(app, event)
            % Function called when the user request to preview a
            % diffraction pattern before importing.
            % 
            % Parameters:
            %    app (Quant4D)
            %    event (event.EventData)
            %
            % Returns:
            %    None

            switch event.Source
                case app.Mode % Entering mode
                    cla(app.core.image_axes.Preview);
                    
                    % Clear previous preview
                    app.core.images.Preview = [];
                    
                    % Enable windows
                    enable_windows(app,true)

                case app.UpdateImages % Update image
                    if app.core.ImportApp.PreviewRequested
                        mock_UI_callbacks(app, app.PreviewButton)
                    end

                case {app.PreviewFrameX app.PreviewFrameY} % Preview Frame X/Y
                    % Force Frame X/Y minimum as 1
                    event.Source.Value = max(event.Value, 1);
                    
                    if app.core.ImportApp.PreviewRequested
                        mock_UI_callbacks(app, app.PreviewButton)
                    end

                case {app.PreviewFrame_1_1;  app.PreviewFrame_X2_1;  app.PreviewFrame_X_1; % Preview location buttons
                      app.PreviewFrame_1_Y2; app.PreviewFrame_X2_Y2; app.PreviewFrame_X_Y2;
                      app.PreviewFrame_1_Y;  app.PreviewFrame_X2_Y;  app.PreviewFrame_X_Y}
                    
                    % Get limits from Frame X/Y UIs
                    X = app.PreviewFrameX.Limits(2);
                    Y = app.PreviewFrameY.Limits(2);

                    columns = [1 ceil(X/2) X];
                    rows = [1 ceil(Y/2) Y];
                    xy = [columns(event.Source.Layout.Column) rows(event.Source.Layout.Row)];
                    
                    % Set values of Frame X/Y UIs
                    set([app.PreviewFrameX, app.PreviewFrameY], ...
                        {"Value"}, ...
                        {xy(1); xy(2)});
                    
                    % Preview
                    mock_UI_callbacks(app, app.PreviewButton)

                case app.PreviewButton
                    app.core.closeAnalysis("Preview")
                    cla(app.core.image_axes.Preview);
                    
                    % Get parameters
                    app.core.ImportApp.import_callbacks(event);
                    params = app.core.tmp_variables.Preview;
                    frame_x = app.PreviewFrameX.Value-1;
                    frame_y = app.PreviewFrameY.Value-1;

                    if ~isempty(params)
                        try
                            if ~isempty(params.h5ds) % Preview HDF5
                                frame = quant4d.readHDF5(params.file_path, params.h5ds, ...
                                    ScanSize = params.n_frames_total, ...
                                    PixelStart = params.pixels_start, NumPixels = params.n_pixels, ...
                                    Binning = params.pixels_binning, ...
                                    FrameStart = [frame_x, frame_y] + 1, NumFrames = [1 1]);
                            else % Preview others
                                [frame, err] = preview_frame(app, [frame_x, frame_y] + 1);
                                if err == -1
                                    error("Quant4D:preview", "Could not read the preview frame.");
                                end
                            end

                            % the readers return single/double, (kx, ky, 1, 1)
                            frame = frame(:, :, 1, 1);

                            app.core.common_parameters.PreviewAxLim = [0.51, size(frame, 1) + .49, 0.51, size(frame, 2) + .49];
                            set(app.core.image_axes.Preview, ...
                                "XLim", app.core.common_parameters.PreviewAxLim(1:2), ...
                                "YLim", app.core.common_parameters.PreviewAxLim(3:4));
                            set(app.core.image_axes.Preview, {"XDir" "YDir" "View"}, ...     % oriented like the Diffraction window
                                get(app.core.image_axes.Diffraction, {"XDir" "YDir" "View"}));

                            app.core.images.Preview = frame;
                            app.core.SettingsApp.plot_image(event, "Preview")
                            app.core.ImportApp.showPreview()
                            app.core.SettingsApp.dataset_options_callbacks(event)

                        catch
                            notification_dialog(app, ...
                                                "error", ...
                                                "Errors occurred during preview! Maybe reached end-of-file.", ...
                                                "Error during Preview!");
                        end
                    end
            end

        end

        % Callback function: Alpha, TBAutoAlign, TBCrossAlign, TransBeamR, 
        % ...and 12 other components
        function transmitted_beam_callbacks(app, event)
            % Function called when the user interacts with UI elements on
            % the `Alignment` tab of the main UI (i.e. convergence angle,
            % transmitted beam x/y/radius, AutoAlign, etc.)
            % 
            % Parameters:
            %    app (Quant4D)
            %    event (event.EventData)
            %
            % Returns:
            %    None

            debug_time = tic;
            switch event.Source
                case app.Mode % Entering mode

                    % Create transmitted beam annotation, allow for disk as large as the entire diffraction pattern
                    app.core.annotations.TransBeam = drawcircle(app.core.image_axes.Diffraction, ...
                                                           "Center", app.core.center, ...
                                                           "Radius", app.TransBeamR.Value, ...
                                                           "Color", "b",...
                                                           "DrawingArea", "unlimited", ...
                                                           "Deletable", false, ...
                                                           "EdgeAlpha", 0.7, ...
                                                           "FaceAlpha", 0, ...
                                                           "Tag", "TransBeamAnnot");
                    app.core.annotations.TransBeam.UserData.Move = addlistener(app.core.annotations.TransBeam, "MovingROI", @app.move_transmitted_beam);
                    addlistener(app.core.annotations.TransBeam, "ROIMoved", @app.move_transmitted_beam);
                    
                    % Select `Diffraction` image
                    mock_UI_callbacks(app, app.core.SettingsApp.DisplayImage, "Diffraction");
                    
                    % If this is the initializing alignment, then do swap byte check and auto-align
                    % (a file's calibration then sets the beam; with centre, scale and angle
                    % all given there is nothing to fit)
                    if ~app.core.common_parameters.transmitted_beam_init
                        app.core.SettingsApp.dataset_options_callbacks(event);
                        cal = file_calibration(app);
                        if ~complete_calibration(app, cal)
                            auto_align(app);
                        end
                        if ~isempty(cal)
                            apply_file_calibration(app);
                        end
                    end

                    % Enable windows
                    enable_windows(app,true)
                
                case app.UpdateImages
                    % Update images
                    % Create a summed image of all diffraction patterns simply for alignment and calibration
                    app.core.images.DiffractionMask = ones(app.core.dataset_parameters.n_pixels, app.core.dataset_parameters.data_type);
                    app.core.images.Real = gather(reshape(reshape(app.core.images.DiffractionMask,1,[])*app.core.data, app.core.dataset_parameters.n_frames));
                
                case app.TBAutoAlign
                    % Auto-align
                    auto_align(app);
                
                case app.TBCrossAlign
                    % Align transmitted beam via two crossed lines
                    cross_align(app);
            end
            % Update dependent variables
            move_transmitted_beam(app, event.Source, event);

            debug_toc(app, event, "", debug_time)
        end

        % Callback function: AnnularRadiusLink, AnnularRadiusRange, 
        % ...and 18 other components
        function annular_detector_callbacks(app, event)
            % Function called when the user interacts with UI elements on
            % the `Annular`, `Segmented (DPC)`, and `Center of Mass`
            % tabs of the main UI (i.e. inner/outer annular angles,
            % segmented detector controls, scan direction alignment, etc.)
            % 
            % Parameters:
            %    app (Quant4D)
            %    event (event.EventData)
            %
            % Returns:
            %    None

            debug_time = tic;
            
            % Absolute pixel coordinates of central beam; only changes in
            % `transmitted_beam_callbacks()`
            transmitted_beam_center = app.core.center;
            
            % Detector mode; when changed this callback will be called
            dmod = app.Mode.Value;
            integrate_annular()

            % set state button icon color based on value
            change_icon_background(app, app.FlipScanDirectionY)
            change_icon_background(app, app.AnnularRadiusLink)

            switch event.Source
                case app.DetectorCoordinateSystem % Change coordinate options
                    % set UI limits
                    limitAnnUI()

                case {app.Mode, app.AnnularStep, app.mradPx}
                    % set UI limits
                    limitAnnUI()

                    % Lock scan directions first upon entering annular modes
                    app.ScanDirectionLock.Value = false;
                    
                    % UI enable/disable
                    enableAnnUI()
                    
                    % Draw detectors
                    draw_annular_detector();

                    % Draw segmented detectors if in DPC mode
                    if dmod == "DPC"
                        draw_segmented_detector();
                    end
                    
                    % Update UI/ROIs
                    move_annular_detector(event.Source, event)
                    
                    % Enable windows
                    enable_windows(app,true)

                case {app.AnnularRadiusRange app.InnerAnnularRadiusSpinner app.OuterAnnularRadiusSpinner ...
                      app.DetectorRotationSlider app.DetectorRotationSpinner ...
                      app.ScanDirectionSlider app.ScanDirectionSpinner ...
                      app.AnnularRadiusLink app.NSeg app.NRung ...
                      app.FlipScanDirectionY app.UpdateImages}
                    % Update UI/ROIs
                    move_annular_detector(event.Source, event)

                case app.ScanDirectionLock
                    icons = fullfile(fileparts(mfilename('fullpath')), 'icons');
                    theme = quant4d.figureTheme(app.Quant4D_Fig);
                    if app.ScanDirectionLock.Value
                        app.ScanDirectionLock.Icon = quant4d.iconFile(icons, 'unlock.svg', theme);
                    else
                        app.ScanDirectionLock.Icon = quant4d.iconFile(icons, 'lock.svg', theme);
                    end

                    % Flag scan directions as aligned
                    app.core.common_parameters.scan_direction_initialized = true;
                    
                    % Enable/Disable GUI elements
                    enableAnnUI()
                    
                    % Try to remove existing scan direction ROIs
                    delete(findobj(app.core.image_axes.Diffraction, "Tag",'ScanDirAnnot'));
                    
                    % Draw annotations
                    if app.ScanDirectionLock.Value
                        draw_scan_direction();
                    end

                    % Update diffraction axes annotations
                    mock_UI_callbacks(app, app.core.SettingsApp.ShowDiffractionAxes)

                case app.AutoCurl
                    comX = app.core.images.CoMX;
                    if min(size(comX)) < 3 || ~any(isfinite(comX(:)) & isfinite(app.core.images.CoMY(:)))
                        app.scan_sign_label.Text = "Auto needs 3 × 3 positions";
                        return
                    end

                    % display a progress dialog for user
                    app.core.tmp_variables.progress_dialog = progress_dialog(app, sprintf('Automatically estimating scan \norientation by minimizing curl...'), "Auto scan orientation");
                    
                    % find the scan rotation / y flip that makes the CoM field curl-free,
                    % then recompute; see quant4d.minimizeCurl
                    [scan_deg, flip_y, ~, ambiguous] = quant4d.minimizeCurl(app.core.images.CoMX, app.core.images.CoMY, ...
                        app.ScanDirectionSlider.Value, app.FlipScanDirectionY.Value);
                    set([app.ScanDirectionSlider app.ScanDirectionSpinner], "Value", scan_deg);
                    app.FlipScanDirectionY.Value = flip_y;
                    move_annular_detector(app.ScanDirectionSlider, ...
                        struct("Source", app.ScanDirectionSlider, "EventName", "ValueChanged", "Value", scan_deg))
                    if ambiguous
                        app.scan_sign_label.Text = "Sign ambiguous: check it, or";
                        app.scan_sign_label.FontWeight = "bold";
                        app.scan_sign_label.Tooltip = "The data do not tell this direction from the opposite one, " + ...
                            "which inverts iCoM and dCoM; the one nearer the previous direction was kept";
                    else
                        app.scan_sign_label.Text = "Sign assumed: bright atoms";
                        app.scan_sign_label.FontWeight = "normal";
                        app.scan_sign_label.Tooltip = "Of the two opposite directions, the one with bright atoms in " + ...
                            "iCoM was taken: this assumes a thin, atomically resolved specimen";
                    end
                    
                    % automatically close out the scan direction routine
                    app.ScanDirectionLock.Value = false;
                    annular_detector_callbacks(app, struct("Source",app.ScanDirectionLock, "EventName", "ValueChanged", "Value", false, "PreviousValue", true))

                    % Close progress bar and Enable panel objects
                    delete(app.core.tmp_variables.progress_dialog);
            end

            debug_toc(app, event, "", debug_time)


            %% Sub functions
            % Function to update Annular detector UI limits/labels when coordinate options change
            function limitAnnUI()
                scale = app.core.diff_scale;
                edges = app.core.common_parameters.annular_edges;
                pixelStep = edges(2);
                slider = app.AnnularRadiusRange;
                radii = slider.Value;
                if radii(2) >= slider.Limits(2)             % out to the last ring: it stays that
                    radii(2) = edges(end);
                end
                radii = quant4d.internal.snapRadii(radii, edges);
                slider.Limits = [0 max(edges(end), slider.Limits(2))];     % the new radii fit
                slider.Value = radii;
                slider.Limits = [0 edges(end)];
                set([app.InnerAnnularRadiusSpinner app.OuterAnnularRadiusSpinner], ...
                    "ValueDisplayFormat", "%.2f " + app.core.SettingsApp.detector_coordinate_unit())
                set([app.InnerAnnularRadiusSpinner; app.OuterAnnularRadiusSpinner], ...
                    "Limits", slider.Limits*scale, "Step", pixelStep*scale)
                set([app.InnerAnnularRadiusSpinner; app.OuterAnnularRadiusSpinner], ...
                    {"Value"}, num2cell(radii(:)*scale))
            end

            % Function to enable/disable UI
            function enableAnnUI()
                % Enable segmented panel
                set(app.SegmentedDetectorGrid.Children, "Enable",switch_on_off(app, dmod == "DPC"))

                % Change Enable state of scan direction UIs, except `app.ScanDirectionLock` (and the
                % rows below it, see setup_com_controls)
                set([app.ScanDirectionSlider; app.ScanDirectionSpinner; app.FlipScanDirectionY; ...
                    app.AutoCurl; app.ScanDirLabel], ...
                    "Enable", ...
                    switch_on_off(app, app.ScanDirectionLock.Value))

                % enable ScanDirectionLock if in CoM/DPC mode, else disable
                app.ScanDirectionLock.Enable = ismember(dmod, ["CoM" "DPC"]);
                
                % No highlight on the scan direction controls (as in Python)
                app.ScanDirectionGrid.BackgroundColor = app.core.sys_constants.background_color;
            end

            % Function to live update annular/round/segmented detectors
            function move_annular_detector(source, event)
                radii = app.AnnularRadiusRange.Value;
                detector_rotation = app.DetectorRotationSlider.Value;
                scan_direction = app.ScanDirectionSlider.Value;
                flip_scan_y = 1-2*app.FlipScanDirectionY.Value;

                % Cases for different detectors
                if contains(source.Tag,'AnnDetr')
                    moveAnnR()
                elseif contains(source.Tag,'SegDetr')
                    move_segmented_detector()
                elseif contains(source.Tag,'ScanDir')
                    app.scan_sign_label.Text = "";         % about the direction of Auto (set after this)
                    move_scan()
                else % app.Mode app.UpdateImages
                    moveAnnR();
                    
                    % Update scan directions as well
                    if app.ScanDirectionLock.Value
                        move_scan();
                    end
                end

                % Whether to update images
                if app.core.SettingsApp.to_update_image(event)
                    % Skip calculations of new BF/DF `app.images.Real` if
                    % annular radii are not changed
                    if is_different_to_previous(app,'AnnR',radii) || is_static_event(app, event)
                        % rings with inner <= r < outer: the detector ends at the circles drawn
                        k = quant4d.binRange(app.core.common_parameters.annular_edges, radii(1), radii(2));
                        index = app.core.masks.annular_index;
                        mask_ann = reshape(index >= k(1) & index <= k(end), app.core.dataset_parameters.n_pixels);
                        app.core.images.DiffractionMask = mask_ann;
                        app.core.masks.annular = mask_ann;
                        annular = app.core.images.annular_images;
                        if isempty(annular)
                            type = quant4d.internal.dataClass(app.core.data);
                            [values, cpuFallback] = quant4d.internal.projectWeights( ...
                                cast(mask_ann(:).',type), app.core.data);
                            app.core.tmp_variables.ring_cpu_fallback = cpuFallback;
                        else
                            values = sum(annular.intensity(:, k), 2);
                        end
                        app.core.images.Real = reshape(values, app.core.dataset_parameters.n_frames);
                    end

                    % CoM/DPC calculations; skip if parameters unchanged
                    if ismember(dmod, ["CoM", "DPC"])
                        if is_different_to_previous(app,'CoM_P',[double(app.core.dataRevision), radii, ...
                                scan_direction, flip_scan_y, detector_rotation, app.NSeg.Value, app.NRung.Value]) || is_static_event(app, event)
                            calculate_CoM(radii);
                        end
                    end
                    % Update images
                    plot_all_patterns(app, event)
                end

                % Sub sub functions
                % Sub sub function for annular radii
                function moveAnnR()
                    slider = app.AnnularRadiusRange;
                    edges = app.core.common_parameters.annular_edges;
                    maximum = edges(end);
                    scale = app.core.diff_scale;
                    pixelStep = edges(2);
                    thumb = 0;

                    switch source
                        case slider
                            previous = slider.Value;
                            if is_static_event(app, event)
                                previous = event.PreviousValue;
                            end
                            [~, thumb] = max(abs(event.Value - previous));
                            radii = event.Value;
                        case {app.core.annotations.inner_annulus, app.InnerAnnularRadiusSpinner}
                            thumb = 1;
                        case {app.core.annotations.outer_annulus, app.OuterAnnularRadiusSpinner}
                            thumb = 2;
                    end

                    if thumb ~= 0 && source ~= slider
                        if ismember(source, [app.InnerAnnularRadiusSpinner, app.OuterAnnularRadiusSpinner])
                            radii(thumb) = event.Value/scale;
                        else
                            radii(thumb) = event.CurrentRadius;
                        end
                    end

                    if thumb ~= 0 && app.AnnularRadiusLink.Value
                        width = min(max(app.core.common_parameters.detector_width, pixelStep), maximum);
                        moved = quant4d.internal.roundEven(radii(thumb)/pixelStep)*pixelStep;
                        inner = clip(moved - (thumb - 1)*width, 0, maximum - width);
                        radii = inner + [0 width];
                    end
                    % whole rings, at least one: the radius being moved stops at the other one
                    radii = quant4d.internal.snapRadii(radii, edges, thumb);
                    if thumb == 0
                        app.core.common_parameters.detector_width = diff(radii);
                    end

                    set([app.core.annotations.inner_annulus; app.core.annotations.outer_annulus], ...
                        {"Radius"}, num2cell(radii(:)))
                    % During a drag the control owns its thumb position. Use the
                    % snapped radii for the overlay and calculations immediately.
                    set_external_source(app, event, slider, "Value", radii)
                    set_external_source(app, event, [app.InnerAnnularRadiusSpinner; app.OuterAnnularRadiusSpinner], ...
                        {"Value"}, num2cell(radii(:)*scale))

                    if dmod == "DPC"
                        move_segmented_detector()
                    end
                    if is_static_event(app, event)
                        mock_UI_callbacks(app, app.core.ExportApp.SaveImagePrefix)
                    end
                end

                function move_segmented_detector()
                    inner_radius = radii(1);
                    outer_radius = radii(2);
                    switch source
                        case {app.DetectorRotationSlider app.DetectorRotationSpinner}
                            detector_rotation = event.Value;
                        case app.core.annotations.SegDetrP0
                            rxy = (event.CurrentPosition-transmitted_beam_center);
                            detector_rotation = atan2d(rxy(2), rxy(1));
                        case {app.NSeg app.NRung}
                            draw_segmented_detector();
                    end

                    % Update UI
                    set_external_source(app, event, [app.DetectorRotationSlider, app.DetectorRotationSpinner], "Value",detector_rotation)
                    
                    % Update ROI
                    pos0 = [inner_radius, 0; outer_radius, 0; (inner_radius+outer_radius)/2, 0]*rotation_matrix(app, detector_rotation)+transmitted_beam_center;
                    set([app.core.annotations.SegDetrL0 app.core.annotations.SegDetrP0],{"Position"},{pos0(1:2,:);pos0(3,:)});
                    set(app.core.annotations.segmented_detector_circle,{'Radius'}, num2cell((1:app.NRung.Value-1)'/app.NRung.Value*(outer_radius - inner_radius) + inner_radius))
                    
                    % Use 3D matrix for positions, then put the 1st/2nd dimensions (2x2 array) in each cell for each segment
                    t = detector_rotation+360*reshape(0:app.NSeg.Value-1,1,1,[])/app.NSeg.Value;
                    set(app.core.annotations.segmented_detector_line,{"Position"},squeeze(num2cell([inner_radius;outer_radius].*[cosd(t) sind(t)]+transmitted_beam_center, 1:2)))
                end

                % Sub sub function for scan directions
                function move_scan()
                    % No scan-direction handles drawn (scan direction unlocked, e.g. AutoCurl on
                    % the first CoM/DPC visit): only the slider and spinner follow
                    if ~isfield(app.core.annotations, "ScanDir") || ~all(isvalid([app.core.annotations.ScanDir.xc app.core.annotations.ScanDir.yc]))
                        if isequal(source, app.ScanDirectionSlider) || isequal(source, app.ScanDirectionSpinner)
                            set_external_source(app, event, [app.ScanDirectionSlider, app.ScanDirectionSpinner], "Value", event.Value)
                        end
                        return
                    end

                    % Use polar relative pixel coordinates for calculation
                    svx = app.core.annotations.ScanDir.xc.Center - transmitted_beam_center;
                    svy = app.core.annotations.ScanDir.yc.Center - transmitted_beam_center;

                    switch source
                        case app.core.annotations.ScanDir.xc
                            svx = event.CurrentCenter - transmitted_beam_center;
                            scan_direction = atan2d(svx(2), svx(1));
                        case app.core.annotations.ScanDir.yc
                            svy = (event.CurrentCenter - transmitted_beam_center)*flip_scan_y;
                            scan_direction = -atan2d(svy(1), svy(2));
                        case {app.ScanDirectionSlider app.ScanDirectionSpinner}
                            scan_direction = event.Value;
                        case app.FlipScanDirectionY
                    end

                    % Convert back to Cartesian absolute pixel coordinates for annotations
                    [x1,y1] = pol2cart(deg2rad(scan_direction), sqrt(sum(svx.^2)));
                    sp1 = [x1 y1] + transmitted_beam_center;
                    [x2,y2] = pol2cart(deg2rad(scan_direction+90*flip_scan_y), sqrt(sum(svy.^2)));
                    sp2 = [x2 y2] + transmitted_beam_center;
                    
                    % Not limiting annotation positions
                    set([app.core.annotations.ScanDir.xl app.core.annotations.ScanDir.yl],{"Position"},{[transmitted_beam_center;sp1];[transmitted_beam_center;sp2]})
                    set_external_source(app, event, [app.core.annotations.ScanDir.xc, app.core.annotations.ScanDir.yc],{"Center"},{sp1;sp2})
                    set_external_source(app, event, [app.ScanDirectionSlider, app.ScanDirectionSpinner], "Value",scan_direction)
                end
            end

            % Function to draw annular/round/segmented detectors
            function draw_annular_detector()
                % delete any annular detector annotations
                delete(findobj(app.core.image_axes.Diffraction,'-regexp', "Tag",'AnnDetrAnnot'))
                
                % draw inner and outer circles
                app.core.annotations.inner_annulus = drawcircle(app.core.image_axes.Diffraction, ...
                                                           "Center", transmitted_beam_center, ...
                                                           "Radius", 1, ...
                                                           "Color", "r", ...
                                                           "Tag", "AnnDetrAnnot RI");
                app.core.annotations.outer_annulus = drawcircle(app.core.image_axes.Diffraction, ...
                                                           "Center", transmitted_beam_center, ...
                                                           "Radius", 2, ...
                                                           "Color", "r", ...
                                                           "Tag", "AnnDetrAnnot RO");
                
                % add listener for live update during user interaction
                addlistener([app.core.annotations.inner_annulus, ...
                             app.core.annotations.outer_annulus], ...
                            "MovingROI", @move_annular_detector);
                
                u.Move = addlistener([app.core.annotations.inner_annulus, ...
                                      app.core.annotations.outer_annulus], ...
                                     "ROIMoved", @move_annular_detector);

                % set properties for inner and out annulus annotations
                set([app.core.annotations.inner_annulus app.core.annotations.outer_annulus], ...
                    "FaceAlpha", 0, ...
                    "FaceSelectable", 0, ...
                    "LineWidth", 4, ...
                    "DrawingArea", "unlimited", ...
                    "Deletable", 0, ...
                    "InteractionsAllowed", "reshape", ...
                    "UserData", u);
            end

            % Function to draw segmented annotations
            function draw_segmented_detector()
                % delete any old segmented detector annotations
                delete(findobj(app.core.image_axes.Diffraction, "Tag",'SegDetrAnnot'))
                
                app.core.annotations.segmented_detector_circle = gobjects(app.NRung.Value-1,1);
                app.core.annotations.segmented_detector_line = gobjects(app.NSeg.Value,1);

                % plot the lines between segments
                for i = 1:app.NSeg.Value
                    app.core.annotations.segmented_detector_line(i) = drawline(app.core.image_axes.Diffraction, ...
                                                                          "Position", [0 1; 0 1] + transmitted_beam_center, ...
                                                                          "Color", "w", ...      % white, as the Python version
                                                                          "LineWidth", 1.5);
                end
                % Zero-degree line
                app.core.annotations.SegDetrL0 = drawline(app.core.image_axes.Diffraction, ...
                                                     "Position", [transmitted_beam_center;transmitted_beam_center], ...
                                                     "Color", "w", ...
                                                     "LineWidth", 3);       % the 0-degree segment edge, wider (as Python)

                % plot the circles between rungs
                for i = 1:app.NRung.Value - 1
                    app.core.annotations.segmented_detector_circle(i) = drawcircle(app.core.image_axes.Diffraction, ...
                                                                              "Center", transmitted_beam_center, ...
                                                                              "Radius", 1, ...
                                                                              "Color", "w", ...
                                                                              "LineWidth", 1, ...
                                                                              "FaceAlpha", 0, ...
                                                                              "FaceSelectable", false);
                end
                
                % Zero-degree point
                app.core.annotations.SegDetrP0 = drawpoint(app.core.image_axes.Diffraction, ...
                                                      "Position", transmitted_beam_center, ...
                                                      "Color", "w", ...
                                                      "LabelTextColor", "w", ...
                                                      "LabelAlpha", 0, ...
                                                      "Label", "0", ...
                                                      "Deletable", 0, ...
                                                      "Tag", "SegDetrAnnot");
                
                % add listeners to segment annotations
                addlistener(app.core.annotations.SegDetrP0, "MovingROI", @move_annular_detector);
                app.core.annotations.SegDetrP0.UserData.Move = addlistener(app.core.annotations.SegDetrP0, "ROIMoved", @move_annular_detector);
                
                % set segment annotation parameters
                set([app.core.annotations.SegDetrL0; ...
                     app.core.annotations.segmented_detector_circle; ...
                     app.core.annotations.segmented_detector_line], ...
                    "InteractionsAllowed", "none", ...
                    "Tag", "SegDetrAnnot");
            end

            % Function to draw Scan Direction alignment annotations
            function draw_scan_direction()
                p1 = transmitted_beam_center+[app.core.common_parameters.max_radius/2 0];
                p2 = transmitted_beam_center+[0 app.core.common_parameters.max_radius/2];
                
                app.core.annotations.ScanDir.xl = drawline(app.core.image_axes.Diffraction, ...
                                                      "Position", [transmitted_beam_center;p1], ...
                                                      "Color","r", ...
                                                      'LabelTextColor',"r", ...
                                                      'Label','Scan X');

                app.core.annotations.ScanDir.yl = drawline(app.core.image_axes.Diffraction, ...
                                                      "Position", [transmitted_beam_center;p2], ...
                                                      "Color", 'g', ...
                                                      'LabelTextColor', 'g', ...
                                                      'Label', 'Scan Y');

                app.core.annotations.ScanDir.xc = drawcircle(app.core.image_axes.Diffraction, ...
                                                        "Center", p1, ...
                                                        'Radius', app.TransBeamR.Value);

                app.core.annotations.ScanDir.yc = drawcircle(app.core.image_axes.Diffraction, ...
                                                        "Center", p2, ...
                                                        'Radius', app.TransBeamR.Value);
                
                % add listeners to scan direction annotations
                addlistener([app.core.annotations.ScanDir.xc; ...
                             app.core.annotations.ScanDir.yc], ...
                            "MovingROI", @move_annular_detector);
                u.Move = addlistener([app.core.annotations.ScanDir.xc; ...
                                      app.core.annotations.ScanDir.yc], ...
                                     "ROIMoved", @move_annular_detector);

                % set scan direction annotation parameters
                set([app.core.annotations.ScanDir.xc; ...
                     app.core.annotations.ScanDir.yc], ...
                    "Color", [0 0.5 1], ...
                    "FaceAlpha", 0, ...
                    "UserData",u)
                set([app.core.annotations.ScanDir.xl; ...
                     app.core.annotations.ScanDir.yl], ...
                    "MarkerSize", 1, ...
                    "LineWidth",1, ...
                    "LabelAlpha",0, ...
                    "InteractionsAllowed", "none")
                set([app.core.annotations.ScanDir.xc; ...
                     app.core.annotations.ScanDir.yc; ...
                     app.core.annotations.ScanDir.xl; ...
                     app.core.annotations.ScanDir.yl], ...
                    "Deletable", false, ...
                    "DrawingArea", "unlimited", ...
                    "Tag", "ScanDirAnnot")

                % update annular detector
                move_annular_detector(event.Source, event)
            end

            % Integrate the annular detector for the primary real-space
            % pattern `app.Axes.Real` with step size app.AnnularStep.Value
            function integrate_annular()
                debug_time = tic;
                
                % Rerun the annular integration based on the newly aligned location of the transmitted disk
                step_px = app.AnnularStep.Value/app.mradPx.Value;
                data = app.core.data;
                n = app.core.dataset_parameters;
                max_radius = app.core.common_parameters.max_radius;
                calibration = [app.TransBeamR.Value, app.Alpha.Value, app.mradPx.Value, app.AnnularStep.Value];
                key = {app.core.dataRevision, transmitted_beam_center, calibration, max_radius, n.n_pixels};
                if isfield(app.core.previous_values, "annular_key") && ...
                        isequal(app.core.previous_values.annular_key, key)
                    return
                end
                app.core.images.annular_images = [];
                [index, edges] = quant4d.internal.ringIndex(n.n_pixels, transmitted_beam_center, step_px, max_radius);
                count = numel(edges)-1;
                bytes = size(data, 2)*count*quant4d.internal.byteSize(quant4d.internal.dataClass(data));
                % Cache intensity and first moments together so all three modes
                % reuse the same rings. Larger inputs can project directly.
                budget = app.core.ringCacheBytes;
                if bytes <= budget
                    dialog = progress_dialog(app, "Integrating annular detector rings…", "Annular Integration");
                    cleanup = onCleanup(@() delete(dialog)); %#ok<NASGU>
                    [app.core.images.annular_images, fellBack] = quant4d.ringMoments(data, index, ...
                        count, n.n_pixels, transmitted_beam_center, FirstMoments=3*bytes <= budget);
                    app.core.tmp_variables.ring_cpu_fallback = fellBack;
                else
                    app.core.tmp_variables.ring_cpu_fallback = false;
                end
                app.core.masks.annular_index = index;
                app.core.common_parameters.annular_edges = edges;
                app.core.previous_values.annular_key = key;

                debug_toc(app, [], "", debug_time)
            end

            % Calculate the CoM images
            function calculate_CoM(radii)
                debug_time = tic;
                if ~isfield(app.core.masks, "annular")
                    return;
                end

                inner_radius = radii(1);
                outer_radius = radii(2);
                scan_direction = app.ScanDirectionSlider.Value;
                flip_scan_y = 1-2*app.FlipScanDirectionY.Value;
                detector_rotation = app.DetectorRotationSlider.Value;

                [CoMX, CoMY] = integrate_CoM();
                app.core.images.CoMX = CoMX;
                app.core.images.CoMY = CoMY;

                % CoM magnitude is the length of the vector -- in mrad
                app.core.images.CoMMag = sqrt(CoMX.^2 + CoMY.^2);
                app.core.images.CoMMagNorm = rescale(app.core.images.CoMMag);
                
                % CoM angle was calculated from the arctangent of the difference images (CoMX and CoMY)
                app.core.images.CoMPh = atan2(CoMY,CoMX);
                
                app.core.images.CoMPhMag = app.core.images.CoMPh;

                % iCoM/iDPC and dCoM/dDPC (Lazic et al., doi:10.1016/j.ultramic.2015.10.011),
                % band-passed by feature size in scan pixels; see quant4d.integrateCoM
                band = app.core.common_parameters.bandpass / app.core.dataset_parameters.n_frames(1);   % cycles/pixel
                [app.core.images.iCoM, app.core.images.dCoM] = quant4d.integrateCoM(CoMX, CoMY, band, ...
                    Background=string(app.icom_background.Value));

                debug_toc(app, [], "", debug_time)

                %% Sub sub function
                function [CoMX,CoMY] = integrate_CoM()
                    % CoM / DPC images in mrad; see quant4d.centerOfMass, quant4d.dpcCoM
                    n = app.core.dataset_parameters;
                    edges = app.core.common_parameters.annular_edges;
                    k = quant4d.binRange(edges, inner_radius, outer_radius);     % the rings of the annular detector
                    key = {app.core.dataRevision, transmitted_beam_center, n.n_frames, edges(2), ...
                        dmod, inner_radius, outer_radius};
                    if dmod == "DPC"
                        key = [key, {detector_rotation, app.NSeg.Value, app.NRung.Value}];
                    end
                    if ~isfield(app.core.previous_values, "deflection_key") || ...
                            ~isequal(app.core.previous_values.deflection_key, key)
                        if dmod == "CoM"
                            cached = app.core.images.annular_images;
                            if isfield(cached, "x")
                                power = max(sum(cached.intensity(:, k), 2, "double"), ...
                                    double(eps("single")), "includemissing");
                                x = reshape(sum(cached.x(:, k), 2, "double")./power, n.n_frames);
                                y = reshape(sum(cached.y(:, k), 2, "double")./power, n.n_frames);
                            else
                                [x, y] = quant4d.centerOfMass(app.core.data, app.core.masks.annular, ...
                                    transmitted_beam_center, n.n_frames);
                            end
                        else
                            % The displayed detector rotation denotes the first wedge edge.
                            wedgeCenter = detector_rotation + 180/app.NSeg.Value;
                            limits = edges([k(1) k(end)+1]);
                            mask = app.core.masks.annular;
                            masks = quant4d.internal.detectorSegments(mask, transmitted_beam_center, ...
                                app.NSeg.Value, app.NRung.Value, limits(1), limits(2), wedgeCenter);
                            centroids = quant4d.segmentCentroids(app.NSeg.Value, app.NRung.Value, ...
                                limits(1), limits(2), wedgeCenter);
                            [x, y] = quant4d.dpcCoM(app.core.data, masks, mask, centroids, n.n_frames);
                            app.core.masks.Seg = masks;
                        end
                        app.core.previous_values.deflection = {x, y};
                        app.core.previous_values.deflection_key = key;
                    end
                    fields = app.core.previous_values.deflection;
                    x = double(fields{1});
                    y = double(fields{2})*flip_scan_y;
                    c = cosd(scan_direction);
                    s = sind(scan_direction);
                    CoMX = c*x - s*y;
                    CoMY = s*x + c*y;
                end

            end

        end

        % Callback function: VirtualApertureInvert, VirtualApertureMirror, 
        % ...and 21 other components
        function virtual_aperture_callbacks(app, event)
            % Function called to during all virtual aperture interactions,
            % including entering the `Virtual Aperture` mode, drawing
            % virtual aperture annotations, and updating UI elements.
            % 
            % Parameters:
            %    app (Quant4D)
            %    event (event.EventData)
            %
            % Returns:
            %    None

            debug_time = tic;

            switch event.Source
                case app.Mode % Entering mode
                    % Update UI limits
                    limit_virtual_aperture_UI(app)
                    
                    % Enable/Disable UIs
                    enable_virtual_aperture_UI(app)
                    
                    % Draw ROIs
                    draw_virtual_aperture_annotation(app)
                    
                    % Update ROI/UI
                    move_virtual_aperture(app, event.Source, event)
                    
                    % Enable windows
                    enable_windows(app,true)
                
                case app.VirtualApertureMirror % Mirror enable/disable
                    
                    % set state button icon color based on value
                    change_icon_background(app, app.VirtualApertureMirror)

                    % Enable/Disable UIs
                    enable_virtual_aperture_UI(app)
                    
                    % Draw ROIs
                    draw_virtual_aperture_annotation(app)
                    
                    % Update ROI/UI
                    move_virtual_aperture(app, event.Source, event)
                
                case app.VirtualApertureSymmetry % Symmetric option
                    % Draw ROIs
                    draw_virtual_aperture_annotation(app)
                    
                    % Update ROI/UI
                    move_virtual_aperture(app, event.Source, event)
                
                case app.DetectorCoordinateSystem % Coordinate options
                    % Update UI limits
                    limit_virtual_aperture_UI(app)
                    
                    % Update UI coordinate values
                    move_virtual_aperture(app, event.Source, event)
                
                case {app.VirtualApertureReset; app.VirtualApertureInvert; ...
                      app.VirtualApertureR; app.VirtualApertureRSpinner; ...
                      app.VirtualApertureX; app.VirtualApertureXSpinner; ...
                      app.VirtualApertureY; app.VirtualApertureYSpinner; ...
                      app.VirtualApertureMirrorRotation; app.VirtualApertureMirrorRotationSpinner; ...
                      app.VirtualApertureRotateCCW; app.VirtualApertureRotateCW; app.UpdateImages}
                    
                    % set state button icon color based on value
                    change_icon_background(app, app.VirtualApertureInvert)
                    
                    % Update ROI/UI
                    move_virtual_aperture(app, event.Source, event)
            end

            debug_toc(app, event, "", debug_time)
        end

        % Callback function: CDDelResetMenu, CustomDetectorAxis, 
        % ...and 23 other components
        function custom_detector_callbacks(app, event)
            % 
            % 
            % Parameters:
            %    app (Quant4D)
            %    event (event.EventData)
            %
            % Returns:
            %    None

            % Central beam location
            b0 = app.core.center;

            % Current selected row in Main Table `sel`, and the ROI group `ROI`
            if app.CustomDetectorTable.Selection > height(app.CustomDetectorTable.Data)
                app.CustomDetectorTable.Selection = [];
            end
            
            % set state button icon color based on value
            for state_button = [app.CustomDetectorInvert, ...
                                app.CustomDetectorMirror, ...
                                app.CustomDetectorAxis, ...
                                app.CustomDetectorFlipHorizontal, ...
                                app.CustomDetectorFlipVertical, ...
                                app.CustomDetectorTranspose]
                change_icon_background(app, state_button)
            end

            sel = app.CustomDetectorTable.Data(app.CustomDetectorTable.Selection, :); 
            ROI = {[]};
            
            if ~isempty(sel)
                ROI = app.core.annotations.Custom.(sel.ID);
            end

            switch event.Source
                case app.DetectorCoordinateSystem % Coordinate options
                    % Update UI coordinate systems
                    limit_custom_detector_UI()
                    
                    % Update ROI/mask/images
                    move_custom_ROI(ROI{1}, event);

                case app.core.SettingsApp.Evaluate
                    % Evaluate the formula of the selected Math mask; with another mask (or none)
                    % selected, the last Math mask in the list
                    data = app.CustomDetectorTable.Data;
                    if isempty(sel) || sel.Type ~= "Math"
                        row = find(data.Type == "Math", 1, "last");
                        if isempty(row)
                            return
                        end
                        app.CustomDetectorTable.Selection = row;
                        update_custom_detector_UI();
                        ROI = app.core.annotations.Custom.(data.ID(row));
                    end
                    move_custom_ROI(ROI{1}, event);

                case {app.UpdateImages app.CustomDetectorInterMask}
                    if event.Source == app.UpdateImages
                        follow_beam(event)
                    end

                    % Update ROI/mask/images
                    move_custom_ROI(ROI{1}, event);

                case app.Mode % Entering current mode
                    if ~isfield(app.core.annotations,'Custom')
                        app.core.annotations.Custom = [];
                    end

                    % Update UI coordinate systems
                    limit_custom_detector_UI()
                    
                    % Update Enable/Show states of all ROI groups
                    update_enable_show_ROI()

                    % The beam may have been moved in another mode
                    follow_beam(event)
                    
                    % Update for selection change
                    if ~isempty(ROI)
                        mock_UI_callbacks(app, app.CustomDetectorTable)
                    end
                    
                    % Enable windows
                    enable_windows(app,true)

                case app.CustomDetectorTable % Main table
                    % Update Enable/Show states of all ROI groups
                    if event.EventName == "CellEdit"
                        if (isprop(event, "Indices") || isfield(event, "Indices")) && event.Indices(2) == 6
                            weight_row = event.Indices(1);             % the weight
                            clear_not_changed(app)
                            old_weight = rejected_entry(app, event, app.CustomDetectorTable.Data.Weight(weight_row));
                            if ~isempty(old_weight)
                                app.CustomDetectorTable.Data.Weight(weight_row) = old_weight;
                            end
                        end
                        update_enable_show_ROI()
                    end
                    
                    % Update UI and images
                    update_custom_detector_UI();
                    %if ~isempty(ROI{1})
                    move_custom_ROI(ROI{1}, event);
                    %end

                case app.CustomDetectorAxis % Free/lock the centre axis of the selected mask
                    if isempty(sel)
                        return;
                    end
                    set_axis_free(ROI, app.CustomDetectorAxis.Value)

                case app.CustomDetectorDeleteMask % Delete selected mask
                    % Early return if no mask selected
                    if isempty(sel)
                        return;
                    end

                    % Remove the row first so its deletion listeners cannot
                    % route a second deletion to the table.
                    app.CustomDetectorTable.Data(app.CustomDetectorTable.Selection,:) = [];
                    annotations = findobj(app.core.image_axes.Diffraction.Children, "Tag", "Custom " + sel.ID);
                    if isfield(event, "DeletingAnnotation")
                        annotations(annotations == event.DeletingAnnotation) = [];
                    end
                    delete(annotations)
                    delete(findobj(app.core.image_axes.Diffraction.Children, "Tag", "Custom " + sel.ID + " axis"));
                    app.core.annotations.Custom.(sel.ID) = [];
                    app.core.annotations.Custom = rmfield(app.core.annotations.Custom,sel.ID);
                    app.core.masks.Custom.(sel.ID) = [];
                    app.core.masks.Custom = rmfield(app.core.masks.Custom,sel.ID);
                    if isfield(app.core.masks, "CustomFile") && isfield(app.core.masks.CustomFile, sel.ID)
                        app.core.masks.CustomFile = rmfield(app.core.masks.CustomFile, sel.ID);
                    end
                    app.core.images.Custom.(sel.ID) = [];
                    app.core.images.Custom = rmfield(app.core.images.Custom,sel.ID);
                    
                    % Update selection
                    if isempty(app.CustomDetectorTable.Data)
                        % No selection if empty
                        app.CustomDetectorTable.Selection = [];
                        ROI = {[]};

                    elseif isempty(app.CustomDetectorTable.Selection)
                        app.CustomDetectorTable.Selection = height(app.CustomDetectorTable.Data);
                        ROI = app.core.annotations.Custom.(app.CustomDetectorTable.Data.ID(app.CustomDetectorTable.Selection));
                    
                    else
                        % Select last if exceeds table
                        app.CustomDetectorTable.Selection = min(app.CustomDetectorTable.Selection,height(app.CustomDetectorTable.Data));
                        ROI = app.core.annotations.Custom.(app.CustomDetectorTable.Data.ID(app.CustomDetectorTable.Selection));
                    end

                    % update color backgrounds in CustomDetectorTable to
                    % reflect deleted mask
                    for ii = 1:height(app.CustomDetectorTable.Data)
                        color_custom_detector_table_label(ii, app.core.annotations.Custom.(app.CustomDetectorTable.Data.ID(ii)){1}.UserData.Color)
                    end

                    % Update for selection change
                    mock_UI_callbacks(app, app.CustomDetectorTable)

                case app.CDDelResetMenu
                    % Remove all masks; Reset
                    app.CustomDetectorTable.Data(:,:) = [];
                    delete(findobj(app.core.image_axes.Diffraction.Children,'-regexp', "Tag", "Custom "));
                    app.core.annotations.Custom = [];
                    app.core.masks.Custom = [];
                    app.core.masks.CustomFile = [];
                    app.core.images.Custom = [];
                    ROI = {[]};
                    app.CustomDetectorTable.Selection = [];
                    
                    % Update for selection change
                    mock_UI_callbacks(app, app.CustomDetectorTable)

                case {app.CustomDetectorNewCircle; % Create new mask
                      app.CustomDetectorNewGrid;
                      app.CustomDetectorNewGridNoCenter;
                      app.CustomDetectorNewBandpass;
                      app.CustomDetectorNewWedge;
                      app.CustomDetectorNewPolygon;
                      app.CustomDetectorNewFromFile;
                      app.CustomDetectorNewMath;
                      app.CustomDetectorDuplicateMask;
                      app.custom_detector_duplicate}
                    duplicating = event.Source == app.CustomDetectorDuplicateMask || ...
                        event.Source == app.custom_detector_duplicate;
                    if duplicating && isempty(sel)
                        return
                    end
                    % Character before 'A'
                    idl = "@";

                    % Last ID characters
                    if isfield(app.core.tmp_variables, "last_custom_id")
                        idl = app.core.tmp_variables.last_custom_id;
                    elseif ~isempty(app.CustomDetectorTable.Data)
                        idl = app.CustomDetectorTable.Data(end,:).ID;
                    end 
                    
                    % warn on maximum number of custom detectors
                    if idl == "ZZ"
                        notification_dialog(app, "warn", "Mask ID can not go beyond 'ZZ'!", "Maximum Custom Detectors Capacity Reached");
                        return
                    end

                    % Serial numbers of Last ID characters, e.g. 3 for "C" or [1 2] for "AB"
                    nidl = double(char(idl))-64;
                    
                    % Convert to one single serial number for Last ID
                    nidl = (numel(nidl)-1)*nidl(1)*26 + nidl(end);
                    
                    % New ID, e.g. 'AA' for 26, "b" for 1
                    id = replace(char([floor(nidl/26), rem(nidl, 26)+1]+64),'@',"");
                    
                    % Preset values
                    app.CustomDetectorMirror.Value = 0;
                    app.CustomDetectorInvert.Value = 0;
                    app.CustomDetectorIntraMask.Value = "Union";

                    switch event.Source
                        case {app.CustomDetectorDuplicateMask, app.custom_detector_duplicate}
                            roi_type = string(sel.Type);
                            if roi_type == "File"
                                app.core.masks.CustomFile.(id) = app.core.masks.CustomFile.(sel.ID);
                            end
                        case app.CustomDetectorNewCircle
                            roi_type = "Circle";

                        case app.CustomDetectorNewGrid
                            roi_type = "Grid";

                        case app.CustomDetectorNewGridNoCenter
                            roi_type = "GridNoCenter";
                        
                        case app.CustomDetectorNewBandpass
                            roi_type = "Bandpass";
                        
                        case app.CustomDetectorNewWedge
                            roi_type = "Wedge";
                            app.CustomDetectorMirror.Value = 1;
                        
                        case app.CustomDetectorNewPolygon
                            roi_type = "Polygon";
                        
                        case app.CustomDetectorNewFromFile, roi_type = "File";
                            if isfield(app.core.tmp_variables, "next_file_mask")
                                % restored by apply_custom_state
                                mask = app.core.tmp_variables.next_file_mask;
                                app.core.tmp_variables = rmfield(app.core.tmp_variables, "next_file_mask");
                            else
                                mask = import_mask(app, "Diffraction");
                            end
                            % Early return if `[]` (failed/canceled)
                            if isempty(mask)
                                return
                            end
                            app.core.masks.Custom.(id) = mask;
                            % un-inverted source of a "File" mask; flips/rotations act on it
                            app.core.masks.CustomFile.(id) = mask;
                        
                        case app.CustomDetectorNewMath
                            roi_type = "Math";
                    end

                    if duplicating
                        ROI = drawCDROI(id, roi_type, ROI);
                    else
                        ROI = drawCDROI(id, roi_type);
                    end

                    % Early return if draw ROI failed, e.g. polygon canceled.
                    if isempty(ROI)
                        return;
                    end
                    
                    % Store the ROI group
                    app.core.annotations.Custom.(id) = ROI;
                    app.core.tmp_variables.last_custom_id = string(id);

                    if duplicating
                        app.CustomDetectorTable.Data(end + 1,:) = {id, roi_type, string(sel.Label) + " copy", ...
                            sel.Enable, sel.Show, sel.Weight};
                        if isfield(ROI{1}.UserData, "AxisFree")
                            set_axis_free(ROI, ROI{1}.UserData.AxisFree)
                        end
                        update_enable_show_ROI()
                    else
                        app.CustomDetectorTable.Data(end + 1,:) = {id, roi_type, id, true, true, 1};
                    end
                    
                    % Select the last, just added row
                    app.CustomDetectorTable.Selection = height(app.CustomDetectorTable.Data);
                    
                    % Color the Label in Main Table
                    color_custom_detector_table_label(app.CustomDetectorTable.Selection,app.core.annotations.Custom.(id){1}.UserData.Color);
                    
                    % Update for selection change
                    mock_UI_callbacks(app, app.CustomDetectorTable)

                case {app.CustomDetectorIntraMask, app.CustomDetectorInvert, app.CustomDetectorMirror} % Intra-mask, Invert Mask, Mirror Mask
                    % Update values in `UserData` for current mask
                    ROI{1}.UserData.IntraMask = app.CustomDetectorIntraMask.Value;
                    ROI{1}.UserData.Inverted = app.CustomDetectorInvert.Value;
                    ROI{1}.UserData.Mirrored = app.CustomDetectorMirror.Value;
                    ROI = drawCDROI(sel.ID, sel.Type);
                    
                    % Re-drawn ROI
                    app.core.annotations.Custom.(sel.ID) = ROI;
                    
                    % Update for selection change
                    mock_UI_callbacks(app, app.CustomDetectorTable)

                case app.CustomDetectorColor  % Change the color of mask annotations
                    % Open color selection palette
                    color = uisetcolor(ROI{1}.UserData.Color);
                    
                    % If canceled (gives 0 or the old color) or unchanged
                    if numel(color) ~= 3 || isequal(color, ROI{1}.UserData.Color)
                        return;
                    end
                    ROI{1}.UserData.Color = color;

                    % make sure all overlays change color with main overlay
                    cellfun(@(r) set(findobj(r,"-property", "Color"), "Color", color),ROI);
                    color_custom_detector_table_label(app.CustomDetectorTable.Selection, color);
                    
                    % Update UI
                    update_custom_detector_UI()
                    
                    % changing mask color in "Color Mix" mode requires images to be re-plotted to match
                    if strcmp(app.CustomDetectorInterMask.Value, "Color Mix")
                        plot_custom_mask(event, "")
                    end

                case {app.CustomDetectorFlipHorizontal app.CustomDetectorFlipVertical app.CustomDetectorTranspose} % Flip and Transpose
                    % Whether diffraction is rotated by +/-90°
                    r90 = mod(app.core.SettingsApp.RotateDiffraction.Value,180) == 90;

                    if sel.Type == "File"
                        % Transform the imported image array, then update/create mask from the transformed image
                        switch event.Source
                            case {app.CustomDetectorFlipHorizontal app.CustomDetectorFlipVertical}
                                % flip custom mask across horizontal/vertical axis
                                if (r90 && event.Source == app.CustomDetectorFlipHorizontal) || (~r90 && event.Source == app.CustomDetectorFlipVertical)
                                    % Visually Flip X
                                    app.core.masks.CustomFile.(sel.ID) = flipud(app.core.masks.CustomFile.(sel.ID));
                                else
                                    % Visually Flip Y
                                    app.core.masks.CustomFile.(sel.ID) = fliplr(app.core.masks.CustomFile.(sel.ID));
                                end

                            case app.CustomDetectorTranspose
                                % transpose custom mask (only available if diffraction pattern is square)
                                app.core.masks.CustomFile.(sel.ID) = app.core.masks.CustomFile.(sel.ID)';
                        end

                        % Update Images
                        move_custom_ROI(ROI{1}, event);

                    else
                        % Convert Detail Table positions to Cartesian relative (pixel or mrad)
                        details_table = app.CustomDetectorDetailsTable.Data(:, 1:2);
                        if app.DetectorCoordinateSystem.Value == "Cartesian"
                            xycr = details_table - (app.core.center-app.core.center_rel)*app.core.diff_scale;
                        else
                            xycr = details_table(:, 1).*[cosd(details_table(:, 2)) sind(details_table(:, 2))];
                        end

                        switch event.Source
                            case {app.CustomDetectorFlipHorizontal app.CustomDetectorFlipVertical}
                                % flip custom mask across horizontal/vertical axis
                                if (r90 && event.Source == app.CustomDetectorFlipHorizontal) || (~r90 && event.Source == app.CustomDetectorFlipVertical)
                                    % Flip X
                                    xycr(:,1) = -xycr(:,1);
                                else
                                    % Flip Y
                                    xycr(:,2) = -xycr(:,2);
                                end
                                
                            case app.CustomDetectorTranspose % transpose custom mask
                                % Swap X/Y
                                xycr = fliplr(xycr);
                        end

                        % Convert from Cartesian relative (pixel or mrad) back to whatever it should be
                        if app.DetectorCoordinateSystem.Value == "Cartesian"
                            app.CustomDetectorDetailsTable.Data(:, 1:2) = xycr + (app.core.center-app.core.center_rel)*app.core.diff_scale;
                        else
                            app.CustomDetectorDetailsTable.Data(:, 1:2) = [sqrt(sum(xycr.^2,2)), atan2d(xycr(:,2), xycr(:,1))];
                        end
                        
                        % Trigger Detail Table editing callbacks
                        mock_UI_callbacks(app, app.CustomDetectorDetailsTable)
                    end

                case {app.CustomDetectorRotateCCW, app.CustomDetectorRotateCW} % Rotate detector
                    % Clockwise if odd numbers of "Reverse X" "Reverse Y" "Rotate Clockwise" are true
                    rot = app.CustomDetectorRotationStep.Value*(1-2*rem(app.core.SettingsApp.ReverseDiffractionX.Value+app.core.SettingsApp.ReverseDiffractionY.Value+(event.Source == app.CustomDetectorRotateCW),2));
                    
                    if sel.Type == "File"
                        % Transform the imported image array, then update/create mask from the transformed image
                        app.core.masks.CustomFile.(sel.ID) = rot90(app.core.masks.CustomFile.(sel.ID), rot/90);
                        
                        % Update Images
                        move_custom_ROI(ROI{1}, event);
                    
                    else
                        % Edit coordinates in `app.CustomDetectorDetailsTable` and trigger its callbacks to rotate ROIs.
                        % The mask turns about its own centre axis once that has been moved, else about the beam centre
                        R = rotation_matrix(app, rot);
                        pivot_abs = mask_axis(ROI);
                        pivot = (pivot_abs-app.core.center_rel)*app.core.diff_scale;   % pivot in table coordinates
                        if app.DetectorCoordinateSystem.Value == "Cartesian"
                            % If absolute then convert to relative then convert back, before/after rotation
                            app.CustomDetectorDetailsTable.Data(:, 1:2) = ((app.CustomDetectorDetailsTable.Data(:, 1:2)-pivot)*R + pivot);
                        elseif isequal(pivot_abs, app.core.center)
                            % Polar about the beam centre: only the angles change
                            app.CustomDetectorDetailsTable.Data(:, 2) = mod(app.CustomDetectorDetailsTable.Data(:, 2)+rot, 360);
                        else
                            % Polar, about the mask's own axis: rotate the Cartesian points, then back to polar
                            details = app.CustomDetectorDetailsTable.Data;
                            xy = details(:, 1).*[cosd(details(:, 2)) sind(details(:, 2))];
                            xy = (xy-pivot)*R + pivot;
                            app.CustomDetectorDetailsTable.Data(:, 1) = hypot(xy(:, 1), xy(:, 2));
                            app.CustomDetectorDetailsTable.Data(:, 2) = mod(atan2d(xy(:, 2), xy(:, 1)), 360);
                        end
                        
                        % Trigger Detail Table editing callbacks
                        mock_UI_callbacks(app, app.CustomDetectorDetailsTable)
                    end

                case app.CustomDetectorDetailsTable % Detail Table
                    % Determine Cartesian absolute pixel position from
                    % Detail Table (may be polar/relative/mrad)
                    details_table = app.CustomDetectorDetailsTable.Data;

                    % An entry that makes no sense is put back; the status line says why
                    edited_cell = [1 1];
                    if isprop(event, "Indices") || isfield(event, "Indices")
                        edited_cell = event.Indices;
                    end
                    edited_value = details_table(edited_cell(1), edited_cell(2));
                    edited_radii = details_table(:, 3:end)/app.core.diff_scale;       % none for a wedge or polygon
                    edit_refused = ~isempty(rejected_entry(app, event, edited_value));
                    if ~edit_refused
                        refusal = "";
                        if ~(app.core.diff_scale > 0)
                            refusal = "the diffraction scale is 0: set the mrad per pixel first";
                        elseif ~all(isfinite(details_table), "all")
                            refusal = "a number is needed here";
                        elseif any(edited_radii < 0, "all")
                            refusal = "a radius cannot be negative";
                        elseif any(edited_radii > 1e6, "all") || ...
                                any(abs(details_table(:, 1)) > 1e6*app.core.diff_scale) || ...
                                (app.DetectorCoordinateSystem.Value == "Cartesian" && ...
                                 any(abs(details_table(:, 2)) > 1e6*app.core.diff_scale))
                            refusal = "that is too far from the pattern";
                        elseif startsWith(sel.Type, "Grid") && edited_cell(2) == 3 && ...      % (only one typed now)
                                edited_value/app.core.diff_scale > norm(double(app.core.dataset_parameters.n_pixels))
                            refusal = "the apertures of a grid cannot be larger than the pattern";
                        end
                        edit_refused = refusal ~= "";
                        if edit_refused
                            show_status(app, "Not changed: " + refusal)
                        end
                    end
                    if edit_refused
                        move_custom_ROI(ROI{1}, event);         % fills the table from the mask again
                        return
                    end
                    clear_not_changed(app)

                    if app.DetectorCoordinateSystem.Value == "Cartesian"
                        p = details_table(:, 1:2)/app.core.diff_scale + app.core.center_rel;
                    else
                        p = details_table(:, 1)/app.core.diff_scale.*[cosd(details_table(:, 2)) sind(details_table(:, 2))] + app.core.center_rel;
                    end

                    % Sync ROIs positions with the edited Detail Table
                    switch sel.Type
                        case {"Circle", "Grid", "GridNoCenter"}
                            r = details_table(1, 3);
                            % If edited the 2nd R ([2 3] in table) then use
                            % that, instead of the default 1st R
                            if isequal(edited_cell, [2 3])
                                r = details_table(2, 3);
                            end
                            
                            ROI{1}.Center = p(1, :);
                            ROI{1}.Radius = r/app.core.diff_scale;

                            if height(p) > 1
                                ROI{2}.Center = p(2, :);
                                ROI{2}.Radius = r/app.core.diff_scale;
                            end

                        case "Bandpass"
                            color = p(1, :);
                            % If edited the 2nd X or Y ([2 1] or [2 2] in
                            % table), then use that value, instead of the
                            % default 1st X/Y
                            if edited_cell(1) == 2 && any(edited_cell(2) == [1 2])
                                color = p(2, :);
                            end

                            ROI{1}.Center = color; 
                            ROI{1}.Radius = details_table(1, 3)/app.core.diff_scale;
                            ROI{2}.Center = color;
                            ROI{2}.Radius = details_table(2, 3)/app.core.diff_scale;

                        case "Wedge"
                            ROI{1}.Position = p(1, :);
                            ROI{2}.Position = p(2, :);

                        case "Polygon"
                            ROI{1}.Position = p;
                    end

                    % Update Images
                    move_custom_ROI(ROI{1}, event);
                
                otherwise
                    error("Undefined")

            end


            %%% Sub functions
            % Function to return font color (black or white) based on input color
            function color = font_color(c)
                % Dark color criterion
                color = [0 0 0] + (c.^2*[0.299;0.587;0.114] < 0.25);
            end

            % Function to color Main Table
            function color_custom_detector_table_label(selection, color)
                addStyle(app.CustomDetectorTable, ...
                         uistyle("BackgroundColor",color,'FontColor',font_color(color)), ...
                         'cell',[selection, 3])
            end

            % Function to update UI labels; actually Custom Detector UIs have no limits
            function limit_custom_detector_UI()
                unit = " " + app.core.SettingsApp.detector_coordinate_unit();
                
                if app.DetectorCoordinateSystem.Value == "Polar"
                    app.CustomDetectorDetailsTable.ColumnName(1:3) = {"ρ"+unit, "θ °", "R"+unit};
                else
                    app.CustomDetectorDetailsTable.ColumnName(1:3) = {"X"+unit, "Y"+unit, "R"+unit};
                end
            end

            % Function to update enable/show state of ROIs based on Main Table
            function update_enable_show_ROI()
                for i = 1:height(app.CustomDetectorTable.Data)
                    ri = app.CustomDetectorTable.Data(i, :);
                    cellfun(@(r) set(findobj(r,'-property',"Visible"),"Visible", ri.Show && ri.Enable), ...
                        app.core.annotations.Custom.(ri.ID));
                end
            end

            % Function to update UI
            function update_custom_detector_UI()
                % Try to resize columns
                app.CustomDetectorDetailsTable.ColumnWidth = {"1x","1x","1x"};
                app.CustomDetectorTable.ColumnWidth = {"fit", "fit", "1x", "fit", "fit", "fit"};

                if ~isempty(app.CustomDetectorTable.Data)
                    app.CustomDetectorTable.Data(end + 1,:) = app.CustomDetectorTable.Data(end,:);
                    app.CustomDetectorTable.Data(end,:)=[];
                end
                
                settings = app.core.SettingsApp;
                settings.set_optional_tab(settings.MathTab, ...
                    any(app.CustomDetectorTable.Data.Type == "Math"))
                app.custom_detector_duplicate.Enable = ~isempty(app.CustomDetectorTable.Selection);

                % Coordinate options apply to the whole page, even before the first mask.
                maskControls = [app.CustomDetectorToolsGrid.Children; app.CustomDetectorDetailsTable];
                set([maskControls; app.CustomDetectorRotationGrid.Children], ...
                    "Enable", switch_on_off(app, ~isempty(app.CustomDetectorTable.Selection)))

                if isempty(app.CustomDetectorTable.Selection)
                    app.CustomDetectorDetailsTable.Data = [];
                else
                    % Set component options based on current mask item
                    user_data = app.core.annotations.Custom.(app.CustomDetectorTable.Data.ID(app.CustomDetectorTable.Selection)){1}.UserData;
                    set([app.CustomDetectorInvert; ...
                         app.CustomDetectorIntraMask; ...
                         app.CustomDetectorMirror], ...
                        {"Value"}, ...
                        {user_data.Inverted; ...
                         user_data.IntraMask; ...
                         user_data.Mirrored})
                    app.CustomDetectorAxis.Value = isfield(user_data, "AxisFree") && user_data.AxisFree;
                    app.CustomDetectorAxis.Enable = ismember(user_data.Type, ["Circle" "Grid" "GridNoCenter" "Bandpass" "Wedge"]);
                    change_icon_background(app, app.CustomDetectorAxis)
                    
                    % The mask's colour shows in the mask list only (no colour on these controls,
                    % as in Python)
                    color_custom_detector_table_label(app.CustomDetectorTable.Selection, user_data.Color)
                    
                    % Enable/Disable UI
                    set([app.CustomDetectorMirror; ...
                         app.CustomDetectorIntraMask; ...
                         app.CustomDetectorRotationStep; ...
                         app.CustomDetectorTranspose], ...
                        {"Enable"},{0;0;1;1})
                    
                    equ = "";
                    
                    switch user_data.Type
                        case "Circle"
                            app.CustomDetectorMirror.Enable = "on";
                            app.CustomDetectorIntraMask.Enable = app.CustomDetectorMirror.Value;
                        
                        case "Wedge"
                            app.CustomDetectorMirror.Enable = "on";
                        
                        case {"Grid","GridNoCenter"}
                            app.CustomDetectorIntraMask.Enable = "on";
                        
                        case "Bandpass"
                            % a ring: nothing to flip or transpose
                            set([app.CustomDetectorFlipHorizontal app.CustomDetectorFlipVertical ...
                                 app.CustomDetectorTranspose], "Enable", "off")

                        case "Polygon"
                        
                        case "File"
                            % Allow transpose/rotate 90° if diffraction
                            % image is square
                            app.CustomDetectorTranspose.Enable = all(app.core.dataset_parameters.n_pixels == app.core.dataset_parameters.n_pixels(1));
                            set(app.CustomDetectorRotationStep, ...
                                "Value", 180 - all(app.core.dataset_parameters.n_pixels == app.core.dataset_parameters.n_pixels(1))*90, ...
                                "Enable", "off");
                        
                        case "Math"
                            equ = user_data.Math;
                    end
                    
                    % Put formula on Math UI
                    app.core.SettingsApp.MathFormula.Value = equ;
                end
            end

            % Function to draw annotations
            function ROI = drawCDROI(id, roi_type, template)
                % parameters
                r0 = app.TransBeamR.Value;
                xmin = 0;
                xmax = app.core.dataset_parameters.n_pixels(1)+1;
                ymin = 0;
                ymax = app.core.dataset_parameters.n_pixels(2)+1;

                % Initial values
                p1 = [];
                r1 = [];
                p2 = [];
                r2 = [];
                index = double(char(id)) - 64;
                sequence = index(end);
                if numel(index) == 2
                    sequence = 26*index(1) + index(2);
                end
                color = hsv2rgb([mod(sequence*0.61803398875, 1), 0.78, 0.86]);
                user_data = struct("ID", id, ...
                                   "Type", roi_type, ...
                                   "Color", color, ...
                                   "Mirrored", app.CustomDetectorMirror.Value, ...
                                   "IntraMask", app.CustomDetectorIntraMask.Value, ...
                                   "Inverted", app.CustomDetectorInvert.Value);

                replacing = isfield(app.core.annotations.Custom, id);
                if replacing || nargin == 3
                    if replacing
                        ROI = app.core.annotations.Custom.(id);
                    else
                        ROI = template;
                    end
                    user_data = ROI{1}.UserData;
                    if ~replacing
                        user_data.ID = id;              % a copy keeps the color
                        if isfield(user_data, "Move")
                            user_data = rmfield(user_data, "Move");
                        end
                    end

                    if isprop(ROI{1}, "Position")
                        p1 = ROI{1}.Position;
                    end
                    
                    if isprop(ROI{1}, "Center")
                        p1 = ROI{1}.Center;
                        r1 = ROI{1}.Radius;
                    end

                    if isprop(ROI{2}, "Position")
                        p2 = ROI{2}.Position;
                    end
                    
                    if isprop(ROI{2}, "Center")
                        p2 = ROI{2}.Center;
                        r2 = ROI{2}.Radius;
                    end
                    
                    if replacing
                        delete(ROI{1});
                        delete(ROI{2});
                        delete(ROI{3});
                    end
                end

                % Draw ROIs
                ROI = cell(3,1);
                switch roi_type
                    case "Circle"
                        % Initial disk identical to the central beam
                        if isempty(p1)
                            p1 = b0;
                            r1 = r0;
                        end
                        
                        % draw main circle
                        ROI{1} = drawcircle(app.core.image_axes.Diffraction, ...
                                            "Center", p1, ...
                                            "Radius", r1);

                        % draw mirrored circle if enabled by user
                        if user_data.Mirrored
                            axis0 = b0;
                            if isfield(user_data, "Axis") && ~isempty(user_data.Axis)
                                axis0 = user_data.Axis;
                            end
                            ROI{2} = drawcircle(app.core.image_axes.Diffraction, ...
                                                "Center", -p1+2*axis0, ...
                                                "Radius", r1, ...
                                                "InteractionsAllowed", "none");
                        end

                        % set parameters
                        set([ROI{1} ROI{2}], ...
                            "FaceAlpha", 0, ...
                            "FaceSelectable", 0, ...
                            "DrawingArea", "unlimited");
                    
                    case {"Grid","GridNoCenter"}
                        % draw pair of apertures with starting size of transmitted disk
                        if isempty(p2)
                            p1 = b0 + [xmax-xmin 0]/4;
                            p2 = b0 + [0 ymax-ymin]/4;
                            r1 = r0;
                        end

                        % draw two circles for basis vectors
                        ROI{1} = drawcircle(app.core.image_axes.Diffraction, ...
                                            "Center", p1, ...
                                            "Radius", r1);

                        ROI{2} = drawcircle(app.core.image_axes.Diffraction, ...
                                            "Center", p2, ...
                                            "Radius", r1);

                        % set parameters
                        set([ROI{1} ROI{2}], ...
                            "FaceAlpha", 0, ...
                            "FaceSelectable", 0, ...
                            "DrawingArea", "unlimited")
                    
                    case "Bandpass"
                        % draw two circles for the user to resize, centered on the optic axis
                        if isempty(r2)
                            p1 = b0;
                            r1 = r0;
                            r2 = (xmax-xmin)/4 + r0/2;
                        end

                        % draw inner and outer circles of the band-pass
                        ROI{1} = drawcircle(app.core.image_axes.Diffraction, ...
                                            "Center", p1, ...
                                            "Radius",r1);

                        ROI{2} = drawcircle(app.core.image_axes.Diffraction, ...
                                            "Center", p1, ...
                                            "Radius", r2);

                        % set parameters
                        set([ROI{1} ROI{2}], ...
                            "FaceAlpha", 0, ...
                            "DrawingArea", "unlimited", ...
                            "FaceSelectable", false);

                        % draw a filled polygon between the two circles
                        % that the user cannot interact with, just for
                        % reference
                        ROI{3} = drawpolygon(app.core.image_axes.Diffraction, ...
                                             "Position", [ROI{1}.Vertices;ROI{2}.Vertices], ...
                                             "InteractionsAllowed", "none", ...
                                             "EdgeAlpha", 0, ...
                                             "FaceSelectable", false);
                    
                    case "Wedge"
                        % give polygon temporary set of points, keep
                        % invisible. Points will be sorted in move_wedge()
                        if isempty(p2)
                            l = min(app.core.dataset_parameters.n_pixels)/3;
                            p1 = [l l];
                            p2 = [l 2*l];
                        end

                        % draw polygon wedge and a pair of points for user
                        % interaction
                        ROI{3} = drawpolygon(app.core.image_axes.Diffraction, ...
                                             "Position", [p1;p2;b0], ...
                                             "InteractionsAllowed", "none");
                        ROI{1} = drawpoint(app.core.image_axes.Diffraction, "Position",p1);
                        ROI{2} = drawpoint(app.core.image_axes.Diffraction, "Position",p2);
                    
                    case "Polygon"
                        % Preset vertices (scripts and tests): absolute pixel positions in
                        % app.core.tmp_variables.next_polygon are used once instead of drawing by mouse
                        if isempty(p1) && isfield(app.core.tmp_variables, "next_polygon")
                            p1 = app.core.tmp_variables.next_polygon;
                            app.core.tmp_variables = rmfield(app.core.tmp_variables, "next_polygon");
                        end
                        if isempty(p1)
                            enable_windows(app,false);
                            app.core.tmp_variables.drawing = true;
                            finish = onCleanup(@() finish_roi_drawing(app));
                            settle_on_first_show(app, app.core.figures.Diffraction)
                            app.core.figures.Diffraction.Visible = "on";
                            figure(app.core.figures.Diffraction);
                            app.core.figures.Diffraction.UserData.grayout.Visible = "off";

                            ROI{1} = drawpolygon(app.core.image_axes.Diffraction, ...
                                "Color", user_data.Color);
                            p1 = ROI{1}.Position;
                            clear finish

                            % Early return if polygon is not drawn
                            if isempty(p1)
                                delete(ROI{1});
                                ROI = [];
                                return;
                            end

                        else
                            ROI{1} = drawpolygon(app.core.image_axes.Diffraction, ...
                                                 "Position",p1);
                        end

                        ROI{1}.FaceSelectable = false;
                        ROI{2} = drawpolygon(app.core.image_axes.Diffraction, ...
                                             "Position", p1, ...
                                             "EdgeAlpha", 0, ...
                                             "InteractionsAllowed", "none");
                    
                    case "File"
                        % Invisible ROI as placeholder
                        ROI{1} = drawrectangle(app.core.image_axes.Diffraction, ...
                                               "Position", [0 0 xmax+1 ymax+1], ...
                                               "InteractionsAllowed", "none", ...
                                               "EdgeAlpha", 0, ...
                                               "FaceAlpha",0);
                    
                    case "Math"
                        % Invisible ROI as placeholder
                        ROI{1} = drawrectangle(app.core.image_axes.Diffraction, ...
                                               "Position", [0 0 xmax+1 ymax+1], ...
                                               "InteractionsAllowed", "none", ...
                                               "EdgeAlpha", 0, ...
                                               "FaceAlpha",0);

                        if ~isfield(user_data, "Math")
                            user_data.Math = "1";
                        end
                        settings = app.core.SettingsApp;
                        settings.MathFormula.Value = user_data.Math;
                        settings.Settings_Fig.Visible = "on";
                        settings.set_optional_tab(settings.MathTab, true)
                        open_settings_tab(app, settings.MathTab)
                end
                
                % Try to set common properties for all ROI objects
                for i = 1:numel(ROI)
                    if ~any(ishandle(ROI{i}))
                        continue;
                    end

                    % set parameters
                    set(ROI{i}, ...
                        "Color", user_data.Color, ...
                        "Deletable", true, ...
                        "Tag", "Custom "+id, ...
                        "UserData", user_data)
                    
                    % add listeners
                    ROI{i}.UserData.Move = addlistener(ROI{i}, "ROIMoved", @move_custom_ROI);
                    addlistener(ROI{i}, "MovingROI", @move_custom_ROI);
                    addlistener(ROI{i},'ROIClicked', @move_custom_ROI);
                    addlistener(ROI{i}, "DeletingROI", @move_custom_ROI);
                end

                % "Snap to Disk" on the right-click menu of a Circle and of both apertures of a Grid
                if ismember(string(roi_type), ["Circle" "Grid" "GridNoCenter"])
                    for i = 1:(1 + (string(roi_type) ~= "Circle"))
                        add_snap_menu(app, ROI{i}, @() snap_to_disk(id, i))
                        if string(roi_type) ~= "Circle"
                            uimenu(ROI{i}.ContextMenu, "Text", "Fit Lattice", "Tag", "FitLattice", ...
                                   "Tooltip", "Fit the grid to all the diffraction disks that can be seen (place both apertures roughly first)", ...
                                   "MenuSelectedFcn", @(~, ~) fit_lattice(id));
                        end
                    end
                end
            end

            % Function for UI/ROI changes
            % Centre axis of a mask (mirror centre, grid origin, band-pass centre, wedge apex):
            % its own once moved, else the beam centre (as the Python version's CDAxis)
            function ax0 = mask_axis(ROI)
                ud = ROI{1}.UserData;
                if ud.Type == "Bandpass"
                    ax0 = ROI{1}.Center;
                elseif isfield(ud, "Axis") && ~isempty(ud.Axis)
                    ax0 = ud.Axis;
                else
                    ax0 = app.core.center;
                end
            end

            % Show the axis point (free) or remove it, the axis staying where it is (locked)
            function set_axis_free(ROI, free)
                ud = ROI{1}.UserData;
                id = string(ud.ID);
                tag = "Custom " + id + " axis";
                delete(findobj(app.core.image_axes.Diffraction, "Tag", tag))
                free = free && ismember(ud.Type, ["Circle" "Grid" "GridNoCenter" "Bandpass" "Wedge"]);
                ud.AxisFree = free;
                if free && ud.Type ~= "Bandpass"
                    ud.Axis = mask_axis(ROI);
                end
                ROI{1}.UserData = ud;
                if free
                    pt = drawpoint(app.core.image_axes.Diffraction, ...
                                   "Position", mask_axis(ROI), ...
                                   "Color", ud.Color, ...
                                   "Label", "axis", ...
                                   "LabelVisible", "hover", ...
                                   "Deletable", false, ...
                                   "Tag", tag);
                    menu = uicontextmenu(app.core.figures.Diffraction);
                    uimenu(menu, "Text", "Reset to Beam Centre", "Tag", "ResetAxis", ...
                           "Tooltip", "Put the centre axis back on the transmitted beam (the mask moves with it)", ...
                           "MenuSelectedFcn", @(~,~) reset_axis(id));
                    pt.ContextMenu = menu;
                    addlistener(pt, "MovingROI", @(~, evt) move_axis(id, evt.CurrentPosition, evt.EventName));
                    addlistener(pt, "ROIMoved", @(~, evt) move_axis(id, evt.CurrentPosition, evt.EventName));
                end
            end

            % Snap to Disk: centre aperture k of a Circle (1) or Grid (1, 2) on the diffraction disk
            % under it, keeping its radius. The fit starts from the transmitted beam's radius, which
            % every disk shares. Nothing moves when no disk is found; the status line says which.
            function snap_to_disk(id, k)
                ROI = app.core.annotations.Custom.(id);
                fit = fit_disk_at(app, ROI{k}.Center);
                if fit.found
                    ROI{k}.Center = fit.center;
                    move_custom_ROI(ROI{1}, struct("Source", ROI{1}, "EventName", "ROIMoved"));
                end
            end

            % Fit Lattice: a Grid's two vectors are fitted to all the diffraction disks that can be seen
            % (quant4d.fitLattice), starting from its two apertures; their radius stays. The origin moves
            % with an axis point that is shown; else it stays, and the status line says how far the
            % disks' own centre is from it. Nothing moves when no lattice is found.
            function fit_lattice(id)
                ROI = app.core.annotations.Custom.(id);
                base = mask_axis(ROI);
                fig = app.core.figures.Diffraction;
                old_pointer = fig.Pointer;
                fig.Pointer = "watch";
                restore = onCleanup(@() set(fig(isvalid(fig)), "Pointer", old_pointer));
                drawnow nocallbacks
                lat = quant4d.fitLattice(quant4d.internal.gather(app.core.images.Diffraction).', base, ...
                                         ROI{1}.Center, ROI{2}.Center, app.TransBeamR.Value);
                clear restore
                if ~lat.found
                    show_status(app, "No lattice found here")
                    return
                end
                ud = ROI{1}.UserData;
                if isfield(ud, "AxisFree") && ud.AxisFree
                    off_text = "";
                    base = lat.origin;
                    ud.Axis = base;
                    ROI{1}.UserData = ud;
                    set(findobj(app.core.image_axes.Diffraction, "Tag", "Custom " + id + " axis"), "Position", base)
                else
                    off_text = sprintf(", centre %.1f px off", norm(lat.origin - base));
                end
                ROI{1}.Center = base + lat.a;
                ROI{2}.Center = base + lat.b;
                move_custom_ROI(ROI{1}, struct("Source", ROI{1}, "EventName", "ROIMoved"));
                angle_ab = acosd(max(-1, min(1, dot(lat.a, lat.b)/(norm(lat.a)*norm(lat.b)))));
                show_status(app, sprintf("Lattice fitted: %.2f and %.2f px, %.1f%s (%d disks%s)", ...
                    norm(lat.a), norm(lat.b), angle_ab, char(176), size(lat.disks, 1), off_text))
            end

            % The axis point was dragged: grids and wedges move with it (keeping their shape), the
            % band-pass is centred on it, a circle keeps its place (only its mirror moves)
            function move_axis(id, new, event_name)
                ROI = app.core.annotations.Custom.(id);
                shift_mask(ROI, new, new - mask_axis(ROI));
                move_custom_ROI(ROI{1}, struct("Source", ROI{1}, "EventName", event_name));
            end

            function shift_mask(ROI, new, delta)
                ud = ROI{1}.UserData;
                switch ud.Type
                    case "Bandpass"
                        set([ROI{1} ROI{2}], "Center", new);
                    case {"Grid", "GridNoCenter"}
                        ROI{1}.Center = ROI{1}.Center + delta;
                        ROI{2}.Center = ROI{2}.Center + delta;
                    case "Wedge"
                        ROI{1}.Position = ROI{1}.Position + delta;
                        ROI{2}.Position = ROI{2}.Position + delta;
                end
                if ud.Type ~= "Bandpass"
                    ud.Axis = new;
                    ROI{1}.UserData = ud;
                end
            end

            % Back to the beam centre: the mask moves as if its axis were dragged there, and the
            % axis follows the beam again
            function reset_axis(id)
                ROI = app.core.annotations.Custom.(id);
                shift_mask(ROI, app.core.center, app.core.center - mask_axis(ROI));
                ud = ROI{1}.UserData;
                if ud.Type ~= "Bandpass"
                    ud.Axis = [];
                    ROI{1}.UserData = ud;
                end
                pt = findobj(app.core.image_axes.Diffraction, "Tag", "Custom " + id + " axis");
                if ~isempty(pt)
                    pt.Position = app.core.center;
                end
                move_custom_ROI(ROI{1}, struct("Source", ROI{1}, "EventName", "ROIMoved"));
            end

            function move_custom_ROI(source, event)
                debug_time = tic;
                
                if strcmp(event.EventName, "DeletingROI")
                    row = find(app.CustomDetectorTable.Data.ID == source.UserData.ID, 1);
                    if ~isempty(row)
                        app.CustomDetectorTable.Selection = row;
                        custom_detector_callbacks(app, struct("Source",app.CustomDetectorDeleteMask, ...
                            "DeletingAnnotation",source));
                    end
                    return;
                end

                % Clear diffraction mask and real images if empty source; early return
                if isempty(source)
                    plot_custom_mask(event, []);
                    return;
                end

                % Retrieve ROIs of the current interacted-with
                ROI = app.core.annotations.Custom.(replace(source.Tag, "Custom ",""));
                user_data = ROI{1}.UserData;

                % Change selected mask based on the one the user is interacting with
                if isempty(app.CustomDetectorTable.Selection) || ...
                        app.CustomDetectorTable.Data.ID(app.CustomDetectorTable.Selection) ~= user_data.ID
                    app.CustomDetectorTable.Selection = find(app.CustomDetectorTable.Data.ID == user_data.ID);
                    update_custom_detector_UI();
                end

                if ~update_custom_mask(string(user_data.ID), event, true)
                    return
                end

                % Math masks that use this mask follow it
                if app.core.SettingsApp.to_update_image(event) || is_static_event(app, event)
                    update_math_masks(string(user_data.ID), event)
                end

                plot_custom_mask(event, user_data.ID)
                debug_toc(app, event, "", debug_time)
            end

            % Every mask is made again when the beam centre has moved since the last time: mirrors,
            % grids and wedges are laid out from it
            function follow_beam(event)
                key = {app.core.center, app.core.dataset_parameters.n_pixels};
                if isfield(app.core.previous_values, "custom_beam") && ...
                        isequal(app.core.previous_values.custom_beam, key)
                    return
                end
                app.core.previous_values.custom_beam = key;
                chosen = ROI;              % (update_custom_mask uses the same variable)
                rows = app.CustomDetectorTable.Data;
                drawn = reshape(string(rows.ID(rows.Type ~= "Math")), 1, []);
                for name = drawn
                    update_custom_mask(name, event, false);
                end
                update_math_masks(drawn, event)
                ROI = chosen;
            end

            % Evaluate the Math masks that use the masks `changed` again, directly or through
            % other Math masks
            function update_math_masks(changed, event)
                rows = app.CustomDetectorTable.Data;
                if ~any(rows.Type == "Math") || ~isfield(app.core.masks, "Custom")
                    return
                end
                formulas = strings(1, height(rows));
                for row_index = reshape(find(rows.Type == "Math"), 1, [])
                    member = app.core.annotations.Custom.(rows.ID(row_index));
                    formulas(row_index) = string(member{1}.UserData.Math);
                end
                for name = quant4d.internal.dependentMasks(string(rows.ID), formulas, changed)
                    if isfield(app.core.masks.Custom, name)        % (else not evaluated yet)
                        update_custom_mask(name, event, false);
                    end
                end
            end

            % Make one mask from its ROIs or formula and store it.
            %
            % `selected`: it is the selected mask, whose positions go to the Details Table and whose
            % formula comes from the Math tab. Without it nothing but the mask and its outline
            % changes, and a formula that fails leaves the mask as it was, without a message.
            %
            % Returns false if a formula failed
            function done = update_custom_mask(mask_id, event, selected)
                done = false;
                ROI = app.core.annotations.Custom.(mask_id);
                user_data = ROI{1}.UserData;
                ax0 = mask_axis(ROI);      % mirror centre, grid origin, wedge apex

                % Get position etc from ROI
                p1 = [];
                r1 = [];
                p2 = [];
                r2 = [];
                p1t = [];
                p2t = [];

                if isprop(ROI{1}, "Position")
                    p1 = ROI{1}.Position;
                end

                if isprop(ROI{1}, "Radius")
                    p1 = ROI{1}.Center;
                    r1 = ROI{1}.Radius;
                end

                % Types with significant 2nd ROI
                if ismember(user_data.Type, ["Grid"; "GridNoCenter"; "Bandpass"; "Wedge"])
                    if isprop(ROI{2}, "Position")
                        p2 = ROI{2}.Position;
                    end

                    if isprop(ROI{2}, "Radius")
                        p2 = ROI{2}.Center;
                        r2 = ROI{2}.Radius;
                    end
                end

                % Update Detail Table with coordinate options, with maybe reduced calculation policy
                if selected && (is_static_event(app, event) || app.CalculationPolicy == 2)
                    if ~isempty(p1)
                        p1t = p1(:, 1:2);
                    end

                    if ~isempty(p2)
                        p2t = p2(:, 1:2);
                    end

                    xyt = ([p1t; p2t] - app.core.center_rel)*app.core.diff_scale;

                    if app.DetectorCoordinateSystem.Value == "Polar"
                        xyt = [sqrt(sum(xyt.^2, 2)), mod(atan2d(xyt(:, 2), xyt(:, 1)), 360)];
                    end

                    app.CustomDetectorDetailsTable.Data = [xyt, [r1;r2]*app.core.diff_scale];
                end

                % Diffraction image size limits
                xmin = 0;
                xmax = app.core.dataset_parameters.n_pixels(1)+1;
                ymin = 0;
                ymax = app.core.dataset_parameters.n_pixels(2)+1;

                switch user_data.Type
                    case "Circle"
                        % Make mask from current detector objects
                        mask = createMask(ROI{1}, app.core.image_displays.Diffraction)';

                        if user_data.Mirrored
                            % update circle{2} location
                            ROI{2}.Center = 2*ax0 - p1;
                            ROI{2}.Radius = r1;

                            % Mask of mirrored circle
                            mask2 = createMask(ROI{2}, app.core.image_displays.Diffraction)';

                            switch user_data.IntraMask
                                case "Additive"
                                    mask = mask + mask2;

                                case "Union"
                                    mask = mask | mask2;

                                case "Intersection"
                                    mask = mask & mask2;
                            end
                        end

                    case {"Grid", "GridNoCenter"}
                        % Either from ROI{1} or ROI{2}
                        if isprop(event, "CurrentRadius")
                            r1 = event.CurrentRadius;
                        end

                        % Sync radii of both ROIs
                        ROI{1}.Radius = r1;
                        ROI{2}.Radius = r1;

                        
                        % max # of repeats (anything larger gets laggy)
                        nRep = 100;
                        
                        % Find position of all circles in the grid
                        [repsy, repsx] = meshgrid(-nRep:nRep);
                        reps = [reshape(repsx,[],1), reshape(repsy,[],1)];

                        % if "GridNoCenter" remove all even repeats to
                        % ignore transmitted beam and equivalents
                        if strcmp(user_data.Type, "GridNoCenter")
                            reps(all(mod(reps,2) == 0,2) | all(mod(reps,2) == 1,2),:) = [];
                        end
                        
                        % apply basis vectors to each circle
                        reps = reps*([p1; p2]-ax0) + ax0;
                        
                        % Remove duplicates within single precision
                        reps = uniquetol(reps,eps("single"),"ByRows",true);

                        % filter out any grid points outside the diffraction pattern
                        reps(reps(:,1) < -r1 | ...
                             reps(:,2) < -r1 | ...
                             reps(:,1) > xmax+r1 | ...
                             reps(:,2) > ymax+r1, :) = [];
                        
                        % Draw circles for grid
                        delete(ROI{3})
                        ROI{3} = viscircles(app.core.image_axes.Diffraction, ...
                                            reps, r1+reps(:,1)*0, ...
                                            "EnhanceVisibility", false, ...
                                            "Color", user_data.Color);

                        % Copy properties
                        ROI{3}.Tag = ROI{1}.Tag;
                        ROI{3}.Visible = ROI{1}.Visible;
                        
                        % Make mask from current detector grid
                        [ygrid,xgrid] = meshgrid(1:app.core.dataset_parameters.n_pixels(2), 1:app.core.dataset_parameters.n_pixels(1));
                        mask = reshape(sum(sqrt((xgrid(:)-reps(:,1)').^2+(ygrid(:)-reps(:,2)').^2) <= r1, 2), app.core.dataset_parameters.n_pixels);

                        switch user_data.IntraMask
                            case "Additive"

                            case "Union"
                                mask = logical(mask);

                            case "Intersection"
                                mask = mask > 1;
                        end

                    case "Bandpass"
                        % Sync centers if moved
                        if isprop(event, "CurrentCenter")
                            p1 = event.CurrentCenter;
                            set_external_source(app, event,[ROI{1}, ROI{2}],"Center",p1)
                        end

                        % Generate mask
                        pos = [ROI{2}.Vertices; ROI{1}.Vertices];
                        ROI{3}.Position = pos;
                        mask = createMask(ROI{3}, app.core.image_displays.Diffraction)';
                        
                        % Invert only ROI appearance here
                        if user_data.Inverted
                            ROI{3}.Position = [pos;
                                               [xmax, pos(end,2);
                                                xmax, ymax;
                                                xmin, ymax;
                                                xmin, ymin;
                                                xmax, ymin;
                                                xmax, pos(end,2)] ...
                                               ];
                        end

                    case "Wedge"
                        % Get polar degrees of the two Point ROIs in `dp`, and sort as `dp(1)` < `dp(2)`
                        dp = [p1;p2] - ax0;
                        dp = sort(mod(atan2d(dp(:,2), dp(:,1)), 360));

                        % Make sure the in-between angle < 180
                        if dp(2)-dp(1) > 180
                            dp = [dp(2) dp(1)+360];
                        end

                        % `d1` & `d2` are for degrees of vertices of the two symmetric sectors, `dp` as initials
                        d1 = dp;
                        d2 = dp + 180;

                        % Extra logics for inverted/mirrored mask
                        if user_data.Inverted
                            d1 = [dp(2) dp(1)+360];
                        end

                        if user_data.Inverted && user_data.Mirrored
                            d1 = [dp(2) dp(1)+180];
                            d2 = [dp(2)+180 dp(1)+360];
                        end

                        % Insert diagonal degrees to cover the corners
                        cnr = 45:90:720;
                        d1 = [d1(1), cnr(cnr >= d1(1) & cnr <= d1(2)), d1(2)];
                        d2 = [d2(1), cnr(cnr >= d2(1) & cnr <= d2(2)), d2(2)];
                        
                        % Ignore `d2` for single-sided mask, then convert to
                        % X/Y and insert the center [0 0] as starting point
                        if user_data.Mirrored
                            d = [d1 fliplr(d2)]';
                        else
                            d = d1';
                        end

                        ROI{3}.Position = [0 0; 2*max(ymax,xmax).*[cosd(d) sind(d)]] + ax0;
                        
                        % Generate mask
                        mask = createMask(ROI{3}, app.core.image_displays.Diffraction)';
                        
                        % Extra inversion, because it'll be inverted universally at the end
                        if user_data.Inverted
                            mask = 1 - mask;
                        end

                    case "Polygon"
                        % Invert only ROI appearance here
                        if user_data.Inverted
                            endPt = p1(end,:);
                            endPtAng = atan2d(endPt(2) - b0(2), endPt(1) - b0(1));
                            
                            if endPtAng < 135 && endPtAng >= 45
                                % top edge
                                corners = [endPt;endPt(1),ymax; xmax,ymax; xmax,ymin; xmin,ymin; xmin,ymax; endPt(1),ymax;endPt];
                            
                            elseif endPtAng < 45 && endPtAng >= -45
                                % right edge
                                corners = [endPt;xmax,endPt(2); xmax,ymax; xmin,ymax; xmin,ymin; xmax,ymin; xmax,endPt(2);endPt];
                            
                            elseif endPtAng < -45 && endPtAng >= -135
                                % bottom edge
                                corners = [endPt;endPt(1),ymin; xmin,ymin; xmin,ymax; xmax,ymax; xmax,ymin; endPt(1),ymin;endPt];
                            
                            else
                                % left edge
                                corners = [endPt;xmin,endPt(2); xmin,ymax; xmax,ymax; xmax,ymin; xmin,ymin; xmin,endPt(2);endPt];
                            end
                            pos2 = [corners;p1];
                            faceAlpha = 0;
                        else
                            pos2 = p1;
                            faceAlpha = 0.2;
                        end

                        % update poly2 points and faceAlpha for both. set max alpha to 0.2
                        ROI{1}.FaceAlpha = faceAlpha;
                        ROI{2}.FaceAlpha = 0.2 - faceAlpha;
                        ROI{2}.Position = pos2;
                        
                        % generate mask
                        mask = createMask(ROI{1}, app.core.image_displays.Diffraction)';

                    case "File"
                        % Start from the un-inverted imported mask; it is inverted once,
                        % with every other type, at the end. (This branch used to invert and
                        % store the mask, so the common inversion below undid it again.)
                        if ~isfield(app.core.masks, "CustomFile") || ~isfield(app.core.masks.CustomFile, user_data.ID)
                            app.core.masks.CustomFile.(user_data.ID) = app.core.masks.Custom.(user_data.ID);
                        end
                        mask = app.core.masks.CustomFile.(user_data.ID);
                        
                        % Boundaries are drawn around what the detector actually uses
                        shown = mask;
                        if user_data.Inverted
                            shown = max(shown,[], "all") - shown;
                        end
                        
                        delete(ROI{2})
                        
                        % Draw boundaries of imported file mask
                        try
                            visb = visboundaries(app.core.image_axes.Diffraction, ...
                                                 bwboundaries(shown'), ...
                                                 "Color", user_data.Color, ...
                                                 "EnhanceVisibility", 0);

                            % If some boundary is drawn, copy properties
                            if ~isempty(visb)
                                visb.Tag = ROI{1}.Tag;
                                visb.Visible = ROI{1}.Visible;
                                ROI{2} = visb;
                            end
                        catch
                        end

                    case "Math"
                        message = strings(0);
                        
                        % Get/Store formula
                        if selected
                            equ0 = string(strjoin(app.core.SettingsApp.MathFormula.Value));
                            ROI{1}.UserData.Math = equ0;
                        else
                            equ0 = string(user_data.Math);
                        end
                        
                        % Extract "A" "AB" etc
                        ms = unique(string(regexp(equ0, "\<[A-Z]+\>", "match")));

                        ids = string(fieldnames(app.core.annotations.Custom));
                        
                        % Existing IDs and Unknown IDs
                        unk = setdiff(ms,ids);
                        
                        % Check IDs
                        if numel(unk)
                            message(end + 1) = sprintf("Unknown IDs: %s !", strjoin(unk, ", "));
                        end
                        
                        if ismember(user_data.ID, ms)
                            message(end + 1) = sprintf("Self ID (%s) encountered!", user_data.ID);
                        end
                        
                        % Evaluate with Quant4D's own parser (it used to go to eval, which ran
                        % whatever was typed); see quant4d.evalMaskFormula
                        if isempty(message)
                            mask_t = [];
                            try
                                mask_t = quant4d.evalMaskFormula(equ0, app.core.masks.Custom);
                                mask = zeros(app.core.dataset_parameters.n_pixels) + mask_t;
                            catch ME
                                message(end + 1) = string(ME.message);
                                % Check result size
                                if ~isempty(mask_t)
                                    message(end + 1) = sprintf("Resulted mask size is %d×%d (X×Y).", size(mask_t));
                                end
                            end
                        end

                        % Check real/complex
                        if isempty(message) && ~isreal(mask)
                            message(end + 1) = sprintf("Resulted mask is a complex array!");
                        end
                        
                        % Early return if any error
                        if ~isempty(message)
                            if selected
                                notification_dialog(app, ...
                                                    "warn", ...
                                                    "Calculation failed!" + sprintf("\n%s",message), ...
                                                    "Evaluation Failed");
                            end
                            return
                        end

                        delete(ROI{2})
                        
                        % Draw boundaries of calculated mask
                        try
                            visb = visboundaries(app.core.image_axes.Diffraction, ...
                                                 bwboundaries(mask'), ...
                                                 "Color", user_data.Color, ...
                                                 "EnhanceVisibility",0);

                            % If some boundary is drawn, copy properties
                            if ~isempty(visb)
                                visb.Tag = ROI{1}.Tag;
                                visb.Visible = ROI{1}.Visible;
                                ROI{2} = visb;
                            end
                        catch
                        end
                end

                % bring ROIs of the selected mask to the front
                for i_ROI = 3:-1:1
                    if selected && ismethod(ROI{i_ROI},'bringToFront')
                        bringToFront(ROI{i_ROI});
                    end
                end
                
                % Assign the created ROIs back to the global handle
                app.core.annotations.Custom.(user_data.ID) = ROI;
                
                % Invert mask
                if user_data.Inverted
                    mask = max(mask,[], "all") - mask;
                end
                
                % Store mask
                app.core.masks.Custom.(user_data.ID) = mask;

                % Store color mix mask
                if strcmp(app.CustomDetectorInterMask.Value, "Color Mix")
                    app.core.masks.CustomColor.(user_data.ID) = mask.*reshape(app.core.annotations.Custom.(user_data.ID){1}.Color,[1 1 3]);
                end
                done = true;
            end

            function plot_custom_mask(event, id)
                debug_time = tic;
                % Whether to update images
                if app.core.SettingsApp.to_update_image(event)
                    % start with a clear mask
                    custom_mask = zeros(app.core.dataset_parameters.n_pixels, app.core.dataset_parameters.data_type);
                    
                    % Go through all enabled AND non-zero-weighting masks; add/intersect them accordingly
                    cds = app.CustomDetectorTable.Data(app.CustomDetectorTable.Data.Enable & app.CustomDetectorTable.Data.Weight, :);
                    % A new Math row has no mask until its formula is evaluated.
                    if isfield(app.core.masks, "Custom") && isstruct(app.core.masks.Custom)
                        cds = cds(ismember(cds.ID, fieldnames(app.core.masks.Custom)), :);
                    else
                        cds = cds([], :);
                    end

                    % exit if there are no custom masks
                    if isempty(cds)
                        app.core.images.DiffractionMask = custom_mask;
                        app.core.masks.CustomColorMix = [];
                        app.core.masks = rmfield(app.core.masks,"CustomColorMix");
                        app.core.images.Real = zeros(app.core.dataset_parameters.n_frames, app.core.dataset_parameters.data_type);
                        plot_all_patterns(app, event)
                        return
                    end

                    % split masks by color if in "Color Mix" mode
                    if strcmp(app.CustomDetectorInterMask.Value, "Color Mix")
                        color_masks = zeros([height(cds),prod(app.core.dataset_parameters.n_pixels)],app.core.dataset_parameters.data_type);
                        app.core.masks.CustomColorMix = zeros([prod(app.core.dataset_parameters.n_pixels) 3],app.core.dataset_parameters.data_type);
                        color_mix_list = zeros([3 height(cds)]);
                    end

                    for i = 1:height(cds)
                        selection = cds(i, :);
                        maski = app.core.masks.Custom.(selection.ID)*selection.Weight;
                        switch app.CustomDetectorInterMask.Value
                            case "Additive"
                                custom_mask = custom_mask + maski;

                            case "Current-only"
                                if strcmp(selection.ID,id)
                                    custom_mask = maski;
                                end

                            case "Intersection"
                                if i == 1
                                    custom_mask = maski;
                                else
                                    custom_mask = custom_mask & maski;
                                end

                            case "Union"
                                custom_mask = custom_mask | maski;

                            case "Color Mix"
                                color_masks(i,:) = maski(:);
                                color_mix_list(:,i) = app.core.annotations.Custom.(selection.ID){1}.UserData.Color;
                                custom_mask = custom_mask | maski;
                        end
                    end

                    % Update images if the mask actually changed OR not a changing event
                    if ~isequal(app.core.images.DiffractionMask, custom_mask) || is_static_event(app, event)
                        app.core.images.DiffractionMask = custom_mask;
                        app.core.images.Real = gather(reshape(reshape(custom_mask,1,[])*app.core.data, app.core.dataset_parameters.n_frames));
                        
                        if strcmp(app.CustomDetectorInterMask.Value, "Color Mix")
                            app.core.masks.CustomColorMix = permute(reshape((color_mix_list*color_masks)',[app.core.dataset_parameters.n_pixels 3]),[2 1 3]);
                            app.core.images.RealColorMix = permute(gather(rescale(reshape((color_mix_list*color_masks*app.core.data)',[app.core.dataset_parameters.n_frames 3]))), [2 1 3]);
                        end

                    end

                    plot_all_patterns(app, event)
                end
                debug_toc(app, event, "", debug_time)
            end

        end

        % Button pushed function: UpdateImages
        function update_images(app, event)
            switch app.Mode.Value
                case "Preview"
                    preview_callbacks(app, event)
                case "Alignment"
                    transmitted_beam_callbacks(app, event)
                case {"Annular", "CoM", "DPC"}
                    annular_detector_callbacks(app, event)
                case "Virtual"
                    virtual_aperture_callbacks(app, event)
                case "Custom"
                    custom_detector_callbacks(app, event)
            end

            if app.Mode.Value ~= "Preview"
                realspace_ROI_callbacks(app, event)
            end
        end

        % Menu selected function: ResetQuant4DMenu
        function reset_Quant4D(app, event)
            % Function to revert all UI properties to their initial state
            % and unload all data from RAM and the GPU, if used.
            % 
            % Parameters:
            %    app (Quant4D)
            %    event (event.EventData)
            %
            % Returns:
            %    None

            % A state like just start-up without import
            unload_data(app)
            mock_UI_callbacks(app, app.Mode, "Preview")
        end

        % Button pushed function: ModeMenuButton
        function open_header_menu(app, event)
            button = event.Source;
            bounds = getpixelposition(button, true);
            open(button.ContextMenu, round(bounds(1)), round(bounds(2) - 1))
        end

        % Menu selected function: DetectorAlignmentMenu, 
        % ...and 6 other components
        function detector_menu_selected(app, event)
            mode = extractAfter(string(event.Source.Tag), "DetectorMode");
            select_detector_mode(app, mode)
        end

        % Button pushed function: EmptyDatasetImport
        function open_empty_dataset_import(app, event)
            mock_UI_callbacks(app, app.ShowImportWindow)
        end

        % Button pushed function: BrightnessButton
        function open_display_settings(app, event)
            open_settings_tab(app, app.core.SettingsApp.DisplayTab)
        end

        % Menu selected function: AboutQuant4DMenu, AutoSaveImagesMenu, 
        % ...and 18 other components
        function main_menu_selected(app, event)
            settings = app.core.SettingsApp;
            switch event.Source
                case app.ImportDatasetMenu
                    mock_UI_callbacks(app, app.ShowImportWindow)
                case app.SwapDatasetMenu
                    open_swap_import(app)
                case {app.SwapByteOrderMenu, app.SwapDiffractionXYMenu, app.SwapRealspaceXYMenu}
                    settings.dataset_options_callbacks(event)
                case app.SaveImagesMenu
                    mock_UI_callbacks(app, app.ShowSaveWindow)
                case app.AutoSaveImagesMenu
                    app.core.ExportApp.save_callbacks(struct("Source", app.AutoSaveImage, "EventName", "ButtonPushed"))
                case app.QuitMenu
                    close(app.Quant4D_Fig)
                case app.PreferencesMenu
                    open_settings_tab(app, settings.SettingsTabGroup.SelectedTab)
                case app.DatasetInfoMenu
                    open_settings_info(app)
                case {app.CalculationActiveMenu, app.CalculationReducedMenu, app.CalculationPassiveMenu}
                    if event.Source.Checked
                        return
                    end
                    app.CalculationPolicy = str2double(event.Source.Tag);
                    for item = reshape(app.CalculationPolicyMenu.Children, 1, [])
                        item.Checked = item == event.Source;
                    end
                    if app.CalculationPolicy > 0
                        mock_UI_callbacks(app, app.UpdateImages)
                    end
                case app.CustomApertureMathsMenu
                    if ~app.CustomApertureMathsMenu.Enable || app.Mode.Value ~= "Custom"
                        return
                    end
                    if any(app.CustomDetectorTable.Data.Type == "Math")
                        open_settings_tab(app, settings.MathTab)
                    else
                        custom_detector_callbacks(app, struct("Source", app.CustomDetectorNewMath, "EventName", "ButtonPushed"))
                    end
                case app.UpdateAllImagesMenu
                    mock_UI_callbacks(app, app.UpdateImages)
                case app.ShowAllImagesMenu
                    for id = reshape(mode_image_ids(app), 1, [])
                        window = app.core.figures.(id);
                        keep_window_on_screen(app, window)
                        window.Visible = "on";
                    end
                    figure(app.Quant4D_Fig)
                case app.HideAllImagesMenu
                    set(app.core.ui_groups.image_figures, "Visible", "off")
                    figure(app.Quant4D_Fig)
                case app.Quant4DHelpMenu
                    web("https://quant4d-matlab.readthedocs.io/en/latest/", "-browser");
                case app.AboutQuant4DMenu
                    xml = fileread(fullfile(fileparts(mfilename("fullpath")), "Quant4D.xml"));
                    version = regexp(xml, "<Version>([^<]+)</Version>", "tokens", "once");
                    uialert(app.Quant4D_Fig, ...
                        "Quant4D " + string(version{1}) + newline + "4D-STEM analysis by Bryan D Esser", ...
                        "About Quant4D", "Icon", "info");
                case app.debugShowAllVariablesMenu
                    showing = ~logical(event.Source.Checked);
                    settings.show_variables_window(showing)     % a window of its own
                    event.Source.Checked = showing;
                    if showing
                        settings.variable_viewer(event)
                        figure(settings.VariablesWindow)
                    end
            end
        end

        % Menu selected function: ShowCenterofMassXMenu, 
        % ...and 11 other components
        function image_menu_selected(app, event)
            window = app.core.figures.(event.Source.Tag);
            note_window_choice(app, event.Source.Tag, window.Visible ~= "on")
            if window.Visible == "on"
                window.Visible = "off";
            else
                keep_window_on_screen(app, window)
                window.Visible = "on";
                figure(window)
            end
        end

        % Menu selected function: DarkMenu, LightMenu, MatchSystemMenu
        function theme_menu_selected(app, event)
            mode = string(event.Source.Tag);
            apply_main_theme(app, mode)
            setpref("Quant4D", "Theme", mode)
        end

        % Menu selected function: EnableallUIsMenu, RecoverUIMenu
        function enable_all_UI(app, event)
            % Context menu item to re-enable all UI elements. Mostly used
            % for debugging. 
            % 
            % Parameters:
            %    app (Quant4D)
            %    event (event.EventData)
            %
            % Returns:
            %    None

            if isfield(app.core.tmp_variables, "progress_dialog")
                progress = app.core.tmp_variables.progress_dialog;
                if isa(progress, "handle") && isscalar(progress) && isvalid(progress)
                    delete(progress)
                end
                app.core.tmp_variables.progress_dialog = [];
            end
            app.core.tmp_variables.drawing = false;
            refresh_enabled_windows(app)
        end

        % Menu selected function: Test1Menu
        function test1(app, event)
            % User editable function for debugging. 
            % 
            % Parameters:
            %    app (Quant4D)
            %    event (event.EventData)
            %
            % Returns:
            %    None

            arrange_workspace(app)
        end

        % Menu selected function: Test2Menu
        function test2(app, event)
            % User editable function for debugging. 
            % 
            % Parameters:
            %    app (Quant4D)
            %    event (event.EventData)
            %
            % Returns:
            %    None

            % Can be used for debugging or interfacing with internal data.
            % Add a breakpoint on the line below, run the program, then
            % right click on the "Import" button and select Test2
            fprintf("");
        end

        % Close request function: Quant4D_Fig
        function close_function(app, event)
            % Function called to ensure that all figure windows and any
            % progress dialogs are closed when the app exits.
            % 
            % Parameters:
            %    app (Quant4D)
            %    event (event.EventData)
            %
            % Returns:
            %    None

            % ask first, as the Python app does (a cancelled close leaves everything as it was)
            if ~confirm_quit(app)
                return
            end

            % last autosave of the analysis, and the autosave and undo timers
            try autosave_session(app); catch; end
            try stop(app.background_timers); delete(app.background_timers); catch; end

            % close the progress bar if its open
            try delete(app.core.tmp_variables.progress_dialog);catch;end
            % and the Debug > Show All Variables window, which is not one of the image figures
            try delete(app.core.SettingsApp.VariablesWindow); catch; end

            % make sure all figures are closed after the app is closed

            try figs = app.core.ui_groups.image_figures; catch; figs =[]; end
            delete(app);
            
            for ii = 1:numel(figs)
                try close(figs(ii)); catch; end
            end
            clear figs;

            % remove `app` from base workspace as it is no longer valid
            evalin('base', 'clear app')
        end

        % Value changed function: AnnularStep, DetectorCoordinatePosition, 
        % ...and 1 other component
        function detector_coordinates_callbacks(app, event)
            app.core.SettingsApp.detector_coordinates_callbacks(event)
        end

        % Menu selected function: SaveVecMenu
        function first_moment(app, event)
            app.core.SettingsApp.first_moment(event)
        end

        % Callback function: ReimportMenu, ShowImportWindow
        function import_callbacks(app, event)
            app.core.ImportApp.import_callbacks(event)
        end

        % Button pushed function: AutoSaveImage, ShowSaveWindow
        function save_callbacks(app, event)
            app.core.ExportApp.save_callbacks(event)
        end

        % Value changed function: ShowDiffractionMaskWindow, 
        % ...and 2 other components
        function show_window(app, event)
            app.core.SettingsApp.show_window(event)
        end
    end

    % App creation
    methods (Access = public)

        % Construct app
        function app = Quant4D(varargin)
            app = app@matlab.apps.App(varargin{:});

            if nargout == 0
                clear app
            end
        end
    end
end
