classdef DetectorModesTest < q4dtest.AppTestCase
    %DETECTORMODESTEST  Alignment / Annular / CoM / DPC / Virtual / Custom
    %   (Python: test_detector_modes.py, test_dpc_com_overlays.py, test_axis_direction.py).

    properties (TestParameter)
        mode = {"Alignment", "Annular", "Center of Mass", "Segmented (DPC)", ...
                "Virtual Aperture", "Custom Detectors"}
        detectorRotation = {0, 30, -75}
    end

    methods (TestMethodSetup)
        function load(tc)
            tc.importSynthetic();
        end
    end

    methods (Test)
        function everyModeProducesARealSpaceImage(tc, mode)
            tc.chooseMode(mode);
            tc.verifySize(tc.App.core.images.Real, tc.SCAN);
            tc.verifySize(tc.App.core.images.DiffractionMask, tc.DET);
        end

        function annularImageMatchesDrawnMask(tc)
            % BF/ADF came from summed annular bins incl. the bin starting AT the outer radius
            tc.chooseMode("Annular");
            tc.uiType(tc.App.OuterAnnularRadiusSpinner, 0.5*tc.App.OuterAnnularRadiusSpinner.Limits(2));
            tc.verifyRealMatchesMask(tc.App.core.masks.annular);
        end

        function annularRangeUpdatesSpinnersOverlayAndImage(tc)
            tc.chooseMode("Annular");
            app = tc.App;
            slider = app.AnnularRadiusRange;
            step = app.AnnularStep.Value/app.mradPx.Value;
            target = round([2 6]/step)*step;
            previous = slider.Value;
            event = struct("Source", slider, "Value", target, "EventName", "ValueChanging");
            hgfeval(slider.ValueChangingFcn, slider, event);
            tc.verifyEqual(slider.Value, previous);
            tc.verifyEqual([app.core.annotations.inner_annulus.Radius app.core.annotations.outer_annulus.Radius], ...
                target, "AbsTol", 1e-10);
            tc.verifyEqual([app.InnerAnnularRadiusSpinner.Value app.OuterAnnularRadiusSpinner.Value], ...
                target*app.core.diff_scale, "AbsTol", 1e-10);
            expected = tc.pixelsBetween(target);        % the detector ends at the circles drawn
            tc.verifyEqual(app.core.masks.annular, expected);
            tc.verifyRealMatchesMask(expected);

            tc.uiType(slider, target);
            tc.uiPress(app.AnnularRadiusLink);
            tc.uiType(slider, target + [step 0]);
            tc.verifyEqual(slider.Value, target + step, "AbsTol", 1e-10);
            tc.uiPress(app.AnnularRadiusLink);
            tc.uiType(app.OuterAnnularRadiusSpinner, (target(2) + 3*step)*app.core.diff_scale);
            tc.verifyEqual(slider.Value, target + [step 3*step], "AbsTol", 1e-10);
            tc.verifyRealMatchesMask(app.core.masks.annular);
        end

        function detectorEndsAtTheDrawnOuterCircle(tc)
            tc.chooseMode("Annular");
            app = tc.App;
            step = app.core.common_parameters.annular_edges(2);
            tc.uiType(app.InnerAnnularRadiusSpinner, 0);
            tc.uiType(app.OuterAnnularRadiusSpinner, 4*step*app.core.diff_scale);
            [x, y] = ndgrid(1:tc.DET(1), 1:tc.DET(2));
            r = hypot(x - app.core.center(1), y - app.core.center(2));
            inside = app.core.masks.annular;
            tc.verifyLessThan(max(r(inside)), 4*step + 1e-6);
            tc.verifyGreaterThan(min(r(~inside)), 4*step - 1e-6);
            % the radii stay a ring apart, and the outermost ring can be reached
            tc.uiType(app.OuterAnnularRadiusSpinner, 0);
            tc.verifyEqual(app.AnnularRadiusRange.Value, [0 step], "AbsTol", 1e-9);
            tc.verifyTrue(any(app.core.masks.annular, "all"));
            tc.uiType(app.OuterAnnularRadiusSpinner, app.OuterAnnularRadiusSpinner.Limits(2));
            tc.verifyTrue(all(app.core.masks.annular, "all"));
        end

        function dpcUsesThePixelsOfTheAnnularDetector(tc)
            tc.chooseMode("Segmented (DPC)");
            app = tc.App;
            tc.uiType(app.OuterAnnularRadiusSpinner, 0.6*app.OuterAnnularRadiusSpinner.Limits(2));
            tc.verifyEqual(sum(app.core.masks.Seg, 1), double(reshape(app.core.masks.annular, 1, [])));
        end

        function backgroundIsOfICoMOnly(tc)
            tc.chooseMode("Center of Mass");
            app = tc.App;
            tc.verifyEqual(string(app.icom_background.Value), "plane");
            before = app.core.images;
            tc.uiChoose(app.icom_background, "None");
            after = app.core.images;
            tc.verifyEqual(after.CoMX, before.CoMX);
            tc.verifyEqual(after.dCoM, before.dCoM);
            tc.verifyNotEqual(after.iCoM, before.iCoM);
            tc.verifyEqual(after.iCoM, quant4d.integrateCoM(after.CoMX, after.CoMY, ...
                app.core.common_parameters.bandpass/tc.SCAN(1)), "AbsTol", 1e-9);
        end

        function halfTurnInvertsICoM(tc)
            tc.chooseMode("Center of Mass");
            app = tc.App;
            tc.verifyNotEqual(string(app.scan_sign_label.Text), "", "Auto ran: says what it assumed");
            direction = app.ScanDirectionSlider.Value;
            before = app.core.images.iCoM;
            tc.uiPress(findobj(app.ScanDirectionGrid, "Tag", "ScanTurn"));
            tc.verifyEqual(mod(app.ScanDirectionSlider.Value - direction, 360), 180, "AbsTol", 1e-9);
            tc.verifyEqual(app.ScanDirectionSpinner.Value, app.ScanDirectionSlider.Value);
            tc.verifyEqual(app.core.images.iCoM, -before, "AbsTol", 1e-9*max(abs(before), [], "all") + 1e-12);
            tc.verifyEqual(string(app.scan_sign_label.Text), "");
        end

        function twoScanLinesHaveNoCurlToFit(tc)
            % AutoCurl raised on the first CoM visit with fewer than 3 positions along an axis
            data = tc.Data(:, :, :, 1:2);
            p = q4dtest.writeRaw(fullfile(tc.TempDir, "lines.bin"), data);
            tc.importFile(p, Dims=[tc.DET tc.SCAN(1) 2]);
            tc.chooseMode("Center of Mass");
            tc.verifySize(tc.App.core.images.iCoM, [tc.SCAN(1) 2]);
            tc.verifySubstring(char(tc.App.scan_sign_label.Text), '3 × 3');
        end

        function detectorsThatShareARadiusShareNoPixels(tc)
            % the ring outside the outer radius was counted too (Python up to 1.5.0, MATLAB 3.3-3.7)
            tc.chooseMode("Annular");
            app = tc.App;
            step = app.AnnularStep.Value/app.mradPx.Value;
            slider = app.AnnularRadiusRange;
            maximum = slider.Limits(2);
            tc.verifyEqual(maximum/step, round(maximum/step), "AbsTol", 1e-6, "whole rings");
            tc.uiType(slider, [0 3*step]);
            inside = app.core.masks.annular;
            image = double(gather(app.core.images.Real));
            tc.uiType(slider, [3*step maximum]);
            outside = app.core.masks.annular;
            tc.verifyFalse(any(inside & outside, "all"));
            tc.verifyTrue(all(inside | outside, "all"), "together they are the whole pattern");
            total = reshape(sum(double(gather(app.core.data)), 1), tc.SCAN);     % on the GPU, if there is one
            tc.verifyEqual(image + double(gather(app.core.images.Real)), total, "RelTol", 1e-4);
        end

        function radiiStayOneRingApart(tc)
            tc.chooseMode("Annular");
            app = tc.App;
            step = app.AnnularStep.Value/app.mradPx.Value;
            tc.uiType(app.AnnularRadiusRange, [2 4]*step);
            tc.uiType(app.InnerAnnularRadiusSpinner, 4*step*app.core.diff_scale);
            tc.verifyEqual(app.AnnularRadiusRange.Value, [3 4]*step, "AbsTol", 1e-10);
            tc.uiType(app.OuterAnnularRadiusSpinner, step*app.core.diff_scale);
            tc.verifyEqual(app.AnnularRadiusRange.Value, [3 4]*step, "AbsTol", 1e-10);
            tc.verifyTrue(any(app.core.masks.annular, "all"));
            tc.verifyRealMatchesMask(app.core.masks.annular);
        end

        function comUsesThePixelsInsideTheCircle(tc)
            tc.chooseMode("Center of Mass");
            app = tc.App;
            step = app.AnnularStep.Value/app.mradPx.Value;
            tc.uiType(app.AnnularRadiusRange, [0 4]*step);
            mask = tc.pixelsBetween([0 4]*step);
            tc.verifyEqual(app.core.masks.annular, mask);
            [x, y] = quant4d.centerOfMass(gather(app.core.data), mask, app.core.center, tc.SCAN);
            tc.verifyEqual(double(gather(app.core.images.CoMMag)), double(hypot(x, y)), "AbsTol", 1e-3);
        end

        function virtualApertureInputsAreInline(tc)
            tc.chooseMode("Virtual Aperture");
            app = tc.App;
            sliders = [app.VirtualApertureR app.VirtualApertureX app.VirtualApertureY ...
                app.VirtualApertureMirrorRotation];
            spinners = [app.VirtualApertureRSpinner app.VirtualApertureXSpinner app.VirtualApertureYSpinner ...
                app.VirtualApertureMirrorRotationSpinner];
            for k = 1:numel(sliders)
                tc.verifyEqual(sliders(k).Layout.Row, spinners(k).Layout.Row);
                tc.verifyLessThan(sliders(k).Layout.Column, spinners(k).Layout.Column);
            end
            tc.uiType(app.VirtualApertureRSpinner, mean(app.VirtualApertureRSpinner.Limits));
            tc.verifyEqual(app.VirtualApertureRSpinner.Value, ...
                app.VirtualApertureR.Value*app.core.diff_scale, "AbsTol", 1e-10);
            tc.verifyRealMatchesMask(app.core.images.DiffractionMask);
        end

        function annularImageFollowsCalibrationChange(tc)
            % annular_images were cached on the beam centre only; changing the convergence
            % angle (mrad/px) or AnnularStep left stale bins
            tc.chooseMode("Annular");
            tc.chooseMode("Alignment");
            tc.uiType(tc.App.Alpha, 7.3);
            tc.chooseMode("Annular");
            tc.verifyRealMatchesMask(tc.App.core.masks.annular);
        end

        function annularCacheIsSharedAndInvalidatedByCalibration(tc)
            app = tc.App;
            tc.chooseMode("Annular");
            cache = app.core.images.annular_images;
            key = app.core.previous_values.annular_key;
            tc.verifyNotEmpty(cache.x);
            for mode = ["Center of Mass", "Segmented (DPC)", "Annular"]
                tc.chooseMode(mode);
                tc.verifyEqual(app.core.previous_values.annular_key, key);
                tc.verifyEqual(app.core.images.annular_images, cache);
            end
            tc.chooseMode("Alignment");
            step = app.AnnularStep.Value/2;
            tc.uiType(app.AnnularStep, step);
            tc.uiType(app.Alpha, app.Alpha.Value*1.25);
            tc.chooseMode("Annular");
            tc.verifyNotEqual(app.core.previous_values.annular_key, key);
            % the step follows the new alpha: a whole number of steps fits in it
            steps = app.Alpha.Value/app.AnnularStep.Value;
            tc.verifyEqual(steps, round(steps), "AbsTol", 0.01);
            tc.verifyRealMatchesMask(app.core.masks.annular);
        end

        function customMathsIsAvailableOnlyInCustomMode(tc)
            app = tc.App;
            tc.verifyEqual(string(app.CustomApertureMathsMenu.Enable), "off");
            app.CustomApertureMathsMenu.MenuSelectedFcn(app.CustomApertureMathsMenu, ...
                struct("Source", app.CustomApertureMathsMenu));
            tc.verifyEqual(string(app.Mode.Value), "Alignment");
            tc.chooseMode("Custom Detectors");
            tc.verifyEqual(string(app.CustomApertureMathsMenu.Enable), "on");
        end

        function radiusEditKeepsAlphaConsistent(tc)
            % move_transmitted_beam computed mrad/px from the OLD radius
            tc.uiType(tc.App.Alpha, 20);
            tc.uiType(tc.App.TransBeamRSpinner, 4);
            tc.verifyEqual(tc.App.mradPx.Value, tc.App.Alpha.Value/tc.App.TransBeamR.Value, ...
                           "RelTol", 1e-9);
        end

        function dpcConvergesToCoMWithFineSegments(tc, detectorRotation)
            % With many segments and rungs the DPC estimate must approach true CoM. Catches the
            % degree/radian centroid factor (x57.3) and the doubled detector rotation.
            tc.chooseMode("Center of Mass");
            com = complex(tc.App.core.images.CoMX, tc.App.core.images.CoMY);

            tc.chooseMode("Segmented (DPC)");
            tc.uiType(tc.App.NSeg, 32);
            tc.uiType(tc.App.NRung, 16);
            tc.uiType(tc.App.DetectorRotationSpinner, detectorRotation);
            dpc = complex(tc.App.core.images.CoMX, tc.App.core.images.CoMY);

            % least-squares factor dpc = k*com over all probe positions; comparing the means
            % was ill-conditioned (the mean CoM is small once the beam is centred)
            k = q4dtest.AppTestCase.fieldRatio(dpc, com);
            tc.verifyEqual(abs(k), 1, "RelTol", 0.05, "magnitude");
            tc.verifyEqual(angle(k), 0, "AbsTol", deg2rad(2), "direction");
        end

        function bandPassIsFrequencyAndSurvivesBeamMoves(tc)
            % As the Python version: spatial frequencies in Fourier pixels of the scan, defaulting
            % to "no filter" [0, corner of the transform]; C10: moving the beam must not reset it
            n = tc.SCAN;
            tc.verifyEqual(tc.App.core.SettingsApp.BandpassFilter.Value, [0 ceil(n(1)*hypot(floor(n(1)/2)/n(1), floor(n(2)/2)/n(2)))]);
            tc.chooseMode("Center of Mass");
            tc.uiType(tc.App.core.SettingsApp.BandpassFilterLow, 2);
            tc.chooseMode("Alignment");
            tc.uiType(tc.App.TransBeamXSpinner, tc.App.TransBeamXSpinner.Value + 1);
            tc.verifyEqual(tc.App.core.SettingsApp.BandpassFilterLow.Value, 2);
        end

        function firstCoMVisitRunsAutoCurl(tc)
            % as the Python version: the first CoM/DPC visit aligns the scan direction, starts the
            % detector at the centre and shows the real-space, iCoM and dCoM windows
            tc.chooseMode("Center of Mass");
            tc.verifyTrue(tc.App.core.common_parameters.scan_direction_initialized);
            tc.verifyEqual(tc.App.AnnularRadiusRange.Value(1), 0);
            for id = ["iCoM" "dCoM" "Real"]
                tc.verifyEqual(string(tc.App.core.figures.(id).Visible), "on", id);
            end
            tc.verifyEqual(string(tc.App.core.figures.CoMPhMag.Visible), "off");
        end

        function autoCurlRunsFromAlignmentAfterAStateWithoutScanDirection(tc)
            % feedback 2026-12-22: Alignment -> CoM did not run AutoCurl. A state without a scan
            % direction (an undo, an autosave) no longer marks it as aligned.
            tc.chooseMode("Alignment");
            s = tc.App.capture_state("annular");
            if isfield(s.annular, "scan_dir_deg")
                s.annular = rmfield(s.annular, "scan_dir_deg");
            end
            tc.App.apply_state(s, "annular");
            tc.verifyFalse(tc.App.core.common_parameters.scan_direction_initialized);
            tc.chooseMode("Center of Mass");
            tc.verifyTrue(tc.App.core.common_parameters.scan_direction_initialized);
        end

        function modeWindowsFollowTheUsersChoice(tc)
            % iCoM/dCoM and (in Custom Detectors) the diffraction and real-space images come up
            % by default; a window the user showed or hid by hand stays that way
            app = tc.App;
            settings = app.core.SettingsApp;
            tc.chooseMode("Center of Mass");
            tc.verifyEqual(string(settings.MomentWindowsLabel.Text), "Center of Mass");
            close(app.core.figures.iCoM);                       % hidden by the user
            tc.uiPress(settings.ShowCoMXWindow);                % shown by the user
            tc.chooseMode("Annular");
            tc.chooseMode("Segmented (DPC)");
            tc.verifyEqual(string(app.core.figures.iCoM.Visible), "off");
            tc.verifyEqual(string(app.core.figures.CoMX.Visible), "on");
            tc.verifyEqual(string(app.core.figures.dCoM.Visible), "on");
            tc.verifyTrue(contains(string(app.core.figures.CoMX.Name), "DPC"));
            tc.chooseMode("Custom Detectors");
            tc.verifyEqual(string(settings.MomentWindowsLabel.Text), "Center of Mass");
            tc.verifyFalse(contains(string(app.core.figures.CoMX.Name), "DPC"));
            tc.verifyFalse(any(contains(string(get(app.core.ui_groups.CoM_buttons, "Text")), "DPC")));
            tc.verifyEqual(string(app.core.figures.Diffraction.Visible), "on");
            tc.verifyEqual(string(app.core.figures.Real.Visible), "on");
            tc.verifyEqual(string(app.core.figures.DiffractionMask.Visible), "off");
        end

        function autoCurlToleratesZeroCountFrames(tc)
            % A probe position with no counts is a zero CoM vector in Python.
            tc.App.core.data(:, 1) = 0;
            tc.chooseMode("Center of Mass");
            tc.uiPress(tc.App.ScanDirectionLock);
            tc.uiPress(tc.App.AutoCurl);
            v = tc.App.ScanDirectionSlider.Value;
            tc.verifyTrue(isscalar(v) && isfinite(v));
            tc.verifyEqual([tc.App.core.images.CoMX(1), tc.App.core.images.CoMY(1)], [0 0]);
        end

        function scanRotationAppliesInDpcToo(tc)
            tc.chooseMode("Segmented (DPC)");                 % first visit: AutoCurl sets the direction
            app = tc.App;
            tc.verifyEqual(app.DetectorRotationSlider.Layout.Row, app.DetectorRotationSpinner.Layout.Row);
            tc.verifyLessThan(app.NSeg.Position(3), app.DetectorRotationSpinner.Position(3));
            % Rungs sits on the right, in the rotation spinner's column (as in Python)
            tc.verifyEqual(app.NRung.Layout.Column, app.DetectorRotationSpinner.Layout.Column);
            tc.verifyEqual(app.NRung.Position(3), app.DetectorRotationSpinner.Position(3));
            settings = app.core.SettingsApp;
            tc.verifyEqual(string(settings.MomentWindowsGrid.Visible), "on");
            tc.verifyEqual(string(settings.MomentWindowsLabel.Text), "DPC");
            before = complex(tc.App.core.images.CoMX, tc.App.core.images.CoMY);
            s0 = tc.App.ScanDirectionSpinner.Value;
            tc.uiPress(tc.App.ScanDirectionLock);
            tc.uiType(tc.App.ScanDirectionSpinner, mod(s0 + 90 + 180, 360) - 180);   % turn by 90Â°
            after = complex(tc.App.core.images.CoMX, tc.App.core.images.CoMY);
            k = q4dtest.AppTestCase.fieldRatio(after, before);
            tc.verifyEqual(abs(angle(k)), pi/2, "AbsTol", deg2rad(2));
        end

        function doubleClickPicksTheBeam(tc)
            % as the Python version: in Alignment mode a double-click on a disk makes it the
            % transmitted beam (the synthetic disc is at about (15.7, 7.9), radius 4)
            tc.chooseMode("Alignment");
            tc.App.TransBeamX.Value = 5;
            tc.App.TransBeamY.Value = 12;
            tc.App.pick_beam([16.5 8.5]);
            tc.verifyLessThan(hypot(tc.App.TransBeamX.Value - 15.7, tc.App.TransBeamY.Value - 7.9), 2);
            tc.verifyEqual(tc.App.TransBeamXSpinner.Value, tc.App.TransBeamX.Value, "the panel follows");

            % nothing to find: the beam centre goes to the click and keeps its radius
            r = tc.App.TransBeamR.Value;
            tc.App.core.images.Diffraction = 7 + 0*tc.App.core.images.Diffraction;
            tc.App.pick_beam([10 6]);
            tc.verifyEqual([tc.App.TransBeamX.Value tc.App.TransBeamY.Value], [10 6], "AbsTol", 1e-6);
            tc.verifyEqual(tc.App.TransBeamR.Value, r);
        end

        function virtualApertureMaskDrivesImage(tc)
            tc.chooseMode("Virtual Aperture");
            tc.verifyRealMatchesMask(tc.App.core.images.DiffractionMask);
        end

        function virtualApertureSnapsToDisk(tc)
            % Python: test_snap_to_disk.py, test_virtual_aperture_snaps_and_keeps_its_radius
            app = tc.App;
            tc.chooseMode("Virtual Aperture");
            disk = [17.4 9.3];
            [y, x] = meshgrid(1:tc.DET(2), 1:tc.DET(1));
            shape = @(c) 0.5*(1 - tanh((hypot(x - c(1), y - c(2)) - 3)/0.5));
            app.core.images.Diffraction = 10 + 1e4*shape([5.5 6]) + 100*shape(disk);
            app.TransBeamR.Value = 3;
            roi = app.core.annotations.VrAp(1);
            roi.Radius = 2;
            roi.Center = disk + [1 -0.8];
            item = findobj(roi.ContextMenu, "Tag", "SnapToDisk");
            tc.assertNumElements(item, 1)
            item.MenuSelectedFcn(item, []);
            tc.verifyLessThan(norm(roi.Center - disk), 0.5);
            tc.verifyEqual(roi.Radius, 2, "AbsTol", 1e-6);
            tc.verifyEqual(app.core.common_parameters.virtual_aperture_center, roi.Center, "AbsTol", 1e-6);
            tc.verifyTrue(startsWith(strip(string(app.DatasetStatus.Text)), "Snapped to disk: moved"));
            tc.verifyRealMatchesMask(app.core.images.DiffractionMask);

            app.core.images.Diffraction = 10 + 0*app.core.images.Diffraction;       % nothing to find
            old = roi.Center;
            item.MenuSelectedFcn(item, []);
            tc.verifyEqual(roi.Center, old, "nothing moves");
            tc.verifyEqual(strip(string(app.DatasetStatus.Text)), "No disk found here");
        end
    end

    methods
        function mask = pixelsBetween(tc, radii)
            % inner <= r < outer from the pixel centres (radii on ring edges: rounding decides nothing)
            c = tc.App.core.center;
            [x, y] = ndgrid(1:tc.DET(1), 1:tc.DET(2));
            step = tc.App.core.common_parameters.annular_edges(2);
            ring = floor(hypot(x - c(1), y - c(2))/step);
            mask = ring >= round(radii(1)/step) & ring < round(radii(2)/step);
        end

        function verifyRealMatchesMask(tc, mask)
            expected = reshape(double(mask(:)).'*double(gather(tc.App.core.data)), tc.SCAN);
            tc.verifyEqual(double(tc.App.core.images.Real), expected, "RelTol", 1e-4);
        end
    end
end
