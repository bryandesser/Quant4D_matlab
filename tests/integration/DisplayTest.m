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
            % + / = zoom in, - zooms out, Home shows the whole image (main keyboard keys)
            f = tc.App.core.figures.Real;
            ax = tc.App.core.image_axes.Real;
            whole = [ax.XLim ax.YLim];
            key = @(k, c) f.KeyPressFcn(f, struct("Key", k, "Character", c, "Modifier", {{}}));
            key('equal', '+');
            tc.verifyLessThan(diff(ax.XLim), whole(2) - whole(1), "+ zooms in");
            zoomed = diff(ax.XLim);
            key('hyphen', '-');
            tc.verifyGreaterThan(diff(ax.XLim), zoomed, "- zooms out");
            key('equal', '=');
            key('home', '');
            tc.verifyEqual([ax.XLim ax.YLim], tc.App.core.common_parameters.real_axes_limit, "AbsTol", 1e-9);
        end

        function shortcutsWorkInImageWindows(tc)
            app = tc.App;
            f = app.core.figures.Real;
            send = @(key, modifiers) f.KeyPressFcn(f, struct("Key", key, "Character", '', "Modifier", {modifiers}));

            exporter = app.core.ExportApp;
            exporter.SaveDirectoryPath.Value = char(tc.TempDir);
            exporter.SaveImageList.Value = {'Real'};
            exporter.SaveImagePNG.Value = true;
            exporter.SaveImageTIFF.Value = false;
            send('s', {'control','shift'});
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
