function log = batch(session, files, out, opts)
%BATCH Run a saved Quant4D analysis (a session file) over many datasets.
%
%   log = quant4d.batch("analysis.q4d.json", files, "results")
%   log = quant4d.batch(..., Images=["Real" "CoMPh"], Formats=["tif" "png"], RefindBeam=false, ...
%                       OnError="stop", App=app)
%
%   For each file: import it with the session's import settings (a DM3/DM4, HDF5/EMD, MRC or MIB
%   file keeps what its own header states: data offset, type, byte order, sizes, voltage and scan
%   step), find the transmitted beam again
%   (RefindBeam, default true; the detectors keep their place relative to it), apply the
%   session's analysis and write, in the output folder, for scan_01.raw:
%      scan_01_<image>.tif   raw 32-bit float ("tif" in Formats, the default)
%      scan_01_<image>.png   as displayed ("png" in Formats)
%      scan_01.q4d.json      the analysis of this file (File > Open Session)
%   Files of the same name get their folder's name in front (day1_scan_01), and a number behind if
%   that is not enough or the session file or a dataset would be written over.
%   Then batch_log.csv for the run: file, status, seconds, beam_x, beam_y (0-based pixels),
%   outputs, message. A file that fails is logged and skipped (OnError="skip") or stops the run
%   (OnError="stop"); no dialog is shown. Saved PNGs and TIFFs carry the analysis, as from the
%   Save window. Image names are the same as Python's, so the files are the same as
%   Python Quant4D's `quant4d batch` writes.
%
%   Parameters:
%      session : session file (.q4d.json, File > Save Session) or an analysis state struct
%                (app.capture_state())
%      files   : the datasets (string array or cellstr; wildcards are expanded)
%      out     : output folder (made if needed)
%   Options:
%      Images     : image ids to save (default: every image of the mode that was computed)
%      Formats    : "tif" and/or "png" (default "tif")
%      RefindBeam : find the beam in each file (default true)
%      OnError    : "skip" (default) or "stop"
%      App        : a running Quant4D to use; by default a new one is started with its windows
%                   hidden, and closed at the end
%      Progress   : @(i, n, file) called before each file (i from 0); return false to cancel
%
%   Returns:
%      log : table, one row per file processed (the contents of batch_log.csv)

    arguments
        session
        files
        out {mustBeTextScalar}
        opts.Images string = strings(1, 0)
        opts.Formats string = "tif"
        opts.RefindBeam (1,1) logical = true
        opts.OnError (1,1) string {mustBeMember(opts.OnError, ["skip" "stop"])} = "skip"
        opts.App = []
        opts.Progress = []
    end
    source = strings(1, 0);
    if isstruct(session)
        state = session;
    else
        source = string(session);
        state = quant4d.internal.stateJson("decode", fileread(session));
    end
    list = strings(1, 0);
    for f = reshape(string(files), 1, [])
        if contains(f, ["*" "?"])
            hits = dir(f);
            hits = hits(~[hits.isdir]);
            list = [list string(fullfile({hits.folder}, {hits.name}))]; %#ok<AGROW>
        else
            list(end+1) = f; %#ok<AGROW>
        end
    end

    app = opts.App;
    made = isempty(app);
    if made
        app = Quant4D();
        app.quiet_dialogs = true;
        app.hide_windows();
        closer = onCleanup(@() close_app(app));
    end
    log = app.run_batch(state, list, string(out), Images=opts.Images, Formats=opts.Formats, ...
                        RefindBeam=opts.RefindBeam, OnError=opts.OnError, Progress=opts.Progress, ...
                        Hide=made, Session=source);
end

function close_app(app)
    if isvalid(app)
        app.quiet_dialogs = true;          % no "Are you sure you want to quit?"
        try
            close(app.Quant4D_Fig);
        catch
        end
        if isvalid(app)
            delete(app);
        end
    end
end
