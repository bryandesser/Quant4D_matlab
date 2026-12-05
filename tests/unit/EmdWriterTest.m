classdef EmdWriterTest < matlab.unittest.TestCase
    %EMDWRITERTEST  py4DSTEM-compatible EMD export: layout, tags, calibration
    %   (Python: tests/unit/test_emd.py).

    properties
        File (1,1) string
        Data
        Image
    end

    methods (TestClassSetup)
        function setup(tc)
            root = fileparts(fileparts(fileparts(mfilename("fullpath"))));
            tc.applyFixture(matlab.unittest.fixtures.PathFixture(fullfile(root, "src")));
        end
    end

    methods (TestMethodSetup)
        function writeFile(tc)
            folder = tc.applyFixture(matlab.unittest.fixtures.TemporaryFolderFixture).Folder;
            tc.File = fullfile(folder, "cube.h5");
            rng(1);
            tc.Data = rand(5, 4, 3, 2, "single");          % (px, py, rx, ry)
            tc.Image = rand(3, 2);                           % a real-space image, X x Y

            [fid, path] = quant4d.emdCreate(tc.File);
            type = H5T.copy("H5T_NATIVE_FLOAT");
            space = H5S.create_simple(4, fliplr(size(tc.Data)), []);
            d = H5D.create(fid, path, type, space, "H5P_DEFAULT");
            H5D.write(d, "H5ML_DEFAULT", "H5S_ALL", "H5S_ALL", "H5P_DEFAULT", tc.Data);
            H5D.close(d); H5S.close(space); H5T.close(type); H5F.close(fid);

            cal = quant4d.calibration(beam_xy=[2.5 1.5], q_pixel_size=0.5, q_units="mrad", ...
                                      r_pixel_size=2, r_units="nm", probe_semiangle_mrad=10);
            images = struct("name", "bf", "data", tc.Image, "space", "real");
            meta = struct("accelerating_voltage_kV", 200, "source_file", "x.bin", ...
                          "source_scan_xy", [3 2], "import_notes", ["a" "b"]);
            quant4d.emdFinish(tc.File, cal, [3 2], images, meta);
        end
    end

    methods (Test)
        function readsBackAsADataCube(tc)
            info = quant4d.readEmdInfo(tc.File);
            tc.assertNotEmpty(info);
            tc.verifyEqual(info.dataset, "/quant4d_root/datacube/data");
            tc.verifyEqual(info.shape, [2 3 4 5]);                 % (ry, rx, py, px)
            tc.verifyEqual(h5read(tc.File, info.dataset), tc.Data);
            tc.verifyEqual(info.authoring_program, "Quant4D");
            tc.verifyEqual(info.images, "/quant4d_root/datacube/bf");
            tc.verifyEqual(h5read(tc.File, "/quant4d_root/datacube/bf/data"), single(tc.Image));
            tc.verifyEqual(info.accelerating_voltage_kV, 200);
        end

        function calibrationInPy4dstemOrder(tc)
            cal = quant4d.readEmdInfo(tc.File).calibration;
            tc.verifyEqual(cal.beam_xy, [2.5 1.5]);
            tc.verifyEqual([cal.q_pixel_size cal.r_pixel_size], [0.5 2]);
            tc.verifyEqual([cal.q_units cal.r_units], ["mrad" "nm"]);
            tc.verifyEqual(cal.probe_semiangle_mrad, 10);
            tc.verifyEqual(cal.probe_radius_px, 20, "radius in pixels: 10 mrad / 0.5 mrad/px");
            c = "/quant4d_root/metadatabundle/calibration/";
            tc.verifyEqual(h5read(tc.File, c + "qx0_mean"), 1.5, "py4DSTEM qx is Quant4D's y");
            tc.verifyEqual(h5read(tc.File, c + "qx0"), repmat(1.5, 3, 2), "constant map over the scan");
            tc.verifyEqual(h5read(tc.File, "/quant4d_root/datacube/dim2"), [0; 0.5]);
            tc.verifyEqual(string(h5readatt(tc.File, "/quant4d_root/datacube/dim2", "name")), "Qx");
        end

        function taggedTheWayH5pyWrites(tc)
            % py4DSTEM (emdfile) compares the tags with str and reads values as scalars:
            % variable-length strings and scalar dataspaces, as h5py writes them
            h = h5info(tc.File, "/");
            a = h.Attributes(string({h.Attributes.Name}) == "emd_group_type");
            tc.verifyEqual(string(a.Value), "file");
            tc.verifyEqual(string(a.Datatype.Class), "H5T_STRING");
            tc.verifyEqual(string(a.Datatype.Type.Length), "H5T_VARIABLE");
            tc.verifyEqual(h5readatt(tc.File, "/", "version_major"), int64(1));
            c = "/quant4d_root/metadatabundle/calibration/";
            q = h5info(tc.File, c + "Q_pixel_size");
            tc.verifyEqual(string(q.Dataspace.Type), "scalar");
            tc.verifyEqual(string(h5readatt(tc.File, c + "Q_pixel_size", "type")), "number");
            tc.verifyEqual(string(h5read(tc.File, c + "_target_paths/0")), "/datacube");
            g = h5info(tc.File, "/quant4d_root/datacube");
            classes = string({g.Attributes.Name});
            tc.verifyEqual(string(g.Attributes(classes == "python_class").Value), "DataCube");
            tc.verifyEqual(string(h5read(tc.File, "/quant4d_root/metadatabundle/quant4d/import_notes")), ...
                           "a" + newline + "b");
        end

        function refusesAnExistingFile(tc)
            tc.verifyError(@() quant4d.emdCreate(tc.File), ?MException);
            tc.verifyNotEmpty(quant4d.readEmdInfo(tc.File), "the existing file is left alone");
        end
    end
end
