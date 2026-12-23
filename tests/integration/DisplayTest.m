classdef DisplayTest < q4dtest.AppTestCase
    %DISPLAYTEST  Brightness/contrast/gamma, colormaps, histogram, zoom
    %   (Python: tests/integration/test_display.py, tests/unit/test_histbox.py).

    methods (TestMethodSetup)
        function load(tc)
            tc.importSynthetic();
        end
    end

    methods (Test)
        function displayedDataIsNormalised(tc)
            cdata = tc.App.core.image_displays.Real.CData;
            tc.verifyGreaterThanOrEqual(min(cdata, [], "all"), 0);
            tc.verifyLessThanOrEqual(max(cdata, [], "all"), 1);
        end

        function constantImageIsNormalised(tc)
            % plot_image's "(high <= 1 || high >= 0)" is always true, so a constant image of 5
            % was displayed unscaled
            tc.App.core.images.Real = 5*ones(tc.SCAN, "single");
            tc.App.core.SettingsApp.plot_image(tc.event(tc.App.UpdateImages), "Real");
            cdata = tc.App.core.image_displays.Real.CData;
            tc.verifyLessThanOrEqual(max(cdata, [], "all"), 1);
        end

        function brightnessSliderUpdatesUserData(tc)
            tc.App.core.SettingsApp.DisplayImage.Value = 'Real';
            tc.uiType(tc.App.core.SettingsApp.DisplayBrightnessSpinner, 70);
            tc.verifyEqual(tc.App.core.image_axes.Real.UserData.brightness, 70);
            tc.verifyEqual(tc.App.core.SettingsApp.DisplayBrightness.Value, 70);
        end

        function histogramBoxDragChangesContrast(tc)
            % drag the histogram range box's right edge inwards: contrast must go up
            tc.uiChoose(tc.App.core.SettingsApp.DisplayImage, 'Real-space');
            before = tc.App.core.SettingsApp.DisplayContrast.Value;
            box = tc.App.core.annotations.hist.Hi;
            tc.drag(tc.App.core.SettingsApp.HistogramAxes, box.Position, box.Position - [0.3*box.Position(1) 0]);
            tc.verifyGreaterThan(tc.App.core.SettingsApp.DisplayContrast.Value, before);
        end

        function gammaHandleSetsGamma(tc)
            % as the Python version: a handle on the gamma curve, dragged up/down; at 0.7 of
            % the height the curve's middle is 0.5^gamma = 0.7
            tc.uiChoose(tc.App.core.SettingsApp.DisplayImage, 'Real-space');
            g = tc.App.core.annotations.hist.Gamma;
            y = tc.App.core.SettingsApp.HistogramAxes.YLim;
            tc.verifyEqual(double(g.Position(2)), mean(y), "RelTol", 1e-6, "gamma 1 sits half-way up (ROI positions are single)");
            tc.drag(tc.App.core.SettingsApp.HistogramAxes, g.Position, [g.Position(1), y(1) + 0.7*diff(y)]);
            expected = log(0.7)/log(0.5);
            tc.verifyEqual(tc.App.core.SettingsApp.DisplayGamma.Value, expected, "AbsTol", 0.05);
            tc.verifyEqual(tc.App.core.image_axes.Real.UserData.gamma, tc.App.core.SettingsApp.DisplayGamma.Value);
        end

        function histogramMarginIsFivePercent(tc)
            tc.uiChoose(tc.App.core.SettingsApp.DisplayImage, 'Real-space');
            im = double(tc.App.core.images.Real);
            r = max(im, [], "all") - min(im, [], "all");
            tc.verifyEqual(double(tc.App.core.SettingsApp.HistogramAxes.XLim), [min(im, [], "all") max(im, [], "all")] + [-1 1]*0.05*r, ...
                           "RelTol", 1e-6);   % the limits follow the single-precision image
        end

        function doubleClickHistogramResetsDisplay(tc)
            tc.uiChoose(tc.App.core.SettingsApp.DisplayImage, 'Real-space');
            tc.uiType(tc.App.core.SettingsApp.DisplayBrightnessSpinner, 70);
            tc.uiType(tc.App.core.SettingsApp.DisplayContrastSpinner, 30);
            tc.uiType(tc.App.core.SettingsApp.DisplayGammaSpinner, 1.5);
            ax = tc.App.core.SettingsApp.HistogramAxes;
            % in the margin left of the range box, half-way up
            tc.press(ax, [ax.XLim(1) + 0.01*diff(ax.XLim), mean(ax.YLim)], "SelectionType", "open");
            ud = tc.App.core.image_axes.Real.UserData;
            tc.verifyEqual([ud.brightness ud.contrast ud.gamma], [50 50 1]);
            tc.verifyEqual([tc.App.core.SettingsApp.DisplayBrightness.Value tc.App.core.SettingsApp.DisplayContrast.Value tc.App.core.SettingsApp.DisplayGamma.Value], [50 50 1]);
        end

        function maskButtonResetsOpacity(tc)
            % as the Python version: the mask button beside the opacity slider resets it
            tc.uiChoose(tc.App.core.SettingsApp.DisplayImage, 'Real-space');
            tc.uiType(tc.App.core.SettingsApp.DisplayMaskOpacitySpinner, 40);
            tc.verifyEqual(tc.App.core.image_axes.Real.UserData.mask_opacity, 40);
            tc.uiPress(tc.App.core.SettingsApp.ShowMaskWindow);
            tc.verifyEqual(tc.App.core.image_axes.Real.UserData.mask_opacity, 0);
            tc.verifyEqual(tc.App.core.SettingsApp.DisplayMaskOpacitySpinner.Value, 0);
        end

        function zoomKeys(tc)
            % Ctrl + / = zoom in, Ctrl - zooms out, Home shows the whole image; the bare keys do nothing
            f = tc.App.core.figures.Real;
            ax = tc.App.core.image_axes.Real;
            whole = [ax.XLim ax.YLim];
            key = @(k, c, m) f.KeyPressFcn(f, struct("Key", k, "Character", c, "Modifier", {m}));
            key('equal', '=', {});
            key('hyphen', '-', {});
            tc.verifyEqual([ax.XLim ax.YLim], whole, "bare zoom keys do nothing");
            key('equal', '+', {'control'});
            tc.verifyLessThan(diff(ax.XLim), whole(2) - whole(1), "Ctrl + zooms in");
            zoomed = diff(ax.XLim);
            key('hyphen', '-', {'control'});
            tc.verifyGreaterThan(diff(ax.XLim), zoomed, "Ctrl - zooms out");
            key('equal', '=', {'control'});
            key('home', '', {});
            tc.verifyEqual([ax.XLim ax.YLim], tc.App.core.common_parameters.real_axes_limit, "AbsTol", 1e-9);
        end

        function shortcutsWorkInImageWindows(tc)
            app = tc.App;
            f = app.core.figures.Real;
            send = @(key, modifiers) f.WindowKeyPressFcn(f, struct("Key", key, "Character", '', "Modifier", {modifiers}));

            exporter = app.core.ExportApp;
            exporter.SaveDirectoryPath.Value = char(tc.TempDir);
            exporter.SaveImageList.Value = {'Real'};
            exporter.SaveImagePNG.Value = true;
            exporter.SaveImageTIFF.Value = false;
            send('s', {'control','shift'});
            tc.verifySaved();
            tc.verifyNotEmpty(dir(fullfile(tc.TempDir, '*.png')));
            tc.verifyEqual(string(app.core.figures.Save.Visible), "off");

            send('o', {'control'});
            drawnow
            importer = app.core.ImportApp;
            tc.verifyEqual(string(importer.Import_Fig.Visible), "on");
            tc.verifyFalse(importer.SwapDataset.Value);
            tc.uiPress(importer.CancelImport);
            send('o', {'control','shift'});
            drawnow
            tc.verifyEqual(string(importer.Import_Fig.Visible), "on");
            % The swap option is armed by the shortcut and checked once a compatible file is selected.
            replacement = q4dtest.writeHDF5(fullfile(tc.TempDir, "replacement.h5"), tc.Data);
            tc.uiType(importer.ImportFilePath, char(replacement));
            tc.verifyTrue(logical(importer.SwapDataset.Enable));
            tc.verifyTrue(importer.SwapDataset.Value);
        end

        function sharedWindowShortcutsMatchMomentButtonOrder(tc)
            app = tc.App;
            tc.chooseMode("Center of Mass");
            windows = app.core.figures;
            settings = app.core.SettingsApp;
            tc.uiPress(app.ShowSettingsWindow);
            settingsButtons = [settings.ShowCoMXWindow, settings.ShowCoMYWindow, ...
                settings.ShowiCoMWindow, settings.ShowdCoMWindow, settings.ShowCoMPhaseMagnitudeWindow, ...
                settings.ShowCoMMagnitudeWindow, settings.ShowCoMPhaseWindow, settings.ShowColorWheelWindow];
            shortcuts = ["3" "4" "5" "6" "7" "8" "9" "0"];
            menus = flipud(app.CenterofMassMenu.Children);
            tc.verifyEqual(string({menus.Accelerator}), shortcuts);
            tc.verifyEqual(arrayfun(@(b) b.Layout.Row, settingsButtons), [1 1 1 1 2 2 2 2]);
            tc.verifyEqual(arrayfun(@(b) b.Layout.Column, settingsButtons), repmat(1:4, 1, 2));

            for source = [windows.Settings, windows.Real]
                for k = 1:numel(shortcuts)
                    before = settingsButtons(k).Value;
                    press(source, shortcuts(k))
                    tc.verifyEqual(settingsButtons(k).Value, ~before);
                end
                press(source, "h")
                tc.verifyEqual(string(windows.Diffraction.Visible), "off");
                tc.verifyEqual(string(windows.Real.Visible), "off");
                press(source, "u")
                tc.verifyEqual(string(windows.Diffraction.Visible), "on");
                tc.verifyEqual(string(windows.Real.Visible), "on");
            end
            press(windows.Settings, "s")
            tc.verifyEqual(string(windows.Save.Visible), "on");
            press(windows.Save, "o")
            tc.verifyEqual(string(windows.Import.Visible), "on");
            press(windows.Import, "s")
            tc.verifyEqual(string(windows.Save.Visible), "on");

            function press(source, key)
                source.WindowKeyPressFcn(source, struct("Key", char(key), "Character", '', "Modifier", {{'control'}}));
            end
        end

        function shiftShortcutsToggleTheMaskWindows(tc)
            % Menu accelerators cannot include Shift: Ctrl+Shift+1 and Ctrl+Shift+2 are key listeners
            app = tc.App;
            tc.importSynthetic();
            windows = app.core.figures;
            ids = ["DiffractionMask" "RealMask"];
            keys = ["1" "2"];
            for source = [app.Quant4D_Fig, windows.Settings]
                for k = 1:2
                    before = string(windows.(ids(k)).Visible);
                    press(source, keys(k))
                    tc.verifyNotEqual(string(windows.(ids(k)).Visible), before, ids(k));
                    press(source, keys(k))
                    tc.verifyEqual(string(windows.(ids(k)).Visible), before, ids(k));
                end
            end
            tc.verifyEqual(string(app.ShowDiffractionMaskMenu.Tooltip), "Ctrl+Shift+1");
            tc.verifyEqual(string(app.ShowRealSpaceMaskMenu.Tooltip), "Ctrl+Shift+2");

            function press(source, key)
                source.WindowKeyPressFcn(source, struct("Key", char(key), "Character", '', "Modifier", {{'control', 'shift'}}));
            end
        end

        function scrollWheelZoomInEveryWindow(tc)
            % scroll_figure had no limits for the Preview/ColorWheel windows ('lim' undefined)
            for id = ["Diffraction" "Real" "Preview"]
                f = tc.App.core.figures.(id);
                tc.verifyWarningFree(@() f.WindowScrollWheelFcn(f, struct("VerticalScrollCount", -1)), id);
            end
        end

        function axisFlipButtons(tc)
            tc.uiPress(tc.App.core.SettingsApp.ReverseRealX);
            tc.verifyEqual(string(tc.App.core.image_axes.Real.XDir), "reverse");
            tc.verifyEqual(string(tc.App.core.image_axes.ColorWheel.XDir), "reverse", "colour wheel follows real space");
        end
    end
end
