classdef CalibrationAppTest < q4dtest.AppTestCase
    %CALIBRATIONAPPTEST  Calibration in the app: voltage and scan step, py4DSTEM calibration,
    %   Settings > Windows scale and scan step, scale bars (Python: test_scan_step.py,
    %   test_scale_bar.py, test_emd_import.py).

    methods (Test)
        function uncalibratedImportIsInPixels(tc)
            tc.importSynthetic();
            app = tc.App;
            tc.verifyEqual(string(app.core.SettingsApp.RealScanUnits.Value), "pixels");
            tc.verifyEqual(app.core.SettingsApp.RealScanStep.Value, 1);
            tc.verifyEqual(string(app.core.SettingsApp.RealScanStep.Enable), "off");
            tc.verifyEqual(app.core.dataset_parameters.kV, 300);
            label = findobj(app.core.image_axes.Real, "Tag", "ScaleBarText");
            tc.assertNotEmpty(label);
            tc.verifyTrue(endsWith(string(label.String), " px"));
            tc.verifyTrue(any(contains(string(app.core.SettingsApp.DatasetInfo.Value), "Scan step: 1 px")), "Info tab");
        end

        function py4dstemCalibrationSetsBeamScaleAndStep(tc)
            p = CalibrationAppTest.writeCalibratedEmd(fullfile(tc.TempDir, "cube.h5"), q4dtest.makeDataset());
            tc.fillImportForm(p);
            app = tc.App;
            tc.verifyEqual(string(app.core.ImportApp.SubDataset.Value), "/root/datacube/data");
            tc.verifyEqual(app.core.ImportApp.ImportVoltage.Value, 200, "voltage from the file");
            tc.verifyEqual(string(app.core.ImportApp.ImportScanUnits.Value), "nm");
            tc.verifyEqual(app.core.ImportApp.ImportScanStep.Value, 2);
            tc.verifyTrue(any(contains(string(app.core.ImportApp.ImportFileMetadata.Value), "py4DSTEM DataCube")));
            tc.uiPress(app.core.ImportApp.ImportData);
            drawnow
            tc.verifyEqual([app.TransBeamX.Value app.TransBeamY.Value], [13.5 8], "AbsTol", 1e-9);  % 0-based + 1
            tc.verifyEqual(app.TransBeamR.Value, 4, "AbsTol", 1e-6);       % 2 mrad / 0.5 mrad/px
            tc.verifyEqual(app.mradPx.Value, 0.5, "AbsTol", 1e-6);
            tc.verifyEqual(app.Alpha.Value, 2, "AbsTol", 1e-6);
            tc.verifyEqual(string(app.core.SettingsApp.RealScanUnits.Value), "nm");
            tc.verifyEqual(app.core.SettingsApp.RealScanStep.Value, 2);
            tc.verifyEqual(app.core.SettingsApp.DiffractionScaleSetting.Value, 0.5, "AbsTol", 1e-6);
        end

        function scanStepEditRelabelsScaleBar(tc)
            tc.importSynthetic();
            app = tc.App;
            tc.uiChoose(app.core.SettingsApp.RealScanUnits, "nm");
            tc.uiType(app.core.SettingsApp.RealScanStep, 2);
            tc.verifyEqual(app.core.dataset_parameters.scan_step, 2);
            label = findobj(app.core.image_axes.Real, "Tag", "ScaleBarText");
            tc.verifyTrue(endsWith(string(label.String), " nm"));
            tc.uiChoose(app.core.SettingsApp.RealScanUnits, "px");                       % back to uncalibrated
            tc.verifyEqual(app.core.SettingsApp.RealScanStep.Value, 1);
        end

        function scaleBarToggle(tc)
            tc.importSynthetic();
            app = tc.App;
            tc.uiPress(app.core.SettingsApp.RealScaleBar);                               % untick
            tc.verifyEqual(string(findobj(app.core.image_axes.Real, "Tag", "ScaleBar").Visible), "off");
            tc.uiPress(app.core.SettingsApp.RealScaleBar);
            tc.verifyEqual(string(findobj(app.core.image_axes.Real, "Tag", "ScaleBar").Visible), "on");
        end

        function pixelScaleUnitSwitchesDetectorUnits(tc)
            tc.importSynthetic();
            app = tc.App;
            tc.uiChoose(app.core.SettingsApp.DiffractionScaleUnits, "px");
            tc.verifyEqual(string(app.core.SettingsApp.DetectorCoordinateUnit.Value), "px");
            tc.verifyEqual(string(app.core.SettingsApp.DiffractionScaleSetting.Enable), "off");
            tc.uiChoose(app.core.SettingsApp.DiffractionScaleUnits, "1/Å/px");
            tc.verifyEqual(string(app.core.SettingsApp.DetectorCoordinateUnit.Value), "mrad");
            expected = app.mradPx.Value / quant4d.mradPerUnit("A^-1", 300);
            tc.verifyEqual(app.core.SettingsApp.DiffractionScaleSetting.Value, expected, "RelTol", 1e-9);
        end
    end

    methods (Static)
        function p = writeCalibratedEmd(p, data)
            % py4DSTEM EMD 1.0 DataCube with a calibration: beam (x, y) = (12.5, 7) px (0-based),
            % 0.5 mrad/px, 2 mrad semi-angle, scan step 2 nm, recorded at 200 kV
            q4dtest.writeHDF5(p, data, "/root/datacube/data");
            c = "/root/metadatabundle/calibration/";
            num = struct("Q_pixel_size", 0.5, "R_pixel_size", 2, "qx0_mean", 7, "qy0_mean", 12.5, ...
                         "convergence_semiangle_mrad", 2);
            for k = string(fieldnames(num))'
                h5create(p, c + k, 1);
                h5write(p, c + k, num.(k));
            end
            for k = ["Q_pixel_units" "R_pixel_units"]
                h5create(p, c + k, 1, "Datatype", "string");
            end
            h5write(p, c + "Q_pixel_units", "mrad");
            h5write(p, c + "R_pixel_units", "nm");
            h5create(p, "/root/metadatabundle/quant4d/accelerating_voltage_kV", 1);
            h5write(p, "/root/metadatabundle/quant4d/accelerating_voltage_kV", 200);
            h5writeatt(p, "/", "emd_group_type", "file");
            h5writeatt(p, "/root/datacube", "python_class", "DataCube");
        end
    end
end
