classdef AppTestCase < matlab.unittest.TestCase & matlab.uitest.internal.GestureProvider
    %APPTESTCASE  Base class for GUI integration tests (Python equivalent: tests/conftest.py).
    % Keep gesture support without automatically locking every new uifigure.
    % On R2026b the lock can stall startup while MATLAB is drawing the figures.
    %
    %   * puts src/ and the dialog stubs (tests/stubs) on the path, so no test ever blocks on
    %     a modal dialog; script answers with q4dtest.dialogs("queue", kind, answer)
    %   * launches a fresh Quant4D per test method and closes it (and every window) afterwards
    %   * importFile() drives the Import window exactly like a user would
    %
    %   Function-scoped app (fresh per test) is the default. If the suite gets slow, move the
    %   import into a TestClassSetup for read-only tests, as `loaded_app` does in Python.

    properties (Constant)
        SCAN = [6 4]      % [rx ry] probe positions — non-square on purpose
        DET  = [24 16]    % [kx ky] detector pixels — non-square on purpose
    end

    properties
        App               % Quant4D app under test
        TempDir (1,1) string
        Data              % the synthetic (kx, ky, rx, ry) dataset of the current test
    end

    methods (TestClassSetup)
        function addPaths(tc)
            import matlab.unittest.fixtures.*
            root = q4dtest.AppTestCase.repoRoot();
            tc.applyFixture(PathFixture(fullfile(root, "src")));
            tc.applyFixture(PathFixture(fullfile(root, "tests", "stubs")));
            % the stubs shadow MATLAB's own questdlg/msgbox/... on purpose
            tc.applyFixture(SuppressedWarningsFixture("MATLAB:dispatcher:nameConflict"));
            % stubs answer from the queue only while these tests run
            q4dtest.dialogs("activate");
            tc.addTeardown(@() q4dtest.dialogs("deactivate"));
        end
    end

    methods (TestMethodSetup)
        function launch(tc)
            q4dtest.dialogs("reset");
            tc.TempDir = tc.applyFixture(matlab.unittest.fixtures.TemporaryFolderFixture).Folder;
            tc.App = q4dtest.AppTestCase.newApp();
            tc.addTeardown(@q4dtest.AppTestCase.closeApp, tc.App);
            % The app places its windows again 0.5 s and 2 s after the startup. In a test that is
            % already moving or drawing windows, that redraw can start inside another: the likely
            % cause of the CI job gui-1 hanging now and then (seen in SessionAppTest/
            % defaultLayoutRestoresTheStartupArrangement, the first thing it does).
            tc.waitForWindowPlacement();
            tc.defaultExportChoices();
        end
    end

    methods
        function defaultExportChoices(tc)
            %DEFAULTEXPORTCHOICES  Annotated export as on a new installation. The app starts with
            %   the choices remembered on this computer: with SVG or PDF remembered, the tests
            %   that save a PNG found none. Setting Value here leaves the preferences alone.
            e = tc.App.core.ExportApp;
            e.AnnotFormat.Value = 'png';
            e.OverlayScaleBar.Value = true;
            e.OverlayWheel.Value = true;
            e.OverlayInset.Value = false;
            e.OverlayLabel.Value = false;
            e.OverlayTemplate.Value = e.DefaultLabelTemplate;
        end

        function verifySaved(tc)
            %VERIFYSAVED  No error was shown while saving images; a failure prints its message.
            shown = q4dtest.dialogs("shown");
            messages = strings(1, 0);
            if ~isempty(shown)
                messages = [shown.message];
            end
            failed = messages(contains(messages, "Saving images failed"));
            tc.verifyEmpty(failed, strjoin(failed, newline));
        end

        function showDebugMenu(tc)
            %SHOWDEBUGMENU  The Debug menu is hidden unless Quant4D(true) launched the app.
            tc.App.DebugMenu.Visible = "on";
        end

        function importFile(tc, path, varargin)
            %IMPORTFILE  Import through the Import window, as a user would.
            %   Takes the same name-value options as fillImportForm.
            tc.fillImportForm(path, varargin{:});
            quant4d.internal.trace("press Import")
            tc.uiPress(tc.App.core.ImportApp.ImportData);
            quant4d.internal.trace("Import pressed: wait for the windows")
            tc.waitForWindowPlacement();     % those the import has shown for the first time
            quant4d.internal.trace("import done")
        end

        function fillImportForm(tc, path, opts)
            %FILLIMPORTFORM  Open the Import window and fill it in, without pressing Import.
            arguments
                tc
                path (1,1) string
                opts.Dims (1,4) double = [q4dtest.AppTestCase.DET q4dtest.AppTestCase.SCAN]
                opts.DataType (1,1) string = "32-bit Real"     % item text of ImportDataType
                opts.ByteOrder (1,1) string = "Little Endian"
                opts.AxisOrder (1,1) string = ""               % e.g. "(rₓ rᵧ kₓ kᵧ)"; "" = default
                opts.Offset (1,1) double = 0
                opts.Header (1,1) double = 0
                opts.Footer (1,1) double = 0
                opts.Binning (1,1) double = 1
                opts.GPU double = []                           % [] = leave the app's choice
            end
            app = tc.App;
            quant4d.internal.trace("show the Import window")
            tc.showWindow(app.ShowImportWindow);
            quant4d.internal.trace("type the file path")
            tc.uiType(app.core.ImportApp.ImportFilePath, char(path));   % import_select_file -> import_file_type

            if ~endsWith(lower(path), [".h5" ".hdf5" ".hspy"])   % HDF5 fills these in itself
                if opts.AxisOrder ~= ""
                    tc.uiChoose(app.core.ImportApp.ImportAxisOrder, char(opts.AxisOrder));
                end
                quant4d.internal.trace("fill in the import form")
                tc.uiChoose(app.core.ImportApp.ImportDataType, char(opts.DataType));
                tc.uiChoose(app.core.ImportApp.ImportByteOrder, char(opts.ByteOrder));
                tc.uiType(app.core.ImportApp.DatasetOffset, opts.Offset);
                tc.uiType(app.core.ImportApp.DataHeader, opts.Header);
                tc.uiType(app.core.ImportApp.DataFooter, opts.Footer);
                tc.uiType(app.core.ImportApp.ImportPixelsX, opts.Dims(1));
                tc.uiType(app.core.ImportApp.ImportPixelsY, opts.Dims(2));
                tc.uiType(app.core.ImportApp.ImportFramesX, opts.Dims(3));
                tc.uiType(app.core.ImportApp.ImportFramesY, opts.Dims(4));
            end
            if opts.Binning > 1
                tc.uiChoose(app.core.ImportApp.ImportPartialPixels, true);
                tc.uiType(app.core.ImportApp.DiffractionPartialImportPixelsDist, opts.Binning);
            end
            if ~isempty(opts.GPU)
                % set last: every form edit re-runs check_memory, which re-picks the GPU
                app.core.ImportApp.GPU.Value = opts.GPU;
            end
        end

        %% Gestures on the main window
        % (press, choose and type are sealed in matlab.uitest, so these wrappers have other names.)
        % matlab.uitest gestures (press/choose/type) never complete on Quant4D's main window on
        % R2026b: even a callback that only calls disp() does not run and the gesture times out
        % after 20 s, while the same gestures on the Settings/Import/Save windows worked while
        % those were plain uifigures. Now that they are App Designer apps too, gestures there
        % hang the same way. So for components in any app window the callback is called
        % directly, which still checks
        % that the component is enabled and that a callback is connected, and runs the app's
        % real code. Gestures on every other window are real user-like gestures.

        function uiPress(tc, H, varargin)
            if tc.inMainWindow(H)
                tc.fireCallback(H, "press");
            else
                tc.selectParentTabs(H);
                tc.press(H, varargin{:});
            end
        end

        function uiChoose(tc, H, varargin)
            if tc.inMainWindow(H)
                tc.fireCallback(H, "choose", varargin{:});
            else
                tc.selectParentTabs(H);
                tc.choose(H, varargin{:});
            end
        end

        function uiType(tc, H, varargin)
            if tc.inMainWindow(H)
                tc.fireCallback(H, "type", varargin{:});
            else
                tc.selectParentTabs(H);
                tc.type(H, varargin{:});
            end
        end

        function selectParentTabs(~, H)
            % a user clicks the tab first; uitest refuses gestures in an unselected tab
            p = H.Parent;
            while ~isempty(p) && ~isa(p, "matlab.ui.Figure")
                if isa(p, "matlab.ui.container.Tab")
                    p.Parent.SelectedTab = p;
                end
                p = p.Parent;
            end
            drawnow
        end

        function tf = inMainWindow(tc, H)
            % Any window that is an App Designer app's own figure: the main window, and since
            % the split into separate apps also Settings, Import and Save/Export
            fig = ancestor(H, "figure");
            core = tc.App.core;
            app_figs = {tc.App.Quant4D_Fig, core.SettingsApp.Settings_Fig, ...
                        core.ImportApp.Import_Fig, core.ExportApp.Save_Fig};
            tf = ~isempty(fig) && any(cellfun(@(f) isequal(fig, f), app_figs));
        end

        function fireCallback(tc, H, how, value)
            tc.assertTrue(logical(H.Enable), "Cannot " + how + " a disabled component.");
            previous = [];
            if isprop(H, "Value"), previous = H.Value; end
            if isa(H, "matlab.ui.control.Button") || isa(H, "matlab.ui.container.Menu")
                name = "ButtonPushed";
                field = "ButtonPushedFcn";
                if isa(H, "matlab.ui.container.Menu")
                    name = "MenuSelected"; field = "MenuSelectedFcn";
                end
            elseif isa(H, "matlab.ui.control.Image")
                name = "ImageClicked";
                field = "ImageClickedFcn";
            else
                name = "ValueChanged";
                field = "ValueChangedFcn";
                switch how
                    case "press"        % state button / check box toggles
                        H.Value = ~H.Value;
                    case "choose"
                        H.Value = q4dtest.AppTestCase.itemValue(H, value);
                    case "type"
                        H.Value = value;
                end
            end
            fcn = H.(field);
            tc.assertNotEmpty(fcn, class(H) + " " + string(H.Tag) + " has no " + field + " connected.");
            evt = struct("Source", H, "EventName", name, "PreviousValue", previous);
            if isprop(H, "Value"), evt.Value = H.Value; end
            hgfeval(fcn, H, evt);
            drawnow
        end

        function showWindow(tc, button)
            %SHOWWINDOW  Run a Show...Window button's callback without a click gesture.
            %   Those callbacks call figure() on another window; under matlab.uitest the gesture
            %   then never completes (GestureNotCompleted after 20 s) although the callback is fast
            %   (diagnosed on R2026b). Everything inside the opened window is still pressed normally.
            tc.App.mock_UI_callbacks(button);
            drawnow
        end

        function importSynthetic(tc, varargin)
            %IMPORTSYNTHETIC  Write the default synthetic dataset as float32 .bin and import it.
            tc.Data = q4dtest.makeDataset();
            p = q4dtest.writeRaw(fullfile(tc.TempDir, "synthetic.bin"), tc.Data);
            tc.importFile(p, varargin{:});
        end

        function chooseMode(tc, label)
            %CHOOSEMODE  e.g. "Annular", "Center of Mass", "Segmented (DPC)".
            tc.uiChoose(tc.App.Mode, char(label));
            drawnow
        end

        function waitForWindowPlacement(tc)
            %WAITFORWINDOWPLACEMENT  Until the timers that place the windows again after they are
            %   first drawn (startup, first show of Settings) have finished: they move windows, so
            %   on a slow machine the state could change in the middle of a test.
            limit = tic;
            while ~isempty(timerfindall("Name", "Quant4D place windows")) && toc(limit) < 30
                pause(0.1)
            end
            tc.assertEmpty(timerfindall("Name", "Quant4D place windows"), "windows still being placed");
            drawnow
        end

        function e = event(tc, source, name)
            %EVENT  A minimal event struct, for calling Quant4D's public methods directly.
            arguments
                tc %#ok<INUSA>
                source
                name (1,1) string = "ButtonPushed"
            end
            e = struct("Source", source, "EventName", name);
        end

        function verifyDataEquals(tc, expected4d, tol, cls)
            %VERIFYDATAEQUALS  app.data (pixels x frames, maybe on GPU) vs a (kx,ky,rx,ry) array.
            %   cls: class app.data should have; Quant4D computes in single, or in double for
            %   64-bit files (see quant4d.internal.outputClass)
            if nargin < 3 || isempty(tol), tol = 1e-6; end
            if nargin < 4, cls = "single"; end
            sz = size(expected4d, 1:4);
            actual = gather(tc.App.core.data);
            tc.verifyClass(actual, cls, "Quant4D computes in single (double for 64-bit files).");
            tc.verifySize(actual, [prod(sz(1:2)) prod(sz(3:4))]);
            tc.verifyEqual(double(actual), double(reshape(expected4d, prod(sz(1:2)), [])), ...
                "AbsTol", tol);
        end
    end

    methods (Static)
        function k = fieldRatio(a, b)
            % complex least-squares factor k with a ~ k*b, for 2-D vector fields given as
            % complex images (x + iy): |k| is the scale and angle(k) the rotation
            a = double(gather(a(:)));  b = double(gather(b(:)));
            ok = isfinite(a) & isfinite(b);
            k = sum(a(ok).*conj(b(ok)))/sum(abs(b(ok)).^2);
        end

        function v = itemValue(H, value)
            % choose() takes an item's text (or index); the component's Value may be its ItemsData
            v = value;
            if isa(H, "matlab.ui.control.DropDown") || isa(H, "matlab.ui.control.ListBox")
                if isnumeric(value) && isscalar(value)
                    idx = value;
                else
                    idx = find(string(H.Items) == string(value), 1);
                end
                if ~isempty(idx) && ~isempty(H.ItemsData)
                    if iscell(H.ItemsData), v = H.ItemsData{idx}; else, v = H.ItemsData(idx); end
                elseif ~isempty(idx)
                    v = H.Items{idx};
                end
            end
        end

        function root = repoRoot()
            % tests/+q4dtest/AppTestCase.m -> repo root
            root = fileparts(fileparts(fileparts(mfilename("fullpath"))));
        end

        function app = newApp()
            % Launch Quant4D from the paired Quant4D.m and Quant4D.xml files by default.
            % Set QUANT4D_APP to test another app class on the MATLAB path:
            %     setenv("QUANT4D_APP", "Quant4D_exported"); runtests("tests")
            name = string(getenv("QUANT4D_APP"));
            if name == ""
                name = "Quant4D";
            end
            app = feval(name);
        end

        function closeApp(app)
            % Close like the user does (CloseRequestFcn = close_function closes every window).
            if ~isempty(app) && isvalid(app) && isvalid(app.Quant4D_Fig)
                q4dtest.dialogs("queue", "quest", "Quit");   % the app asks before it quits
                close(app.Quant4D_Fig);   % not "force": that would skip close_function
            end
            if ~isempty(app) && isvalid(app)
                delete(app);
            end
            delete(findall(groot, "Tag", "q4dtest-dialog"));
            delete(timerfindall("Name", "Import"));
            delete(timerfindall("Name", "Export"));

            % Any window still open now leaked from the app (hidden ones too: findall sees
            % HandleVisibility "off"). Over 100+ launches leaked windows build up in MATLAB's
            % renderer, which is when the intermittent "graphics timeout" hangs started; name
            % them so the leak can be fixed, then close them.
            leftover = findall(groot, "Type", "figure");
            if ~isempty(leftover)
                names = strjoin(compose("'%s' (%s)", string({leftover.Name}).', string({leftover.Tag}).'), ", ");
                warning("q4dtest:leftoverFigures", "%d window(s) left open after closing the app: %s", ...
                    numel(leftover), names);
                delete(leftover);
            end
        end
    end
end
