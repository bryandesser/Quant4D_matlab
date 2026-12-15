classdef InstalledWorkflowTest < q4dtest.AppTestCase
    methods (Test)
        function imageMenusShortcutsAndWindowButtons(tc)
            app = tc.App;
            tc.importSynthetic();
            settings = app.core.SettingsApp;
            chooseCustom = app.DetectorCustomMenu;
            tc.uiPress(chooseCustom);
            tc.verifyEqual(string(app.Mode.Value), "Custom");
            tc.verifyEqual(string(app.ModeMenuButton.Text), "Custom Detectors ▾");
            tc.verifyTrue(all(string({app.detector_menu.Children.Checked}) == "off"));

            tc.uiPress(app.DatasetInfoMenu);
            tc.verifyEqual(settings.SettingsTabGroup.SelectedTab, settings.InfoTab);

            tc.uiPress(app.CustomDetectorNewCircle);
            tc.uiPress(app.CustomDetectorNewCircle);
            diffraction = app.core.figures.Diffraction;
            sendKey(diffraction, "delete", {});
            tc.verifyEqual(height(app.CustomDetectorTable.Data), 1);

            tc.uiChoose(app.RealROIShape, "Rectangle");
            app.core.annotations.RealROI.Real.Selected = true;
            sendKey(app.core.figures.Real, "delete", {});
            tc.verifyEqual(string(app.RealROIShape.Value), "full");

            sendKey(diffraction, "f", {"control"});
            fft = app.core.analysis.Diffraction.FFTOfRegion;
            sendKey(diffraction, "f", {"control"});
            tc.verifyEqual(app.core.analysis.Diffraction.FFTOfRegion, fft);
            sendKey(app.core.figures.Real, "f", {"control"});
            realFFT = app.core.analysis.Real.FFTOfRegion;
            tc.verifyNotEqual(realFFT, fft);

            menu = app.core.image_axes.Diffraction.ContextMenu;
            item = findobj(menu, Tag="LineProfile");
            hgfeval(item.MenuSelectedFcn, item, []);
            profile = app.core.analysis.Diffraction.LineProfile;
            band = findobj(app.core.image_axes.Diffraction, Tag="LineProfileBand");
            previous = diff(boundsVector(band.YData));
            hgfeval(profile.Figure.KeyPressFcn, profile.Figure, ...
                struct("Key", "add", "Character", "+", "Modifier", {{}}));
            tc.verifyGreaterThan(diff(boundsVector(band.YData)), previous);

            realWindow = app.core.figures.Real;
            button = settings.ShowRealWindow;
            realWindow.Visible = "on";
            sendKey(profile.Figure, "2", {"control"});
            tc.verifyFalse(button.Value);
            sendKey(fft.Figure, "2", {"control"});
            tc.verifyTrue(button.Value);
            onColor = button.BackgroundColor;
            tc.uiPress(button);
            tc.verifyEqual(string(realWindow.Visible), "off");
            tc.verifyNotEqual(button.BackgroundColor, onColor);
            tc.uiPress(button);
            tc.verifyEqual(string(realWindow.Visible), "on");
            close(realWindow);
            tc.verifyFalse(button.Value);

            tc.uiPress(app.SwapDatasetMenu);
            tc.verifyFalse(isvalid(fft));
            tc.verifyFalse(isvalid(realFFT));
            tc.verifyFalse(isvalid(profile));
            tc.verifyFalse(isgraphics(band));
            tc.verifyEqual(string(app.core.figures.Import.Visible), "on");
            tc.verifyEqual(string(app.Mode.Value), "Preview");
            tc.verifyTrue(isfile(app.PreviewFrame_X_Y.ImageSource));
            tc.verifyEqual(string(app.PreviewFrame_X_Y.BackgroundColor), "none");
            grid = getpixelposition(app.PreviewButtonGrid, true);
            panel = getpixelposition(app.PreviewFrameControls, true);
            tc.verifyEqual(grid(1) + grid(3)/2, panel(1) + panel(3)/2, "AbsTol", 1);
            tc.verifyNumElements(app.PreviewButtonGrid.Children, 9);
            for preset = reshape(app.PreviewButtonGrid.Children, 1, [])
                tc.verifyEqual(preset.Position(3:4), [32 32]);
            end
            tc.uiPress(app.PreviewFrame_X_Y);
            tc.verifyEqual([app.PreviewFrameX.Value app.PreviewFrameY.Value], tc.SCAN);
            sendKey(app.core.figures.Preview, "f", {"control"});
            previewFFT = app.core.analysis.Preview.FFTOfRegion;
            tc.verifyTrue(isvalid(previewFFT));
            tc.uiPress(app.ShowImportWindow);
            tc.verifyFalse(isvalid(previewFFT));
        end

        function recoveryEnablesWindowsAndKeepsTheDataset(tc)
            app = tc.App;
            tc.importSynthetic();
            tc.uiPress(app.DetectorCustomMenu);
            dataset = app.core.data;
            revision = app.core.dataRevision;
            importer = app.core.ImportApp;

            for command = [app.EnableallUIsMenu, app.RecoverUIMenu]
                app.enable_windows(false);
                app.core.tmp_variables.drawing = true;
                tc.verifyFalse(app.core.enabled);
                tc.verifyEqual(string(importer.ImportPanel.Enable), "off");
                tc.verifyEqual(string(app.DetectorCustomMenu.Enable), "off");
                tc.verifyEqual(string(app.ModeMenuButton.Enable), "off");
                tc.verifyEqual(string(app.RecoverUIMenu.Enable), "on");

                tc.uiPress(command);
                tc.verifyTrue(app.core.enabled);
                tc.verifyFalse(app.core.tmp_variables.drawing);
                tc.verifyEqual(string(importer.ImportPanel.Enable), "on");
                tc.verifyEqual(string(app.DetectorCustomMenu.Enable), "on");
                tc.verifyEqual(string(app.Mode.Value), "Custom");
                tc.verifyEqual(app.core.dataRevision, revision);
                tc.verifyEqual(app.core.data, dataset);
            end

            tc.uiPress(app.RecoverUIMenu);
            tc.verifyTrue(app.core.enabled);
            tc.verifyEqual(app.core.dataRevision, revision);
        end

        function toolbarAndMainMenusOperateOnTheCurrentDataset(tc)
            app = tc.App;
            settings = app.core.SettingsApp;
            tc.importSynthetic();
            tc.verifyEqual(string(app.EmptyDatasetGrid.Visible), "off");
            tc.verifyTrue(contains(string(app.DatasetStatus.Text), "6 × 4 scan"));
            tc.verifyEqual(app.AnnularStepGrid.Parent, app.DiffractionCalibrationGrid);
            tc.verifyEqual(app.TransBeamR.Layout.Row, app.TransBeamRSpinner.Layout.Row);
            tc.verifyEqual(app.RealXLabel.Text, 'Frame X');

            tc.verifyEqual(app.Quant4D_Fig.Position(3), 378);
            tc.verifyGreaterThan(app.ModeMenuButton.Position(3), 120);
            tc.verifyGreaterThan(app.TransBeamR.Position(3), 30);
            tc.verifyFalse(any(string({settings.SettingsTabGroup.Children.Title}) == "Misc"));
            tc.verifyEqual(app.CalculationPolicyMenu.Parent, app.SettingsMenu);
            tc.verifyEqual(string(app.CalculationActiveMenu.Checked), "on");
            moving = struct("Source", app.TransBeamX, "EventName", "ValueChanging");
            finished = struct("Source", app.TransBeamX, "EventName", "ValueChanged");
            tc.uiPress(app.CalculationPassiveMenu);
            tc.verifyFalse(settings.to_update_image(finished));
            tc.uiPress(app.CalculationReducedMenu);
            tc.verifyFalse(settings.to_update_image(moving));
            tc.verifyTrue(settings.to_update_image(finished));
            tc.verifyEqual(string(app.CalculationPassiveMenu.Checked), "off");
            tc.verifyEqual(string(app.CalculationReducedMenu.Checked), "on");
            tc.uiPress(app.CalculationActiveMenu);
            tc.verifyTrue(settings.to_update_image(moving));

            tc.verifyEqual(settings.VariablesTab.Parent, settings.BlankTabGroup);
            tc.uiPress(app.debugShowAllVariablesMenu);
            tc.verifyEqual(settings.VariablesTab.Parent, settings.SettingsTabGroup);
            tc.verifyEqual(settings.SettingsTabGroup.SelectedTab, settings.VariablesTab);
            tc.verifyEqual(string(app.debugShowAllVariablesMenu.Checked), "on");
            settings.VariablesTree.SelectedNodes = app.core.variable_nodes.dataset_parameters;
            hgfeval(settings.VariablesTree.SelectionChangedFcn, settings.VariablesTree, []);
            tc.verifyNotEmpty(settings.VariablesTable.Data);
            tc.uiPress(app.debugShowAllVariablesMenu);
            tc.verifyEqual(settings.VariablesTab.Parent, settings.BlankTabGroup);
            tc.verifyEqual(settings.SettingsTabGroup.SelectedTab, settings.DisplayTab);
            tc.verifyEqual(string(app.debugShowAllVariablesMenu.Checked), "off");

            tc.verifyEqual(string(app.ShowDiffractionMenu.Checked), "on");
            tc.uiPress(app.ShowDiffractionMenu);
            tc.verifyEqual(string(app.core.figures.Diffraction.Visible), "off");
            tc.verifyEqual(string(app.ShowDiffractionMenu.Checked), "off");
            tc.uiPress(app.ShowAllImagesMenu);
            tc.verifyEqual(string(app.ShowDiffractionMenu.Checked), "on");
            tc.verifyEqual(string(app.ShowRealSpaceMaskMenu.Checked), "on");
            tc.uiPress(app.HideAllImagesMenu);
            tc.verifyEqual(string(app.ShowRealSpaceMaskMenu.Checked), "off");

            tc.uiPress(app.BrightnessButton);
            tc.verifyEqual(settings.SettingsTabGroup.SelectedTab, settings.DisplayTab);
            tc.uiPress(app.SwapDiffractionXYMenu);
            tc.verifyEqual(app.core.dataset_parameters.n_pixels, fliplr(tc.DET));

            tc.uiPress(app.DetectorCustomMenu);
            tc.verifyEqual(string(app.Mode.Value), "Custom");
            tc.verifyEmpty(app.CustomDetectorTable.Data);
            tc.verifyTrue(logical(app.DetectorCoordinateSystem.Enable));
            tc.verifyEqual(app.DetectorCoordinateSystem.Parent, app.CustomDetectorCoordinatesGrid);
            tc.uiChoose(app.DetectorCoordinatePosition, "Absolute");
            tc.verifyEqual(string(app.DetectorCoordinateSystem.Value), "Cartesian");
            tc.uiChoose(app.DetectorCoordinateSystem, "Polar");
            tc.verifyEqual(string(app.DetectorCoordinatePosition.Value), "Relative");
            tc.uiPress(app.CustomApertureMathsMenu);
            tc.verifyTrue(any(app.CustomDetectorTable.Data.Type == "Math"));
            tc.verifyEqual(settings.SettingsTabGroup.SelectedTab, settings.MathTab);
            tc.uiPress(app.CustomDetectorNewCircle);
            maskCount = height(app.CustomDetectorTable.Data);
            tc.uiPress(app.CustomDetectorDuplicateMask);
            tc.verifyEqual(height(app.CustomDetectorTable.Data), maskCount + 1);

            tc.uiPress(app.DetectorAnnularMenu);
            tc.verifyEqual(app.AnnularStepGrid.Parent, app.DiffractionCalibrationGrid);
            tc.verifyEqual(app.InnerAnnularRadiusSpinner.Layout.Row, app.OuterAnnularRadiusSpinner.Layout.Row);
        end

        function dataCubeMenuUsesTheNativeHdf5Importer(tc)
            app = tc.App;
            file = q4dtest.writeHDF5(fullfile(tc.TempDir, "cube.h5"), q4dtest.makeDataset());
            q4dtest.dialogs("queue", "file", file);
            tc.uiPress(app.OpenDataCubeMenu);
            tc.verifyEqual(string(app.core.ImportApp.ImportFilePath.Value), string(file));
            tc.verifyEqual(string(app.PreviewGrid.Visible), "on");
        end

        function iCoMButtonFollowsWindowVisibility(tc)
            tc.importSynthetic();
            tc.chooseMode("Center of Mass");
            app = tc.App;
            button = app.core.SettingsApp.ShowiCoMWindow;
            window = app.core.figures.iCoM;
            window.Visible = "off";
            tc.verifyFalse(button.Value);
            tc.uiPress(button);
            tc.verifyTrue(button.Value);
            tc.verifyEqual(string(window.Visible), "on");
            close(window);
            tc.verifyFalse(button.Value);
            tc.verifyEqual(string(window.Visible), "off");
        end
    end
end

function sendKey(fig, key, modifiers)
hgfeval(fig.WindowKeyPressFcn, fig, struct("Key", key, "Modifier", {modifiers}));
end

function result = boundsVector(data)
[lo, hi] = bounds(data, "all");
result = [lo hi];
end
