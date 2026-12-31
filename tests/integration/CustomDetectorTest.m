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

        function wheelStepsTheSecondGridRadius(tc)
            app = tc.App;
            tc.uiPress(app.CustomDetectorNewGrid);
            ROI = app.core.annotations.Custom.A;
            r = ROI{1}.Radius;
            app.CustomDetectorDetailsTable.Selection = [2 3];
            app.step_details_table(-1, overTable=true, shift=false);
            tc.verifyEqual([ROI{1}.Radius ROI{2}.Radius], [r r] + 1, "AbsTol", 1e-6);
        end

        function typingSlipsArePutBack(tc)
            % ",7" typed for ".7" (Python: test_custom_table_entries.py)
            app = tc.App;
            tc.uiPress(app.CustomDetectorNewGrid);
            ROI = app.core.annotations.Custom.A;
            table = app.CustomDetectorDetailsTable;
            before = table.Data;
            old = {ROI{1}.Center, ROI{1}.Radius, ROI{2}.Center, ROI{2}.Radius};
            slips = {[1 3], ",7", 7; [2 3], ",7", NaN; [1 3], "", NaN; [2 1], "x", NaN; [1 3], "-2", -2; ...
                     [1 3], "inf", Inf; [2 3], "1e5", 1e5};
            for k = 1:size(slips, 1)
                at = slips{k, 1};
                table.Data(at(1), at(2)) = slips{k, 3};         % what the table made of it
                app.custom_detector_callbacks(struct("Source", table, "EventName", "CellEdit", "Indices", at, ...
                    "EditData", char(slips{k, 2}), "PreviousData", before(at(1), at(2))));
                tc.verifyEqual(table.Data, before, "AbsTol", 1e-9);
                tc.verifyEqual({ROI{1}.Center, ROI{1}.Radius, ROI{2}.Center, ROI{2}.Radius}, old);
                tc.verifyTrue(startsWith(strip(string(app.DatasetStatus.Text)), "Not changed"));
            end
            table.Data(2, 3) = before(2, 3)/2;                  % a good one still works, for both apertures
            app.custom_detector_callbacks(struct("Source", table, "EventName", "CellEdit", "Indices", [2 3], ...
                "EditData", num2str(before(2, 3)/2), "PreviousData", before(2, 3)));
            tc.verifyEqual([ROI{1}.Radius ROI{2}.Radius], [old{2} old{4}]/2, "AbsTol", 1e-9);
            tc.verifyFalse(contains(string(app.DatasetStatus.Text), "Not changed"), "the message goes");

            ROI{1}.Radius = 500;                                % dragged beyond the limit for a typed radius
            ROI{2}.Radius = 500;
            app.custom_detector_callbacks(struct("Source", app.UpdateImages, "EventName", "ButtonPushed"));
            table.Data(1, 3) = before(1, 3);                    % can still be made smaller again
            app.custom_detector_callbacks(struct("Source", table, "EventName", "CellEdit", "Indices", [1 3], ...
                "EditData", num2str(before(1, 3)), "PreviousData", table.Data(2, 3)));
            tc.verifyEqual([ROI{1}.Radius ROI{2}.Radius], [old{2} old{4}], "AbsTol", 1e-9);

            list = app.CustomDetectorTable;
            list.Data.Weight(1) = NaN;
            app.custom_detector_callbacks(struct("Source", list, "EventName", "CellEdit", "Indices", [1 6], ...
                "EditData", ',7', "PreviousData", 1));
            tc.verifyEqual(double(list.Data.Weight(1)), 1);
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

        function snapToDiskCentresTheAperture(tc)
            % right-click > Snap to Disk (Python: tests/integration/test_snap_to_disk.py)
            app = tc.App;
            [disk, pattern] = tc.weakDisk();
            app.core.images.Diffraction = pattern;
            tc.uiPress(app.CustomDetectorNewCircle);
            ROI = app.core.annotations.Custom.A;
            ROI{1}.Radius = 1;                      % the fit uses the beam's radius, not the aperture's
            r = ROI{1}.Radius;
            ROI{1}.Center = disk + [1 -0.8];
            item = findobj(ROI{1}.ContextMenu, "Tag", "SnapToDisk");
            tc.assertNumElements(item, 1)
            item.MenuSelectedFcn(item, []);
            tc.verifyLessThan(norm(ROI{1}.Center - disk), 0.5);
            tc.verifyEqual(ROI{1}.Radius, r, "the aperture keeps its radius");
            tc.assertEqual(string(app.DetectorCoordinateSystem.Value), "Polar", "the default");
            d = ROI{1}.Center - app.core.center_rel;            % the table follows: distance, angle, radius
            tc.verifyEqual(app.CustomDetectorDetailsTable.Data, ...
                [norm(d)*app.core.diff_scale, mod(atan2d(d(2), d(1)), 360), r*app.core.diff_scale], "AbsTol", 1e-6);
            tc.verifyTrue(startsWith(strip(string(app.DatasetStatus.Text)), "Snapped to disk: moved"));

            app.core.images.Diffraction = 10 + 0*pattern;           % nothing to find
            old = ROI{1}.Center;
            item.MenuSelectedFcn(item, []);
            tc.verifyEqual(ROI{1}.Center, old, "nothing moves");
            tc.verifyEqual(strip(string(app.DatasetStatus.Text)), "No disk found here");
            app.clear_status("No disk found here")
            tc.verifyTrue(contains(string(app.DatasetStatus.Text), " scan"), "back to the summary");
        end

        function snapToDiskMovesOneGridAperture(tc)
            app = tc.App;
            [disk, pattern] = tc.weakDisk();
            app.core.images.Diffraction = pattern;
            tc.uiPress(app.CustomDetectorNewGrid);
            ROI = app.core.annotations.Custom.A;
            first = ROI{1}.Center;
            ROI{2}.Center = disk + [-0.9 0.7];
            item = findobj(ROI{2}.ContextMenu, "Tag", "SnapToDisk");
            tc.assertNumElements(item, 1)
            item.MenuSelectedFcn(item, []);
            tc.verifyLessThan(norm(ROI{2}.Center - disk), 0.5);
            tc.verifyEqual(ROI{1}.Center, first);
        end

        function fitLatticeFromTheMenu(tc)
            % right-click a Grid's aperture > Fit Lattice (Python: tests/integration/test_snap_to_disk.py)
            app = tc.App;
            b0 = app.core.center;
            [a, b, origin, pattern] = tc.lattice(b0 + [0.4 -0.3]);
            app.core.images.Diffraction = pattern;
            tc.uiPress(app.CustomDetectorNewGrid);
            ROI = app.core.annotations.Custom.A;
            ROI{1}.Radius = 1;
            r = ROI{1}.Radius;
            ROI{1}.Center = origin + a + [0.7 -0.6];
            ROI{2}.Center = origin + b + [-0.6 -0.7];
            item = findobj(ROI{2}.ContextMenu, "Tag", "FitLattice");
            tc.assertNumElements(item, 1)
            item.MenuSelectedFcn(item, []);
            tc.verifyEqual([ROI{1}.Center; ROI{2}.Center] - b0, [a; b], "AbsTol", 0.4, "about the beam centre");
            tc.verifyEqual(ROI{1}.Radius, r, "the apertures keep their radius");
            text = strip(string(app.DatasetStatus.Text));
            tc.verifyTrue(startsWith(text, "Lattice fitted: 5.") && endsWith(text, " px off)"), text);

            tc.uiPress(app.CustomDetectorAxis);                 % shown: the origin is fitted too
            ROI = app.core.annotations.Custom.A;
            item = findobj(ROI{1}.ContextMenu, "Tag", "FitLattice");
            item.MenuSelectedFcn(item, []);
            point = findobj(app.core.image_axes.Diffraction, "Tag", "Custom A axis");
            tc.verifyEqual([point.Position; ROI{1}.Center; ROI{2}.Center], [origin; origin + a; origin + b], "AbsTol", 0.4);
            tc.uiPress(app.CustomDetectorAxis);

            app.core.images.Diffraction = 10 + 0*pattern;       % nothing to find
            old = [ROI{1}.Center; ROI{2}.Center];
            item.MenuSelectedFcn(item, []);
            tc.verifyEqual([ROI{1}.Center; ROI{2}.Center], old, "nothing moves");
            tc.verifyEqual(strip(string(app.DatasetStatus.Text)), "No lattice found here");
        end

        function aCircleHasNoFitLattice(tc)
            tc.uiPress(tc.App.CustomDetectorNewCircle);
            ROI = tc.App.core.annotations.Custom.A;
            tc.verifyEmpty(findobj(ROI{1}.ContextMenu, "Tag", "FitLattice"));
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
            chosen = [0.2 0.4 0.6];                 % a color picked by the user, not the one of the ID
            original = app.core.annotations.Custom.A;
            original{1}.UserData.Color = chosen;
            original{1}.Color = chosen;
            menu = app.CDDelDuplicateMenu;
            tc.verifyEqual(menu.Parent, app.CDDelContext)
            tc.verifyNotEmpty(menu.MenuSelectedFcn)
            app.custom_detector_callbacks(struct("Source", menu, "EventName", "MenuSelected"));
            tc.verifyEqual(string(app.CustomDetectorTable.Data.ID).', ["A" "B"])
            first = app.core.annotations.Custom.A;
            copy = app.core.annotations.Custom.B;
            tc.verifyEqual(copy{1}.Center, first{1}.Center)
            tc.verifyEqual(copy{1}.UserData.Color, chosen)
            tc.verifyEqual(copy{1}.Color, chosen, "AbsTol", 1e-6)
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
        function [disk, pattern] = weakDisk(tc)
            % A diffraction image (kx, ky) with a strong beam and a disk 100 times weaker, radius 3 px
            disk = [17.4 9.3];
            [y, x] = meshgrid(1:tc.DET(2), 1:tc.DET(1));
            shape = @(c) 0.5*(1 - tanh((hypot(x - c(1), y - c(2)) - 3)/0.5));
            pattern = 10 + 1e4*shape([5.5 6]) + 100*shape(disk);
            tc.App.TransBeamR.Value = 3;
        end

        function [a, b, origin, pattern] = lattice(tc, origin)
            % A diffraction image (kx, ky) with weak disks of radius 1.6 px on a lattice about a strong beam
            a = [5.3 0.5];
            b = [-0.7 5.1];
            [y, x] = meshgrid(1:tc.DET(2), 1:tc.DET(1));
            pattern = 10 + 0*x;
            for i = -5:5
                for j = -5:5
                    c = origin + i*a + j*b;
                    height = 100 + 9900*(i == 0 && j == 0);
                    pattern = pattern + height*0.5*(1 - tanh((hypot(x - c(1), y - c(2)) - 1.6)/0.4));
                end
            end
            tc.App.TransBeamR.Value = 1.6;
        end

        function verifyRealMatchesMask(tc, mask)
            expected = reshape(double(mask(:)).'*double(gather(tc.App.core.data)), tc.SCAN);
            tc.verifyEqual(double(tc.App.core.images.Real), expected, "RelTol", 1e-4);
        end
    end
end
