classdef CustomDetectorTest < q4dtest.AppTestCase
    %CUSTOMDETECTORTEST  Custom detectors, combination modes, Math masks
    %   (Python: tests/unit/test_custom_detector.py, tests/integration/test_custom_detector_ui.py).

    methods (TestMethodSetup)
        function load(tc)
            tc.importSynthetic();
            tc.chooseMode("Custom Detectors");
        end
    end

    methods (Test)
        function newCircleAddsRowAndMask(tc)
            tc.uiPress(tc.App.CustomDetectorNewCircle);
            tc.verifyEqual(height(tc.App.CustomDetectorTable.Data), 1);
            tc.verifyEqual(string(tc.App.CustomDetectorTable.Data.ID), "A");
            tc.verifySize(tc.App.core.masks.Custom.A, tc.DET);
        end

        function wheelStepsTheSelectedCoordinate(tc)
            % feedback 2026-12-22: the wheel over the coordinate table steps a number like a spinner
            app = tc.App;
            tc.uiPress(app.CustomDetectorNewCircle);
            ROI = app.core.annotations.Custom.A;
            x0 = ROI{1}.Center(1);
            table = app.CustomDetectorDetailsTable;
            table.Selection = [1 1];
            step = app.core.diff_scale;
            tc.verifyTrue(app.step_details_table(-1, overTable=true, shift=false));       % up: +1 px
            tc.verifyEqual(table.Data(1, 1), (x0 - app.core.center_rel(1))*step + step, "AbsTol", 1e-6);
            tc.verifyEqual(ROI{1}.Center(1), x0 + 1, "AbsTol", 1e-6);
            tc.verifyTrue(app.step_details_table(1, overTable=true, shift=true));         % down, Shift: -10 px
            tc.verifyEqual(ROI{1}.Center(1), x0 - 9, "AbsTol", 1e-6);
            tc.verifyFalse(app.step_details_table(1, overTable=false, shift=false));      % elsewhere: nothing
        end

        function centreAxisMovesMirrorAndResets(tc)
            % Python's CDAxis: a mask's centre axis can leave the beam centre; the mirror follows it
            app = tc.App;
            tc.uiPress(app.CustomDetectorNewCircle);
            tc.uiPress(app.CustomDetectorMirror);
            tc.uiPress(app.CustomDetectorAxis);
            pt = findobj(app.core.image_axes.Diffraction, "Tag", "Custom A axis");
            tc.assertNotEmpty(pt, "axis point shown");
            tc.verifyEqual(pt.Position, app.core.center, "AbsTol", 1e-9);
            ROI = app.core.annotations.Custom.A;
            new = app.core.center + [2 1];
            ROI{1}.UserData.Axis = new;                 % as a drag of the point does
            app.custom_detector_callbacks(struct("Source", app.UpdateImages, "EventName", "ButtonPushed"));
            tc.verifyEqual(ROI{2}.Center, 2*new - ROI{1}.Center, "AbsTol", 1e-6);
            item = findobj(pt.ContextMenu, "Tag", "ResetAxis");
            item.MenuSelectedFcn(item, []);
            tc.verifyEmpty(ROI{1}.UserData.Axis, "follows the beam again");
            tc.verifyEqual(ROI{2}.Center, 2*app.core.center - ROI{1}.Center, "AbsTol", 1e-6);
            tc.uiPress(app.CustomDetectorAxis);         % lock: the point goes away
            tc.verifyEmpty(findobj(app.core.image_axes.Diffraction, "Tag", "Custom A axis"));
        end

        function presetPolygonNeedsNoMouse(tc)
            % app.core.tmp_variables.next_polygon: a polygon from preset vertices (used once), not drawpolygon
            app = tc.App;
            v = app.core.center + [-3 -2; 3 -2; 0 3];
            app.core.tmp_variables.next_polygon = v;
            tc.uiPress(app.CustomDetectorNewPolygon);
            tc.verifyEqual(string(app.CustomDetectorTable.Data.Type), "Polygon");
            tc.verifyEqual(app.core.annotations.Custom.A{1}.Position, v, "AbsTol", 1e-9);
            tc.verifyFalse(isfield(app.core.tmp_variables, "next_polygon"), "used once");
            tc.verifyTrue(any(app.core.masks.Custom.A(:)), "the mask covers the polygon");
        end

        function idsRollOverPastZ(tc)
            for k = 1:27
                tc.uiPress(tc.App.CustomDetectorNewCircle);
            end
            ids = string(tc.App.CustomDetectorTable.Data.ID);
            tc.verifyEqual(ids([1 26 27]).', ["A" "Z" "AA"]);
            tc.verifyEqual(numel(unique(ids)), 27);
        end

        function fileMaskInvertChangesTheDetector(tc)
            % the File branch inverted `mask`, stored it, then the common code inverted it again
            m = false(tc.DET);  m(5:12, 3:9) = true;
            f = fullfile(tc.TempDir, "mask.png");
            imwrite(m.', f);                           % images are stored row-major (y, x)
            q4dtest.dialogs("queue", "file", f);
            tc.uiPress(tc.App.CustomDetectorNewFromFile);
            tc.verifyEqual(logical(tc.App.core.masks.Custom.A), m);

            tc.uiPress(tc.App.CustomDetectorInvert);
            tc.verifyEqual(logical(tc.App.core.masks.Custom.A), ~m);
            tc.verifyRealMatchesMask(~m);
        end

        function colorMixImageHasDisplayOrientation(tc)
            % RealColorMix was [nx ny 3] while plot_image expects the transposed [ny nx 3]
            tc.uiChoose(tc.App.CustomDetectorInterMask, 'Color Mix');
            tc.uiPress(tc.App.CustomDetectorNewCircle);
            tc.verifySize(tc.App.core.image_displays.Real.CData, [fliplr(tc.SCAN) 3]);
        end

        function unionOfTwoMasks(tc)
            tc.uiChoose(tc.App.CustomDetectorInterMask, 'Union');
            tc.uiPress(tc.App.CustomDetectorNewCircle);
            tc.uiPress(tc.App.CustomDetectorNewBandpass);
            expected = tc.App.core.masks.Custom.A | tc.App.core.masks.Custom.B;
            tc.verifyEqual(logical(tc.App.core.images.DiffractionMask), expected);
            tc.verifyRealMatchesMask(expected);
        end

        function mathMaskFollowsTheMasksItUses(tc)
            app = tc.App;
            tc.uiPress(app.CustomDetectorNewCircle);       % A
            tc.uiPress(app.CustomDetectorNewMath);         % B
            app.core.SettingsApp.MathFormula.Value = {'~A'};
            tc.uiPress(app.core.SettingsApp.Evaluate);
            tc.uiPress(app.CustomDetectorNewMath);         % C, from B
            app.core.SettingsApp.MathFormula.Value = {'B & 1'};
            tc.uiPress(app.core.SettingsApp.Evaluate);

            app.CustomDetectorTable.Selection = 1;
            app.mock_UI_callbacks(app.CustomDetectorTable);
            before = app.core.masks.Custom.A;
            ROI = app.core.annotations.Custom.A;
            ROI{1}.Center = ROI{1}.Center + [4 0];
            app.custom_detector_callbacks(struct("Source", app.UpdateImages, "EventName", "ButtonPushed"));
            masks = app.core.masks.Custom;
            tc.verifyNotEqual(masks.A, before);
            tc.verifyEqual(logical(masks.B), ~logical(masks.A));
            tc.verifyEqual(logical(masks.C), ~logical(masks.A));
            tc.verifyEqual(app.CustomDetectorTable.Selection, 1, "the selection stays");
            formulas = [string(app.core.annotations.Custom.B{1}.UserData.Math) ...
                        string(app.core.annotations.Custom.C{1}.UserData.Math)];
            tc.verifyEqual(formulas, ["~A" "B & 1"]);
        end

        function masksFollowTheBeam(tc)
            % only the selected mask was made again after the beam centre had been changed
            app = tc.App;
            tc.uiPress(app.CustomDetectorNewWedge);        % A: from the beam centre
            tc.uiPress(app.CustomDetectorNewMath);         % B
            app.core.SettingsApp.MathFormula.Value = {'~A'};
            tc.uiPress(app.core.SettingsApp.Evaluate);
            tc.uiPress(app.CustomDetectorNewCircle);       % C: selected
            before = app.core.masks.Custom.A;
            tc.chooseMode("Alignment");
            tc.uiType(app.TransBeamXSpinner, app.TransBeamXSpinner.Value + 3);
            tc.chooseMode("Custom Detectors");
            masks = app.core.masks.Custom;
            tc.verifyNotEqual(masks.A, before);
            tc.verifyEqual(logical(masks.B), ~logical(masks.A));
            app.CustomDetectorTable.Selection = 1;         % as selecting it makes it
            app.mock_UI_callbacks(app.CustomDetectorTable);
            tc.verifyEqual(app.core.masks.Custom.A, masks.A);
        end

        function mathMaskCombinesOthers(tc)
            app = tc.App;
            tc.showDebugMenu();
            settings = app.core.SettingsApp;
            tc.verifyEqual(settings.MathTab.Parent, settings.BlankTabGroup);
            tc.verifyTrue(isempty(settings.VariablesWindow) || ~isvalid(settings.VariablesWindow));
            tc.verifyGreaterThan(settings.BlankTabGroup.Position(1), settings.Settings_Fig.Position(3));

            tc.uiPress(app.debugShowAllVariablesMenu);
            tc.verifyTrue(isvalid(settings.VariablesWindow));
            tc.verifyEqual(settings.MathTab.Parent, settings.BlankTabGroup);
            tc.uiPress(app.CustomDetectorNewCircle);       % A
            tc.uiPress(app.CustomDetectorNewBandpass);     % B
            tc.uiPress(app.CustomDetectorNewMath);         % C
            tc.verifyEqual(settings.MathTab.Parent, settings.SettingsTabGroup);
            tc.verifyTrue(isvalid(settings.VariablesWindow));
            tc.verifyEqual(settings.SettingsTabGroup.SelectedTab, settings.MathTab);

            tc.uiPress(app.debugShowAllVariablesMenu);
            tc.verifyTrue(isempty(settings.VariablesWindow) || ~isvalid(settings.VariablesWindow));
            tc.verifyEqual(settings.SettingsTabGroup.SelectedTab, settings.MathTab);
            settings.MathFormula.Value = {'A & ~B'};
            tc.uiPress(settings.Evaluate);
            tc.verifyEqual(logical(app.core.masks.Custom.C), ...
                           logical(app.core.masks.Custom.A) & ~logical(app.core.masks.Custom.B));

            tc.uiPress(app.debugShowAllVariablesMenu);
            tc.uiPress(app.DetectorAlignmentMenu);
            tc.verifyEqual(settings.MathTab.Parent, settings.BlankTabGroup);
            tc.verifyTrue(isvalid(settings.VariablesWindow));
            tc.uiPress(app.DetectorCustomMenu);
            tc.uiPress(app.CustomApertureMathsMenu);
            tc.verifyEqual(settings.SettingsTabGroup.SelectedTab, settings.MathTab);
            app.CustomDetectorTable.Selection = find(app.CustomDetectorTable.Data.ID == "C");
            app.mock_UI_callbacks(app.CustomDetectorTable);
            tc.verifyEqual(string(settings.MathFormula.Value), "A & ~B");
            settings.MathFormula.Value = {'A | B'};
            tc.uiPress(settings.Evaluate);
            tc.verifyEqual(logical(app.core.masks.Custom.C), ...
                           logical(app.core.masks.Custom.A) | logical(app.core.masks.Custom.B));
            tc.uiPress(app.CustomDetectorDeleteMask);
            tc.verifyEqual(settings.MathTab.Parent, settings.BlankTabGroup);
            tc.verifyTrue(isvalid(settings.VariablesWindow));
            tc.verifyEqual(settings.SettingsTabGroup.SelectedTab, settings.DisplayTab);
        end

        function duplicateKeepsSeparateIdentityAndGeometry(tc)
            app = tc.App;
            tc.uiPress(app.CustomDetectorNewCircle);
            menu = app.custom_detector_duplicate;
            app.custom_detector_callbacks(struct("Source", menu, "EventName", "MenuSelected"));
            tc.verifyEqual(string(app.CustomDetectorTable.Data.ID).', ["A" "B"])
            first = app.core.annotations.Custom.A;
            copy = app.core.annotations.Custom.B;
            tc.verifyEqual(copy{1}.Center, first{1}.Center)
            tc.verifyNotEqual(copy{1}.Color, first{1}.Color)
            copy{1}.Center = copy{1}.Center + [1 0];
            tc.verifyNotEqual(copy{1}.Center, first{1}.Center)
        end

        function deleteSelectedMask(tc)
            tc.uiPress(tc.App.CustomDetectorNewCircle);
            tc.uiPress(tc.App.CustomDetectorNewCircle);
            tc.uiPress(tc.App.CustomDetectorDeleteMask);
            tc.verifyEqual(string(tc.App.CustomDetectorTable.Data.ID), "A");
            tc.verifyFalse(isfield(tc.App.core.masks.Custom, "B"));
        end
    end

    methods
        function verifyRealMatchesMask(tc, mask)
            expected = reshape(double(mask(:)).'*double(gather(tc.App.core.data)), tc.SCAN);
            tc.verifyEqual(double(tc.App.core.images.Real), expected, "RelTol", 1e-4);
        end
    end
end
