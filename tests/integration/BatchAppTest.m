classdef BatchAppTest < q4dtest.AppTestCase
    %BATCHAPPTEST  quant4d.batch: one session over many datasets, the log, quiet dialogs
    %   (Python: tests/integration/test_batch.py).

    properties
        Session
        Files
    end

    methods (TestMethodSetup)
        function load(tc)
            tc.importSynthetic();
            tc.Session = fullfile(tc.TempDir, "analysis.q4d.json");
            tc.App.save_session(tc.Session);
            folder = fullfile(tc.TempDir, "scans");
            mkdir(folder);
            tc.Files = [fullfile(folder, "first.bin") fullfile(folder, "second.bin")];
            for f = tc.Files
                copyfile(fullfile(tc.TempDir, "synthetic.bin"), f);
            end
        end
    end

    methods (Test)
        function runsEveryFileAndSkipsAFailure(tc)
            out = fullfile(tc.TempDir, "out");
            missing = fullfile(tc.TempDir, "scans", "missing.bin");
            reference = tc.App.core.images.Real;
            log = quant4d.batch(tc.Session, [tc.Files(1) missing tc.Files(2)], out, ...
                                Images=["Real" "Diffraction"], Formats=["tif" "png"], App=tc.App);
            tc.verifyEqual(log.status, ["ok"; "error"; "ok"]);
            tc.verifySubstring(char(log.message(2)), 'not found');
            for name = ["first" "second"]
                im = imread(fullfile(out, name + "_Real.tif"));
                tc.verifyEqual(im, single(reference.'), "AbsTol", 1e-5);
                tc.verifyTrue(isfile(fullfile(out, name + "_Diffraction.png")));
                tc.verifyTrue(isfile(fullfile(out, name + ".q4d.json")));
            end
            csv = readtable(fullfile(out, "batch_log.csv"), "TextType", "string", "Delimiter", ",");
            tc.verifyEqual(height(csv), 3);
            tc.verifyFalse(tc.App.quiet_dialogs, "the app asks again after the run");
        end

        function stopOnError(tc)
            out = fullfile(tc.TempDir, "out");
            log = quant4d.batch(tc.Session, [fullfile(tc.TempDir, "nope.bin") tc.Files(1)], out, ...
                                OnError="stop", App=tc.App);
            tc.verifyEqual(height(log), 1);
            tc.verifyEqual(log.status, "error");
        end

        function cancel(tc)
            log = quant4d.batch(tc.Session, tc.Files, fullfile(tc.TempDir, "out"), App=tc.App, ...
                                Progress=@(i, n, f) i == 0);
            tc.verifyEqual(height(log), 1);
        end

        function keepTheSessionsBeam(tc)
            state = tc.App.capture_state();
            state.calibration.beam_centre_px = state.calibration.beam_centre_px + 2;
            log = quant4d.batch(state, tc.Files(1), fullfile(tc.TempDir, "out"), Images="Real", ...
                                RefindBeam=false, App=tc.App);
            tc.verifyEqual(log.status, "ok");
            tc.verifyEqual(str2double([log.beam_x log.beam_y]), state.calibration.beam_centre_px(:).', "AbsTol", 1e-3);
        end

        function aFailedImportIsLogged(tc)
            bad = fullfile(tc.TempDir, "bad.bin");
            fid = fopen(bad, "w"); fwrite(fid, zeros(1, 10, "uint8")); fclose(fid);
            log = quant4d.batch(tc.Session, bad, fullfile(tc.TempDir, "out"), App=tc.App);
            tc.verifyEqual(log.status, "error");
            tc.verifyNotEqual(log.message, "");
        end

        function wildcardsAreExpanded(tc)
            out = fullfile(tc.TempDir, "out");
            log = quant4d.batch(tc.Session, fullfile(tc.TempDir, "scans", "*.bin"), out, Images="Real", App=tc.App);
            tc.verifyEqual(height(log), 2);
        end
    end
end
