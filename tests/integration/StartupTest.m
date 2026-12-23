classdef StartupTest < q4dtest.AppTestCase
    %STARTUPTEST  App launch and window wiring (Python: tests/integration/test_startup.py).

    methods (Test)
        function launchesInImportPreviewMode(tc)
            tc.verifyEqual(string(tc.App.Mode.Value), "Preview");
            tc.verifyEqual(string(tc.App.core.SettingsApp.DisplayImage.ItemsData), "Preview");
            tc.verifyEmpty(tc.App.core.data);
        end

        function repeatsLaunchWithoutOpeningAnotherInstance(tc)
            app = tc.App;
            tc.verifyTrue(isequal(Quant4D(), app));
            tc.verifyEqual(string(app.Mode.Visible), "off");
            tc.verifyEqual(string(app.ModeMenuButton.Text), "Import Preview ▾");
            tc.verifyEqual(app.ModeMenuButton.ContextMenu, app.detector_menu);
            tc.verifyEqual(app.RecoverUIMenu.Parent, app.DebugMenu);
            tc.verifyEqual(string(app.EmptyDatasetGrid.Visible), "on");
            tc.verifyEqual(app.ModeMenuButton.Position(4), app.ShowImportWindow.Position(4));
            tc.verifyGreaterThan(app.ModeMenuButton.Position(1), app.ShowSettingsWindow.Position(1));
            for root = [app.FileMenu, app.SettingsMenu, app.WindowMenu, app.HelpMenu, app.DebugMenu]
                for menu = reshape(findall(root, "Type", "uimenu"), 1, [])
                    if isempty(menu.Children)
                        tc.verifyNotEmpty(menu.MenuSelectedFcn, string(menu.Text) + " has no callback.");
                    end
                end
            end
            tc.verifyEqual(string(app.core.figures.Import.Visible), "off");
            area = app.core.sys_constants.screen_avail;
            for fig = [app.Quant4D_Fig; app.core.figures.Import]'
                pos = fig.Position;
                tc.verifyGreaterThanOrEqual(pos(1:2), area(1:2));
                tc.verifyLessThanOrEqual(pos(1:2) + pos(3:4), area(1:2) + area(3:4));
            end
        end

        function startupUsesTheDebugWorkspaceLayout(tc)
            app = tc.App;
            f = app.core.figures;
            main = app.Quant4D_Fig.Position;
            tc.verifyEqual(f.Settings.Position(3:4), [377 600]);
            screen = app.core.sys_constants.screen_avail;
            windowTop = @(fig) sum(fig.Position([2 4])) + app.window_top_inset(fig);
            tc.verifyEqual(windowTop(app.Quant4D_Fig), sum(screen([2 4])), "AbsTol", 1);
            for window = [f.Settings f.Diffraction f.Real f.Preview]
                tc.verifyEqual(windowTop(window), windowTop(app.Quant4D_Fig), "AbsTol", 1);
            end
            tc.verifyEqual(f.Diffraction.Position(3:4), [main(4) main(4)]);
            tc.verifyEqual(f.Preview.Position, f.Diffraction.Position);
            tc.verifyEqual(f.Real.Position(3:4), f.Diffraction.Position(3:4));
            importPosition = f.Import.Position;
            importCenter = importPosition(1:2) + importPosition(3:4)/2;
            importCenter(2) = importCenter(2) + app.window_top_inset(f.Import)/2;
            tc.verifyEqual(importCenter, screen(1:2) + screen(3:4)/2, "AbsTol", 2);
            if ispc
                % OuterPosition can omit the native frame at fractional display scaling.
                for window = [app.Quant4D_Fig f.Settings f.Diffraction f.Real f.Preview f.Import]
                    frameHeight = 32 + 22 * (window == app.Quant4D_Fig);
                    tc.verifyLessThanOrEqual(sum(window.Position([2 4])) + frameHeight, sum(screen([2 4])) + 1);
                end
            end
            for id = ["Settings" "Diffraction" "Preview" "Real" "Import"]
                tc.verifyEqual(f.(id).Position, app.core.tmp_variables.window_positions.(id));
            end
            tc.uiPress(app.ShowSettingsWindow);
            tc.verifyEqual(string(f.Settings.Visible), "on");
            tc.verifyEqual(windowTop(f.Settings), windowTop(app.Quant4D_Fig), "AbsTol", 1);
            settings = app.core.SettingsApp;
            tc.verifyEqual(string(settings.MomentWindowsGrid.Visible), "on");
            tc.verifyTrue(all(string({settings.MomentWindowsGrid.Children.Enable}) == "off"));
            buttons = [settings.ShowDiffractionWindow settings.ShowDiffractionMaskWindow2 ...
                settings.ShowRealWindow settings.ShowRealMaskWindow2];
            tc.verifyTrue(all(cell2mat(arrayfun(@(b) {b.Layout.Row}, buttons)) == 2));
            tc.verifyEqual(cell2mat(arrayfun(@(b) {b.Layout.Column}, buttons)), 1:4);
            tc.uiPress(app.Test1Menu);
            tc.verifyEqual(app.Quant4D_Fig.Position, main, "AbsTol", 1);
        end

        function importerAndDetectorImportActionAreEnabledOnLaunch(tc)
            app = tc.App;
            importer = app.core.ImportApp;
            tc.verifyTrue(app.core.enabled);
            tc.verifyEqual(string(importer.ImportPanel.Enable), "on");
            tc.verifyEqual(string(importer.ImportFilePath.Enable), "on");
            tc.verifyEqual(string(importer.ImportFileSelect.Enable), "on");
            tc.verifyEqual(string(app.ShowImportWindow.Enable), "on");
            tc.verifyEqual(string(app.DetectorCustomMenu.Enable), "off");

            tc.verifyEqual(string(importer.Import_Fig.Visible), "off");
            % Open through the normal entry point, then check the rendered controls.
            tc.uiPress(app.EmptyDatasetImport);
            tc.verifyEqual(string(importer.Import_Fig.Visible), "on");
            drawnow
            file = fullfile(tc.TempDir, "first-launch.bin");
            q4dtest.writeRaw(file, q4dtest.makeDataset());
            tc.type(importer.ImportFilePath, char(file));
            drawnow
            tc.verifyEqual(string(importer.ImportFilePath.Value), file);

            hgfeval(importer.Import_Fig.WindowKeyPressFcn, importer.Import_Fig, struct("Key", "escape"));
            drawnow
            tc.verifyEqual(string(importer.Import_Fig.Visible), "off");

            figure(app.Quant4D_Fig);
            drawnow
            tc.verifyFalse(isprop(app, "DetectorPreviewMenu"), "Import is not a detector mode");
            tc.uiPress(app.ShowImportWindow);
            drawnow
            tc.verifyEqual(string(importer.Import_Fig.Visible), "on");
        end

        function createsEveryImageWindow(tc)
            ids = ["Diffraction" "DiffractionMask" "Preview" "ColorWheel" "Real" "CoMPhMag" ...
                   "CoMPh" "CoMMag" "CoMX" "CoMY" "dCoM" "iCoM" "RealMask"];
            for id = ids
                tc.verifyTrue(isfield(tc.App.core.figures, id) && isvalid(tc.App.core.figures.(id)), id);
                tc.verifyTrue(isfield(tc.App.core.image_axes, id) && isvalid(tc.App.core.image_axes.(id)), id);
            end
            tc.verifyTrue(all(isfield(tc.App.core.figures, ["Settings" "Import" "Save"])));
        end

        function iconsShipWithTheSource(tc)
            % the apps reference src/icons by bare file name; guard against icons going
            % missing, since CI runs the app straight from a clone
            icons = fullfile(q4dtest.AppTestCase.repoRoot(), "src", "icons");
            for f = ["settings.svg" "save.svg" "import.svg" "lock.svg" "unlock.svg"]
                tc.verifyTrue(isfile(fullfile(icons, f)), "missing src/icons/" + f);
                tc.verifyTrue(isfile(fullfile(icons, "dark", f)), "missing src/icons/dark/" + f);
            end
            for kind = ["app" "settings" "import" "export" "diffraction" "realspace" "mask" "com"]
                tc.verifyTrue(isfile(fullfile(icons, "windows", kind + ".png")), "missing window icon " + kind);
            end
        end

        function iconsAreSetFromTheIconSet(tc)
            % every button icon is a full path into src/icons, and the windows have their icons
            app = tc.App;
            tc.verifyTrue(endsWith(string(app.ScanDirectionLock.Icon), ["lock.svg" "unlock.svg"]));
            tc.verifyTrue(isfile(app.ScanDirectionLock.Icon));
            tc.verifyTrue(endsWith(string(app.core.figures.Diffraction.Icon), "diffraction.png"));
            tc.verifyTrue(endsWith(string(app.Quant4D_Fig.Icon), "app.png"));
            tc.verifyTrue(endsWith(string(app.core.figures.Import.Icon), "import.png"));
            tc.verifyTrue(endsWith(string(app.core.figures.Settings.Icon), "settings.png"));
            tc.verifyTrue(endsWith(string(app.core.figures.Save.Icon), "export.png"));
        end

        function progressWindowsHaveTheAppIcon(tc)
            % the startup splash and every progress window are quant4d.ProgressDialog
            d = quant4d.ProgressDialog([], "testing", "Quant4D", true);
            tc.addTeardown(@() delete(d));
            tc.verifyEqual(string(d.Figure.Icon), string(quant4d.windowIcon("app")));
            tc.verifyTrue(isfile(d.Figure.Icon));
        end

        function importerOpensWhereItWasPlaced(tc)
            app = tc.App;
            imp = app.core.figures.Import;
            tc.verifyEqual(string(imp.Visible), "off");
            tc.uiPress(app.ShowImportWindow);
            tc.verifyEqual(string(imp.Visible), "on");
            tc.verifyEqual(imp.Position, app.core.tmp_variables.window_positions.Import, "AbsTol", 2);
        end

        function iconsFollowTheTheme(tc)
            % a dark figure gets the light glyphs from icons/dark, and back
            tc.assumeTrue(exist("theme", "file") > 0, "figure themes need R2025a or newer");
            icons = fullfile(q4dtest.AppTestCase.repoRoot(), "src", "icons");
            fig = uifigure("Visible", "off");
            tc.addTeardown(@() delete(fig));
            b = uibutton(fig, "Icon", quant4d.iconFile(icons, "save.svg", "light"));
            theme(fig, "dark");
            quant4d.applyIconTheme(fig);
            tc.verifyEqual(string(b.Icon), string(fullfile(icons, "dark", "save.svg")));
            theme(fig, "light");
            quant4d.applyIconTheme(fig);
            tc.verifyEqual(string(b.Icon), string(fullfile(icons, "save.svg")));
        end

        function closingMainWindowClosesEverything(tc)
            figs = [tc.App.core.ui_groups.image_figures; tc.App.core.figures.Settings; ...
                    tc.App.core.figures.Import; tc.App.core.figures.Save];
            q4dtest.dialogs("queue", "quest", "Quit");
            close(tc.App.Quant4D_Fig);
            tc.verifyFalse(any(isvalid(figs)));
        end

        function menusFollowTheDatasetState(tc)
            app = tc.App;
            tc.verifyEqual(string(app.ModeMenuButton.Visible), "off", "no mode choice before a dataset is loaded");
            tc.verifyNotEqual(app.ShowImportWindow.BackgroundColor, app.core.sys_constants.highlight_color, ...
                "only the Import data button is highlighted, not the toolbar icon");
            tc.verifyEqual(string(app.DatasetOperationsMenu.Enable), "on", "the menu opens; its entries need a dataset");
            for menu = [app.SwapByteOrderMenu app.SwapDiffractionXYMenu app.SwapRealspaceXYMenu ...
                        app.PreferencesMenu app.DatasetInfoMenu app.SwapDatasetMenu]
                tc.verifyEqual(string(menu.Enable), "off", string(menu.Text));
            end
            tc.verifyEqual(string(app.ImportDatasetMenu.Accelerator), "O");
            tc.verifyEqual(string(app.SaveImagesMenu.Accelerator), "S");
            tc.verifyFalse(isprop(app, "debugImportFileMenu") || isprop(app, "debugBreakpointMenu"));
            tc.importSynthetic();
            tc.verifyEqual(string(app.ModeMenuButton.Visible), "on");
            mode = string(app.Mode.Value);
            tc.verifyNotEqual(mode, "Preview");
            tc.verifyEqual(string(app.ModeMenuButton.Enable), "on");
            tc.verifyFalse(any(string(app.Mode.Items) == "Import Preview"), "Import Preview is only listed while previewing");

            % as Python: the selector names Import Preview, greyed, while the Import window previews
            tc.showWindow(app.ShowImportWindow);
            tc.verifyEqual(string(app.Mode.Value), "Preview");
            tc.verifyEqual(string(app.ModeMenuButton.Text), "Import Preview ▾");
            tc.verifyEqual(string(app.ModeMenuButton.Enable), "off");
            tc.uiPress(app.core.ImportApp.CancelImport);
            tc.verifyEqual(string(app.Mode.Value), mode, "cancelling returns to the mode before the preview");
            tc.verifyNotEqual(string(app.ModeMenuButton.Text), "Import Preview ▾");
            tc.verifyEqual(string(app.ModeMenuButton.Enable), "on");
            tc.verifyFalse(any(string(app.Mode.Items) == "Import Preview"));
            for menu = [app.PreferencesMenu app.SwapByteOrderMenu app.SwapDatasetMenu]
                tc.verifyEqual(string(menu.Enable), "on", string(menu.Text));
            end
        end

        function menusAreInTheirLayoutOrder(tc)
            % Edit is in the App Designer layout after File; nothing is moved at run time (setting
            % the figure's Children left the window blank, moving menus left them empty)
            fig = tc.App.Quant4D_Fig;
            kids = fig.Children;
            isMenu = arrayfun(@(c) isa(c, "matlab.ui.container.Menu"), kids);
            texts = string({kids(isMenu).Text});
            texts = flip(texts);
            k = find(texts == "File", 1);
            tc.assertNotEmpty(k);
            tc.verifyEqual(texts(k + 1), "Edit");
            tc.verifyNotEmpty(kids(~isMenu), "the window's panels are still there");
            tc.verifyEqual(numel(unique(texts)), numel(texts), "each menu once");
            items = @(menu) flip(string({menu.Children.Text}));
            tc.verifyEqual(items(tc.App.FileMenu), ["Import Data" "Open Recent" "Swap Dataset" ...
                "Dataset Operations" "Open Session" "Save Session" "Restore Autosaved Session" ...
                "Save Images" "Auto Save Images" "Quit"]);
            tc.verifyEqual(items(tc.App.HelpMenu), ["Quant4D Help" "Keyboard Shortcuts (Ctrl+/)" "About Quant4D"]);
            window = items(tc.App.ShowAllImagesMenu.Parent);
            tc.verifyEqual(window(end-2:end), ["Layouts" "Show All Images" "Hide All Images"]);
            for menu = reshape(kids(isMenu), 1, [])
                tc.verifyNotEmpty(menu.Children, menu.Text + " has its items");
            end
        end

        function showAllIsCtrlUAndCtrlAIsFree(tc)
            % Ctrl+A is select-all in text fields: Show All Images moved to Ctrl+U (unhide)
            tc.verifyEqual(string(tc.App.ShowAllImagesMenu.Accelerator), "U");
            tc.verifyEqual(string(tc.App.HideAllImagesMenu.Accelerator), "H");
            menus = findall(tc.App.Quant4D_Fig, "Type", "uimenu");
            tc.verifyEmpty(menus(string({menus.Accelerator}) == "A"));
        end

        function ctrlWClosesToolWindows(tc)
            % feedback 2026-12-22: Ctrl+W closes Settings and Save as Esc does
            app = tc.App;
            for fig = [app.core.figures.Settings, app.core.figures.Save]
                fig.Visible = "on";
                tc.verifyTrue(app.shortcut_key(fig, struct("Key", "w", "Modifier", {{'control'}})));
                drawnow
                tc.verifyEqual(string(fig.Visible), "off", fig.Name);
                tc.verifyTrue(isvalid(fig), "hidden, not deleted");
            end
            tc.verifyTrue(isvalid(app.Quant4D_Fig));
        end

        function quitAsksFirst(tc)
            app = tc.App;
            q4dtest.dialogs("reset");
            q4dtest.dialogs("queue", "quest", "Cancel");
            close(app.Quant4D_Fig);
            tc.verifyTrue(isvalid(app) && isvalid(app.Quant4D_Fig), "Cancel keeps the app open");
            tc.verifyEqual(q4dtest.dialogs("shown").kind, "quest");
            q4dtest.dialogs("queue", "quest", "Quit");
            close(app.Quant4D_Fig);
            tc.verifyFalse(isvalid(app));
        end

        function debugMenuIsOnlyShownWhenRequested(tc)
            tc.verifyEqual(string(tc.App.DebugMenu.Visible), "off");
            q4dtest.AppTestCase.closeApp(tc.App);
            app = Quant4D(true);
            tc.addTeardown(@q4dtest.AppTestCase.closeApp, app);
            tc.verifyEqual(string(app.DebugMenu.Visible), "on");
        end

        function f5KeyDoesNotErrorBeforeImport(tc)
            fig = tc.App.Quant4D_Fig;
            tc.verifyWarningFree(@() fig.WindowKeyPressFcn(fig, struct("Key", "f5", "Modifier", {{}})));
        end
    end
end
