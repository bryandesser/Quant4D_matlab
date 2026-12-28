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

        function filesOfOneNameKeepTheirResults(tc)
            % day1/first.bin and day2/first.bin wrote the same files; and the run wrote over its
            % session when that lay in the output folder under a dataset's name (scans/second.bin)
            out = fullfile(tc.TempDir, "scans");
            session = fullfile(out, "second.q4d.json");
            copyfile(tc.Session, session);
            before = fileread(session);
            mkdir(fullfile(tc.TempDir, "day2"));
            again = fullfile(tc.TempDir, "day2", "first.bin");
            copyfile(tc.Files(1), again);
            log = quant4d.batch(session, [tc.Files again], out, Images="Real", App=tc.App);
            tc.verifyEqual(log.status, ["ok"; "ok"; "ok"]);
            for name = ["scans_first" "scans_second" "day2_first"]
                tc.verifyTrue(isfile(fullfile(out, name + "_Real.tif")), name);
                tc.verifyTrue(isfile(fullfile(out, name + ".q4d.json")), name);
            end
            tc.verifyEqual(fileread(session), before);
        end

        function eachFileKeepsItsOwnHeader(tc)
            % the session's offset and data type were used for every file
            first = tc.writeMrc("first.mrc", "int16", 0);
            other = tc.writeMrc("other.mrc", "uint16", 2048);
            tc.showWindow(tc.App.ShowImportWindow);
            tc.uiType(tc.App.core.ImportApp.ImportFilePath, char(first));
            tc.uiPress(tc.App.core.ImportApp.ImportData);
            drawnow
            reference = tc.App.core.images.Real;
            state = tc.App.capture_state("mode");
            tc.verifyEqual(state.dataset.import.data_type, "i2");
            session = tc.App.save_session(fullfile(tc.TempDir, "mrc"));
            out = fullfile(tc.TempDir, "out");
            log = quant4d.batch(session, [first other], out, Images="Real", App=tc.App);
            tc.verifyEqual(log.status, ["ok"; "ok"]);
            state = tc.App.capture_state("mode");
            tc.verifyEqual(state.dataset.import.data_type, "u2");
            tc.verifyEqual(state.dataset.import.offset, 3072);
            tc.verifyEqual(imread(fullfile(out, "other_Real.tif")), single(reference.'), "RelTol", 1e-5);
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

        function aSwappedSessionFindsTheBeamInSwappedPatterns(tc)
            % the patterns are transposed as in the session before the beam is looked for
            data = circshift(q4dtest.makeDataset(6, 4, 20, 20), [3 0 0 0]);
            p = q4dtest.writeRaw(fullfile(tc.TempDir, "scans", "square.bin"), data);
            tc.importFile(p, Dims=[20 20 6 4]);
            q4dtest.dialogs("queue", "quest", "Yes");
            tc.uiPress(tc.App.SwapDiffractionXYMenu);
            state = tc.App.capture_state();
            log = quant4d.batch(state, p, fullfile(tc.TempDir, "out"), Images="Diffraction", App=tc.App);
            tc.verifyEqual(log.status, "ok");
            tc.verifyDataEquals(permute(data, [2 1 3 4]));
            tc.verifyEqual(str2double([log.beam_x log.beam_y]), state.calibration.beam_centre_px(:).', "AbsTol", 1);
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

    methods
        function path = writeMrc(tc, name, precision, extended)
            % The synthetic dataset in integers as an MRC file with an extended header
            path = fullfile(tc.TempDir, name);
            codes = struct("int16", 1, "uint16", 6);
            counts = round(1000*double(tc.Data)/max(double(tc.Data), [], "all"));
            fid = fopen(path, "w", "l");
            header = zeros(1, 256, "int32");
            header(1:4) = [tc.DET prod(tc.SCAN) codes.(precision)];
            header(24) = extended;
            fwrite(fid, header, "int32");
            fseek(fid, 208, "bof");
            fwrite(fid, ['MAP ' 68 65 0 0], "uint8");
            fseek(fid, 0, "eof");
            fwrite(fid, zeros(1, extended), "uint8");
            fwrite(fid, counts, precision);
            fclose(fid);
        end
    end
end
