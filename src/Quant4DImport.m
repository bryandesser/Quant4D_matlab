classdef Quant4DImport < matlab.apps.App

    % Used to locate and load the app's XML configuration file
    properties (Access = public, Constant)
        AppConfigFilename = './Quant4DImport.xml'; % File path to the app configuration file containing component layout and settings
    end

    % Properties that correspond to app components
    properties (Access = public)
        Import_Fig                      matlab.ui.Figure
        Import_FigGrid                  matlab.ui.container.GridLayout
        ImportPanel                     matlab.ui.container.Panel
        ImportGrid                      matlab.ui.container.GridLayout
        ImportFileGrid                  matlab.ui.container.GridLayout
        ImportFileSelect                matlab.ui.control.Button
        ImportFilePath                  matlab.ui.control.EditField
        ImportDatasetInfoPanel          matlab.ui.container.Panel
        ImportDatasetInfoGrid           matlab.ui.container.GridLayout
        ImportDatasetStructureGrid      matlab.ui.container.GridLayout
        SubdatasetDropDownLabel         matlab.ui.control.Label
        SubDataset                      matlab.ui.control.DropDown
        DataOffsetLabel                 matlab.ui.control.Label
        DatasetOffset                   matlab.ui.control.NumericEditField
        FrameHeaderLabel                matlab.ui.control.Label
        DataHeader                      matlab.ui.control.NumericEditField
        FrameFooterLabel                matlab.ui.control.Label
        DataFooter                      matlab.ui.control.NumericEditField
        DataTypeLabel                   matlab.ui.control.Label
        ImportDataType                  matlab.ui.control.DropDown
        ByteOrderDropDownLabel          matlab.ui.control.Label
        ImportByteOrder                 matlab.ui.control.DropDown
        AxisOrderingLabel               matlab.ui.control.Label
        ImportAxisOrder                 matlab.ui.control.DropDown
        ImportVoltageLabel              matlab.ui.control.Label
        ImportVoltage                   matlab.ui.control.NumericEditField
        ImportScanStepLabel             matlab.ui.control.Label
        ImportScanStepGrid              matlab.ui.container.GridLayout
        ImportScanStep                  matlab.ui.control.NumericEditField
        ImportScanUnits                 matlab.ui.control.DropDown
        ImportPixelsGrid                matlab.ui.container.GridLayout
        ImportFramesGrid                matlab.ui.container.GridLayout
        ImportPixelsLabel               matlab.ui.control.Label
        ImportPixelsX                   matlab.ui.control.NumericEditField
        ImportPixelsY                   matlab.ui.control.NumericEditField
        ImportFramesLabel               matlab.ui.control.Label
        ImportFramesX                   matlab.ui.control.NumericEditField
        ImportFramesY                   matlab.ui.control.NumericEditField
        ImportFileSizeGrid              matlab.ui.container.GridLayout
        ImportActualFilesizeLabel       matlab.ui.control.Label
        ImportActualFilesize            matlab.ui.control.Label
        ImportEstimatedFilesizeLabel    matlab.ui.control.Label
        ImportEstimatedFilesize         matlab.ui.control.Label
        DatasetInfofromMetadataLabel    matlab.ui.control.Label
        ImportFileMetadata              matlab.ui.control.TextArea
        ImportOptionsPanel              matlab.ui.container.Panel
        ImportOptionsGrid               matlab.ui.container.GridLayout
        MemoryGrid                      matlab.ui.container.GridLayout
        MemoryType                      matlab.ui.control.DropDown
        GPU                             matlab.ui.control.DropDown
        SwapDataset                     matlab.ui.control.CheckBox
        ImportPartialPixels             matlab.ui.control.CheckBox
        ImportPartialFrames             matlab.ui.control.CheckBox
        DiffractionPartialImportGrid    matlab.ui.container.GridLayout
        BinningDistanceLabel            matlab.ui.control.Label
        DiffractionPartialImportPixelsDist  matlab.ui.control.Spinner
        xsub1Label_5                    matlab.ui.control.Label
        DiffractionPartialImportXStart  matlab.ui.control.Spinner
        ysub1Label_5                    matlab.ui.control.Label
        DiffractionPartialImportYStart  matlab.ui.control.Spinner
        XLabel_3                        matlab.ui.control.Label
        DiffractionPartialImportX       matlab.ui.control.Spinner
        YLabel_3                        matlab.ui.control.Label
        DiffractionPartialImportY       matlab.ui.control.Spinner
        RealPartialImportGrid           matlab.ui.container.GridLayout
        SamplingIntervalLabel_2         matlab.ui.control.Label
        RealPartialImportFramesDist     matlab.ui.control.Spinner
        xsub1Label_6                    matlab.ui.control.Label
        RealPartialImportXStart         matlab.ui.control.Spinner
        ysub1Label_6                    matlab.ui.control.Label
        RealPartialImportYStart         matlab.ui.control.Spinner
        INFrXl                          matlab.ui.control.Label
        RealPartialImportX              matlab.ui.control.Spinner
        INFrYl                          matlab.ui.control.Label
        RealPartialImportY              matlab.ui.control.Spinner
        ImportSummaryLabel              matlab.ui.control.Label
        ImportSummary                   matlab.ui.control.TextArea
        ImportButtonGrid                matlab.ui.container.GridLayout
        ImportData                      matlab.ui.control.Button
        CancelImport                    matlab.ui.control.Button
    end

    % Shared state (see `quant4d.Session`) and the listener that follows its enabled state
    properties (Access = public)
        core                            quant4d.Session
        EnabledListener                 event.listener
    end

    methods (Access = public)

        function state = select_for_session(app, path, state)
            % Select file `path` and fill the Import window in with the import settings of a
            % session (see apply_import_settings), for File > Open Session and batch runs
            %
            % Parameters:
            %    app (Quant4DImport)
            %    path (str) : the file to import
            %    state (struct) : the session's analysis state
            %
            % Returns:
            %    state (struct) : the state to apply after the import: for another file than the
            %        session's, without the voltage and scan step that this file's header gives

            ds = quant4d.internal.getfieldOr(state, "dataset", struct());
            own = quant4d.internal.sameDataset(path, ds);
            app.ImportFilePath.Value = char(path);
            app.core.tmp_variables.calibration_file = "";      % read the file's calibration again
            select_dataset_file(app, struct("Source", app.ImportFilePath, "Value", app.ImportFilePath.Value, ...
                                            "EventName", "ValueChanged"), {}, false)
            if isstruct(ds) && isfield(ds, "import") && isstruct(ds.import)
                apply_import_settings(app, ds.import, own)
            end
            header = header_settings(app);
            if ~own && ~isempty(header) && isfield(state, "calibration") && isstruct(state.calibration)
                if ~isempty(header.kV)
                    state.calibration.kV = [];
                end
                if ~isempty(header.scan_step) && ...
                        (~header.ordered || ~startsWith(app.ImportAxisOrder.Value, "rk"))    % see sessionImport
                    state.calibration.scan_step = [];
                end
            end
        end

        function header = header_settings(app)
            % What the header of the selected file states, in the names of the analysis state's
            % "import" part (see quant4d.internal.sessionImport); [] for a file without a
            % (recognised) header. Read before other settings are filled in.
            header = [];
            if isfield(app.core.tmp_variables, "header")
                header = app.core.tmp_variables.header;
            end
        end

        function apply_import_settings(app, imp, own)
            % Fill the Import window in with the settings of an earlier import
            % (the "import" part of the analysis state's dataset section; positions 0-based).
            % For another file than that of the settings, what its own header states is kept:
            % see quant4d.internal.sessionImport
            %
            % Parameters:
            %    app (Quant4DImport)
            %    imp (struct) : axis_order, byte_order, data_type, offset, frame_header,
            %                   frame_footer, detector, scan, sub_image, memory, kV, scan_step,
            %                   scan_units, detector_part, scan_part
            %    own (bool) : the settings are of this file (default true)
            %
            % Returns:
            %    None

            if nargin < 3
                own = true;
            end

            function fire(component, value)
                % Set a field and run the Import window's update, as if the user had typed it
                try
                    component.Value = value;
                catch
                    return          % outside its limits or not one of its items: leave it
                end
                import_box_input(app, struct("Source", component, "Value", component.Value, ...
                                             "EventName", "ValueChanged"))
            end
            function v = num(name, default)
                v = default;
                if isfield(imp, name) && ~isempty(imp.(name))
                    v = double(imp.(name));
                end
            end
            function v = txt(name, default)
                v = default;
                if isfield(imp, name) && ~isempty(imp.(name))
                    v = string(imp.(name));
                end
            end

            sub = txt("sub_image", "");
            if strlength(sub) && any(strcmp(app.SubDataset.Items, sub))
                app.SubDataset.Value = char(sub);
                app.core.MainApp.set_import_scan_step()            % (each sub-image has its own)
                app.core.tmp_variables.adopt_calibration = true;
                import_file_type(app, struct("Source", app.SubDataset, "Value", app.SubDataset.Value, ...
                                             "EventName", "ValueChanged"))
            end
            imp = quant4d.internal.sessionImport(imp, header_settings(app), own);
            dtype = quant4d.internal.stateNames("dtype", "fromJson", txt("data_type", "unknown"));
            if any(strcmp(app.ImportDataType.ItemsData, dtype))
                app.ImportDataType.Value = char(dtype);
            end
            if any(txt("byte_order", "") == ["l" "b"])
                app.ImportByteOrder.Value = char(txt("byte_order", "l"));
            end
            if any(strcmp(app.ImportAxisOrder.ItemsData, txt("axis_order", "kr"))) || ...
                    any(strcmp(app.ImportAxisOrder.Items, txt("axis_order", "kr")))
                app.ImportAxisOrder.Value = char(txt("axis_order", "kr"));
            end
            app.DatasetOffset.Value = num("offset", app.DatasetOffset.Value);
            app.DataHeader.Value = num("frame_header", app.DataHeader.Value);
            app.DataFooter.Value = num("frame_footer", app.DataFooter.Value);
            kV = num("kV", []);
            if ~isempty(kV) && kV > 0
                app.ImportVoltage.Value = kV;
            end
            units = quant4d.scanUnits(txt("scan_units", "pixels"));
            if any(strcmp(app.ImportScanUnits.ItemsData, units)) || any(strcmp(app.ImportScanUnits.Items, units))
                app.ImportScanUnits.Value = char(units);
                if units ~= "pixels"
                    app.ImportScanStep.Value = num("scan_step", app.ImportScanStep.Value);
                end
            end

            % Sizes first (they reset the partial ranges), then the partial ranges
            detector = reshape(num("detector", []), 1, []);
            scan = reshape(num("scan", []), 1, []);
            if numel(detector) == 2
                app.ImportPixelsY.Value = detector(2);
                fire(app.ImportPixelsX, detector(1))
            end
            if numel(scan) == 2
                app.ImportFramesY.Value = scan(2);
                fire(app.ImportFramesX, scan(1))
            end
            part = [];
            if isfield(imp, "detector_part"), part = imp.detector_part; end
            if isstruct(part) && ~isempty(part)
                fire(app.ImportPartialPixels, true)
                fire(app.DiffractionPartialImportPixelsDist, double(part.binning))
                fire(app.DiffractionPartialImportXStart, double(part.start(1)) + 1)
                fire(app.DiffractionPartialImportYStart, double(part.start(2)) + 1)
                fire(app.DiffractionPartialImportX, double(part.size(1)))
                fire(app.DiffractionPartialImportY, double(part.size(2)))
            end
            part = [];
            if isfield(imp, "scan_part"), part = imp.scan_part; end
            if isstruct(part) && ~isempty(part)
                fire(app.ImportPartialFrames, true)
                fire(app.RealPartialImportFramesDist, double(part.sampling))
                fire(app.RealPartialImportXStart, double(part.start(1)) + 1)
                fire(app.RealPartialImportYStart, double(part.start(2)) + 1)
                fire(app.RealPartialImportX, double(part.size(1)))
                fire(app.RealPartialImportY, double(part.size(2)))
            end
            note = "Settings from the last import of this file were filled in.";
            if ~own
                note = "Settings from the session of another file were filled in.";
            end
            memory = txt("memory", "Physical Memory");
            fire(app.ImportByteOrder, app.ImportByteOrder.Value)     % also recomputes the memory choice
            if app.MemoryType.Enable && any(strcmp(app.MemoryType.Items, memory))
                fire(app.MemoryType, char(memory))
            end
            app.ImportSummary.Value = [reshape(string(app.ImportSummary.Value), [], 1); ""; ...
                note];
        end

        function enabled_changed(app)
            % Enable/disable this window like the main window does
            %
            % Parameters:
            %    app (Quant4DImport)
            %
            % Returns:
            %    None

            app.ImportPanel.Enable = matlab.lang.OnOffSwitchState(app.core.enabled);
        end

        function [notes, given] = calibration_notes(app, adopt)
            % File notes on the calibration of a DM3/DM4 image or py4DSTEM DataCube; with
            % `adopt` (a new file) its scan step and voltage fill the Import window
            %
            % Returns:
            %    notes (str) : "" when the file has no calibration
            %    given (struct) : kV, scan_step and scan_units of the file, [] what it has not

            arguments
                app
                adopt (1,1) logical = false
            end
            notes = "";
            given = struct("kV", [], "scan_step", [], "scan_units", []);
            if (app.FileKind == "DM34") && isfield(app.core.tmp_variables, "dm") && iscell(app.core.tmp_variables.dm) && numel(app.core.tmp_variables.dm) > 1
                img = app.core.tmp_variables.dm{[strcmp(app.SubDataset.Items, app.SubDataset.Value), false]};
                c = quant4d.dmCalibration(img);
                lines = strings(1, 0);
                if ~isempty(c.scan)
                    line = sprintf("Scan step: %.6g %s", c.scan{:});
                    if ~isempty(c.scan_y) && ~isequal(c.scan_y, c.scan)
                        line = line + sprintf(" (Y: %.6g %s; X is used)", c.scan_y{:});
                    end
                    lines(end+1) = line;
                    given.scan_step = c.scan{1};
                    given.scan_units = quant4d.scanUnits(c.scan{2});
                    if adopt
                        app.core.MainApp.set_import_scan_step(c.scan{:});
                    end
                end
                if ~isempty(c.voltage_kV)
                    lines(end+1) = sprintf("Accelerating voltage: %g kV", c.voltage_kV);
                    given.kV = c.voltage_kV;
                    if adopt
                        app.ImportVoltage.Value = c.voltage_kV;
                    end
                end
                if ~isempty(c.detector)
                    line = sprintf("Detector: %.6g %s/px", c.detector{:});
                    if ~isempty(c.detector_y) && ~isequal(c.detector_y, c.detector)
                        line = line + sprintf(" (Y: %.6g %s; X is used)", c.detector_y{:});
                    end
                    if ~isnan(quant4d.mradPerUnit(c.detector{2}, app.ImportVoltage.Value))
                        line = line + newline + "Applied as the diffraction scale after import (Alignment mode); " + ...
                               "the beam centre comes from auto-alignment, not from the DM origin";
                        if isnan(quant4d.mradPerUnit(c.detector{2}))
                            line = line + " (converted to mrad at the Accelerating Voltage)";
                        end
                    else
                        line = line + " (not used: Quant4D calibrates in mrad)";
                    end
                    lines(end+1) = line;
                end
                if ~isempty(lines)
                    notes = newline + newline + "DM calibration" + newline + strjoin(lines, newline);
                end

            elseif (app.FileKind == "HDF5")
                info = app.core.MainApp.emd_info();
                if ~isempty(info) && info.dataset == string(app.SubDataset.Value)
                    given.kV = info.accelerating_voltage_kV;
                    if lower(strtrim(info.calibration.r_units)) ~= "pixels" && info.calibration.r_pixel_size > 0
                        given.scan_step = info.calibration.r_pixel_size;
                        given.scan_units = quant4d.scanUnits(info.calibration.r_units);
                    end
                    if adopt && ~isempty(info.accelerating_voltage_kV)
                        app.ImportVoltage.Value = info.accelerating_voltage_kV;
                    end
                    if adopt && lower(strtrim(info.calibration.r_units)) ~= "pixels"
                        app.core.MainApp.set_import_scan_step(info.calibration.r_pixel_size, info.calibration.r_units);
                    end
                    notes = newline + newline + quant4d.describeEmd(info, app.ImportVoltage.Value);
                end
            end
        end

        function cal = import_calibration(app, d)
            % The calibration of the dataset being imported (detector in mrad), or []
            cal = [];
            if (app.FileKind == "DM34") && isfield(app.core.tmp_variables, "dm") && iscell(app.core.tmp_variables.dm) && numel(app.core.tmp_variables.dm) > 1
                img = app.core.tmp_variables.dm{[strcmp(app.SubDataset.Items, app.SubDataset.Value), false]};
                c = quant4d.dmCalibration(img);
                if ~isempty(c.detector)
                    cal = quant4d.usableCalibration(quant4d.calibration(q_pixel_size=c.detector{1}, q_units=c.detector{2}), d.kV);
                    if ~isempty(cal) && cal.q_units ~= "mrad"
                        cal = [];        % a DM origin is not a beam centre: only the scale is used
                    end
                end
            elseif (app.FileKind == "HDF5")
                info = app.core.MainApp.emd_info(string(d.file_path));
                if ~isempty(info) && info.dataset == string(d.subimage)
                    cal = quant4d.usableCalibration(info.calibration, d.kV);
                end
            end
        end

        function gpu_note = check_GPU_memory(app, n_pixels, n_frames)
            % Check the amount of GPU memory on the available GPU(s),
            % compare with the estimated memory from `check_memory()` and
            % warn if incompatible.
            %
            % Parameters:
            %    app (Quant4DImport)
            %    n_pixels ([int int]) : number of pixels in Diffraction space
            %    n_frames ([int int]) : number of probe positions in Real space
            %
            % Returns:
            %    gpu_note (str) : report on memory usage for the user
        
            igpu = app.GPU.Value;
            if ~igpu
                gpu_note = "GPU disabled.";
            elseif prod([n_pixels n_frames]) > intmax("int32")
                gpu_note = "GPU disabled, because dataset has more elements than MATLAB CUDA's maximum (2^31-1).";
                app.GPU.Value = 0;
            else
                tgpu = sprintf('GPU %d. %s %.1f GiB', igpu, app.core.sys_constants.gpu(igpu).name, app.core.sys_constants.gpu(igpu).memory/1024^3);
                try
                    if ~parallel.gpu.GPUDevice.getDevice(igpu).DeviceSelected
                        gpuDevice(igpu);
                    end
            
                    available_memory = parallel.gpu.GPUDevice.getDevice(igpu).AvailableMemory;
            
                    % If GPU is already in use, taking the current data size into account
                    if isfield(app.core.dataset_parameters, "gpu") && app.core.dataset_parameters.gpu == app.GPU.Value
                        try
                            available_memory = available_memory + app.core.dataset_parameters.estimated_memory;
                        catch
                        end
                    end
            
                    amem_t = sprintf('%.3f GiB', available_memory/1024^3);
            
                    warning_text = [];
            
                    if app.core.tmp_variables.estimated_memory > available_memory - 128*1024^2 % Has 128 MiB extra?
                        gpu_note = tgpu+" does NOT have enough free memory ("+amem_t+"). 128 MiB extra free memory required.";
                        warning_text = 'GPU Not Enough Free Memory!';
                        app.GPU.Value = 0;
            
                    elseif app.core.tmp_variables.estimated_memory > available_memory - 512*1024^2 % Has 512 MiB extra?
                        gpu_note = tgpu+" has LIMITED free memory ("+amem_t+") and may cause errors.";
                        warning_text = 'GPU Limited Free Memory!';
            
                    else
                        gpu_note = tgpu+" has enough free memory ("+amem_t+") for the selected dataset.";
            
                    end
            
                    % Notify warnings if any
                    if ~isempty(warning_text)
                        app.core.MainApp.notification_dialog("warn", gpu_note, warning_text);
                    end
            
                catch ME
                    gpu_note = sprintf('Failed to select %s!\n%s\n%s\n%s',tgpu,ME.identifier,ME.message,ME.Correction);
                    app.core.MainApp.notification_dialog("error", gpu_note, 'Error Selecting GPU!');
                    app.GPU.Value = 0;
                end
            end
        end

        function memory_note = check_memory(app, event, n_pixels, n_frames, bytesize)
            % Check the amount of system memory available, estimate the
            % required memory, compare and warn if incompatible. 
            %
            % Parameters:
            %    app (Quant4DImport)
            %    n_pixels ([int int]): number of pixels in Diffraction space
            %    n_frames ([int int]): number of probe positions in Real space
            %    bytesize (int): size of the data type in bytes
            %
            % Returns:
            %    memory_note (str) : report on memory usage for the user

            % Display estimated size in green if matches actual size, brown if smaller, red if larger
            if app.core.tmp_variables.EstSize == app.core.tmp_variables.FileSize
                app.ImportEstimatedFilesize.FontColor = [0 0.5 0];
            elseif app.core.tmp_variables.EstSize < app.core.tmp_variables.FileSize
                app.ImportEstimatedFilesize.FontColor = [0.5 0.5 0];
            else
                app.ImportEstimatedFilesize.FontColor = "r";
            end
            
            % Estimate the amount of memory needed to hold the largest arrays in memory
            % Estimate of the distance to the far corner of the diffraction pattern
            est_mem = prod([n_pixels n_frames]) ...                                   % app.data
                + prod(n_frames)*size(0:0.5:floor(sqrt(sum((n_pixels/2).^2))),2) ...  % app.images.annular_images
                + prod(n_frames)*10 + prod(n_pixels)*2  ...                           % app.images
                + prod(n_pixels)*10;                                                  % app.masks
            
            app.core.tmp_variables.estimated_memory = est_mem*bytesize;
            
            % check if there is an appropriate GPU to use
            if event.Source ~= app.GPU
                if any([app.core.sys_constants.gpu.memory]>=app.core.tmp_variables.estimated_memory)
                    [~,gpu_index] = max([app.core.sys_constants.gpu.memory]);
                    app.GPU.Value = gpu_index;
                else
                    app.GPU.Value = 0;
                end
            end
            
            memory_note = sprintf("Estimated memory usage: %.3f GiB.",app.core.tmp_variables.estimated_memory/1024^3);
            if app.core.tmp_variables.estimated_memory > app.core.sys_constants.total_memory
                msg = sprintf("WARNING: Size of dataset is larger than the system memory!");
                app.core.MainApp.notification_dialog("error", msg, 'Size Exceeds System Memory!');
                memory_note = memory_note+"\n"+msg;
            end
            memory_note = memory_note+"\nSystem byte order: "+app.core.sys_constants.endian_text.(app.core.sys_constants.system_endianness)+".";
        end

        function get_dims_from_name(app, filename)
            % Guess dataset size from `filename` if it contains certain
            % regular expressions. Where A, B, C, D are integers. (A,B) = #
            % pixels in Diffraction space. (C,D) = # probe positions in
            % Real space.
            % 
            % Parameters:
            %    app (Quant4DImport)
            %    filename (str) : 'prefixAxBxCxDbar' or 'scan_xC_yD.raw'
            %
            % Returns:
            %    None

            dims = quant4d.parseDimsFromName(filename);   % [] if no size in the name
            if ~isempty(dims)
                set([app.ImportPixelsX, ...
                     app.ImportPixelsY, ...
                     app.ImportFramesX, ...
                     app.ImportFramesY], ...
                    {"Value"}, ...
                    num2cell(dims)')
            end
        end

        function guess_frames_from_size(app)
            % Make an initial guess at the dataset dimensions assuming a roughly
            % square field of view (ImportFramesX≈ImportFramesY). Sets the
            % estimated values in their respective numeric fields in the Import UI
            %
            % Parameters:
            %    app (Quant4DImport)
            %
            % Returns:
            %    None

            if app.ImportPixelsX.Value > 1 && app.ImportPixelsY.Value > 1
                x = sqrt((app.core.tmp_variables.FileSize-app.DatasetOffset.Value-app.core.tmp_variables.fileTail) ...
                    /(app.ImportPixelsX.Value*app.ImportPixelsY.Value*app.core.byte_size.(app.ImportDataType.Value)+app.DataHeader.Value+app.DataFooter.Value));

                set([app.ImportFramesX, ...
                    app.ImportFramesY], ...
                    "Value",max(floor(x),1))
            end
        end

        function d = gather_import_options(app, preview)
            % Collects all import parameters from the Import UI into a
            % structure, `d`.
            %
            % Parameters:
            %    app (Quant4DImport)
            %    preview (bool) : true = Preview mode, false = Import mode
            %
            % Returns:
            %    d (struct) : dataset parameters from Import UI

            % get file location
            d.file_path = app.ImportFilePath.Value;
            [d.file_directory, d.file_name, d.file_extension] = fileparts(d.file_path);
            d.file_directory = strcat(d.file_directory, filesep);
            d.subimage = app.SubDataset.Value;

            % BYTES offset of: 1) the dataset from the beginning of file, 2) before and 3) after each frame
            d.offset = app.DatasetOffset.Value;
            d.header = app.DataHeader.Value;
            d.footer = app.DataFooter.Value;

            % Endianness (big "b" or little "l"), Data type of the dataset and Size in bytes of the data type
            d.byte_orer = app.ImportByteOrder.Value;
            d.data_type = app.ImportDataType.Value;
            d.byte_size = app.core.byte_size.(d.data_type);

            % Physical or virtual memory loading
            d.memory_type= app.MemoryType.Value;

            % Select GPU if acceleration is enabled AND not in Import Preview Mode
            d.gpu = app.GPU.Value;
            if ~preview && d.gpu
                gpuDevice(d.gpu);
            end

            % Dimensions of pixels/frames in file and import binning/sampling distance
            d.n_pixels_total = [app.ImportPixelsX.Value, app.ImportPixelsY.Value];
            d.n_frames_total = [app.ImportFramesX.Value, app.ImportFramesY.Value];
            d.pixels_binning= app.DiffractionPartialImportPixelsDist.Value;
            d.frames_sampling = app.RealPartialImportFramesDist.Value;

            % Starting points and Number of pixels/frames after binning/sampling to import
            d.pixels_start = [app.DiffractionPartialImportXStart.Value, app.DiffractionPartialImportYStart.Value];
            d.frames_start = [app.RealPartialImportXStart.Value, app.RealPartialImportYStart.Value];
            d.n_pixels = [app.DiffractionPartialImportX.Value, app.DiffractionPartialImportY.Value];
            d.n_frames = [app.RealPartialImportX.Value, app.RealPartialImportY.Value];

            % Estimated memory usage for current dataset
            d.estimated_memory = app.core.tmp_variables.estimated_memory;

            % Swap dataset option+app.ImportSummary.Value;
            d.keep_parameters = app.SwapDataset.Value;

            % Notes at import
            d.file_metadata = app.ImportFileMetadata.Value;
            d.import_options = app.ImportSummary.Value;

            % H5 dataset path within the H5 file; if not set empty, the H5 library API will be called when importing
            d.h5ds = [];
            if (app.FileKind == "HDF5") && d.memory_type== "Physical Memory"
                d.h5ds = d.subimage;
            end

            % Accelerating voltage (converts between mrad and 1/Å)
            d.kV = app.ImportVoltage.Value;

            % Scan step: the file's (Import window) times the import sampling; cropping leaves it unchanged
            d.scan_units = string(app.ImportScanUnits.Value);
            d.scan_step_file = app.ImportScanStep.Value;
            if d.scan_units == "pixels"
                d.scan_step_file = 1;
            end
            d.scan_step = d.scan_step_file * d.frames_sampling;

            % Detector calibration of a DM file or py4DSTEM DataCube, applied at the first alignment
            d.calibration = import_calibration(app, d);
        end

        function get_GPU(app)
            % Function to get all available GPUs
            %
            % Parameters:
            %    app (Quant4DImport)
            %
            % Returns:
            %    None

            % initialize items
            app.GPU.Items = {''};
            app.GPU.ItemsData = 0;
            app.core.sys_constants.nGPU = -1;
            app.core.sys_constants.gpu = struct('memory', {}, 'name', {});   % empty when no usable GPU

            % Check if parallel computing toolbox is installed for GPU acceleration
            if any(strcmpi("Parallel Computing Toolbox", {ver().Name}))
                try app.core.sys_constants.nGPU = gpuDeviceCount(); catch; end
            end

            % Find GPU devices and turn on/off GPU support;
            % `app.GPU.Value` == `0` always means "GPU off"
            switch app.core.sys_constants.nGPU
                case -1
                    app.GPU.Items = {'Parallel Computing Toolbox missing. GPU acceleration disabled.'};
                    app.GPU.Value = 0;
                
                case 0 % no GPU devices
                    app.GPU.Items = {'No GPU found.'};
                    app.GPU.ItemsData = 0;
                    app.GPU.Value = 0;
                
                otherwise % 1 or more devices found
                    maxmem = 0;
                    for i = 1:app.core.sys_constants.nGPU
                        try
                            tmp = parallel.gpu.GPUDevice.getDevice(i);
                            app.core.sys_constants.gpu(i).memory = tmp.TotalMemory;
                            app.core.sys_constants.gpu(i).name = tmp.Name;
                            app.GPU.Items{i} = sprintf('%d. %s %.1f GiB', i, app.core.sys_constants.gpu(i).name, app.core.sys_constants.gpu(i).memory/1024^3);
                            app.GPU.ItemsData(i) = i;
                            
                            % Default to GPU with the most memory
                            if app.core.sys_constants.gpu(i).memory > maxmem
                                maxmem = app.core.sys_constants.gpu(i).memory;
                                app.GPU.Value = i;
                            end
                        catch
                        end
                    end
                    app.GPU.Items{end + 1} = 'GPU off';
                    app.GPU.ItemsData(end + 1) = 0;
            end
        end

        % *********************** UI components ***********************
        % Import/export binning/sampling distances:
        %   app.DiffractionPartialImportPixelsDist
        %   app.RealPartialImportFramesDist
        %   app.DiffractionPartialExportPixelsDist
        %   app.RealPartialExportFramesDist
        %
        % DATASET DIMENSIONS IN FILE ON DISK:
        %   app.ImportPixelsX
        %   app.ImportPixelsY
        %   app.ImportFramesX
        %   app.ImportFramesY
        %
        % IMPORT/EXPORT DIMENSIONS (AFTER BINNING/SAMPLING/CROPPING):
        %   app.DiffractionPartialImportX
        %   app.DiffractionPartialImportY
        %   app.RealPartialImportX
        %   app.RealPartialImportY
        %   app.DiffractionPartialExportX
        %   app.DiffractionPartialExportY
        %   app.RealPartialExportX
        %   app.RealPartialExportY
        %
        % IMPORT/EXPORT START POSITIONS (CROPPING):
        %   app.DiffractionPartialImportXStart
        %   app.DiffractionPartialImportYStart
        %   app.RealPartialImportXStart
        %   app.RealPartialImportYStart
        %   app.DiffractionPartialExportXStart
        %   app.DiffractionPartialExportYStart
        %   app.RealPartialExportXStart
        %   app.RealPartialExportYStart
        %
        %
        % ******************** app.dataset parameters *********************
        %
        % DATASET DIMENSIONS IN FILE ON DISK:
        %   app.dataset_parameters.n_pixels_total
        %   app.dataset_parameters.n_frames_total
        %
        % IMPORT DIMENSIONS (AFTER BINNING/SAMPLING/CROPPING):
        %   app.dataset_parameters.n_pixels
        %   app.dataset_parameters.n_frames
        %
        % IMPORT START POSITIONS (CROPPING):
        %   app.dataset_parameters.pixels_start
        %   app.dataset_parameters.frames_start
        function [notes, binning, xy_start, n_points, xy_end] = range_import_export(app, event)
            % Function to calculate import/export range for pixels/frames
            %
            % Parameters:
            %    app (Quant4DImport)
            %    event (event.EventData)
            %
            % Returns:
            %    notes (str) : Diffraction or Real space-dependent notes on import range and binning
            %    binning (int) : binning distance in Diffraction, sub-sampling distance in Real
            %    xy_start ([int int]) : starting pixels or frames in x,y
            %    n_points ([int int]) : number of pixels or frames in x,y
            %    xy_end ([int int]) : ending pixels or frames in x,y

            source = event.Source;
            
            % `uispinner` upper/lower limits must be different, so now set lower limit `0` but force minimum to `1`
            if isfield(event, "Value") || isprop(event, "Value")
                value = max(event.Value, 1);
            end
           
            % Round positions from ROIs
            if isprop(event,'CurrentPosition')
                position = round(event.CurrentPosition);
            end

            % `space`/`unit`: "Diffraction"/"Pixels" OR "Real"/"Frames"
            if contains(source.Tag, "Diffraction")
                space = "Diffraction";
                unit = "Pixels";
            else
                space = "Real";
                unit = "Frames";
            end

            % `action`: "Import" or "Export"
            if contains(source.Tag, "Import")
                action = "Import";
                % Raw dataset dimensions, e.g. app.ImportPixelsX.Value
                data_size = [app.core.component(action+unit+"X").Value, app.core.component(action+unit+"Y").Value];
            else
                action = "Export";
                % Loaded dataset dimensions
                data_size = app.core.dataset_parameters.("n_"+lower(unit));
            end

            % Binning/Sampling (app.DiffractionPartialImportPixelsDist, app.DiffractionPartialExportPixelsDist, app.RealPartialImportFramesDist or app.RealPartialExportFramesDist)
            binning = app.core.component(space+"Partial"+action+unit+"Dist").Value;
            
            % Get values from UI
            switch source.Tag
                case "Export Diffraction ROI" % From Export Diffraction ROIs
                    xy_start = position(1:2);
                    n_points = max(floor((position(3:4)+1)/binning), 1);
                
                case "Export Real ROI" % From Export Real-space ROIs
                    xy_start = position(1:2);
                    n_points = floor(position(3:4)/binning)+1;
                
                otherwise % From other sources
                    % app.DiffractionPartialImportXStart, app.RealPartialExportXStart etc, (X/Y)Start UIs
                    xy_start = [app.core.component(space+"Partial"+action+"XStart").Value app.core.component(space+"Partial"+action+"YStart").Value];
                    
                    % app.DiffractionPartialImportX, app.RealPartialExportX etc, n_points X & Y UIs
                    n_points = [app.core.component(space+"Partial"+action+"X").Value app.core.component(space+"Partial"+action+"Y").Value];
            end
            
            % Replace value with current event value
            switch source
                case app.core.component(space+"Partial"+action+unit+"Dist")
                    % Binning/Sampling UI
                    binning = value;
                
                case app.core.component(space+"Partial"+action+"XStart")
                    % XStart UI
                    xy_start(1) = value;
                
                case app.core.component(space+"Partial"+action+"YStart")
                    % YStart UI
                    xy_start(2) = value;
                
                case app.core.component(space+"Partial"+action+"X")
                    % n_points X UI
                    n_points(1) = value;
                
                case app.core.component(space+"Partial"+action+"Y")
                    % n_points Y UI
                    n_points(2) = value;
                
                case {app.core.component("Import"+unit+"X") app.core.component("Import"+unit+"Y") app.core.component(action+"Partial"+unit)}
                    % Reset range options if dataset raw dimension changes OR partial selection enables/disables
                    % Update binning/sampling UI limits
                    dist_slider = app.core.component(space+"Partial"+action+unit+"Dist");
                    dist_slider.Limits(2) = min(data_size);
                    
                    % Update preview frame limits
                    if action == "Import" && unit == "Frames"
                        set([app.core.MainApp.PreviewFrameX, app.core.MainApp.PreviewFrameY], ...
                            {"Limits"}, ...
                            {[1 data_size(1)];[1 data_size(2)]}, ...
                            {"Value"}, ...
                            {1;1});     % start at the first frame
                    end
                    binning = 1;
                    xy_start = [1 1];
                    n_points = data_size;
            end

            % In general, n_points are determined by (X/Y)Start and Binning/Sampling, unless n_points are the source
            % Whether n_points X or Y are not the source
            source_index = [app.core.component(space+"Partial"+action+"X") app.core.component(space+"Partial"+action+"Y")] ~= source;
            if unit == "Pixels"
                % Determine n_points X/Y if not source
                n_points(source_index) = max(1, min(n_points(source_index), ...
                                             floor((data_size(source_index)-xy_start(source_index)+1)/binning)));
                xy_start = min(xy_start, data_size-n_points*binning+1);
                
                % Endpoints of Pixel ranges: the last binned block ends binning-1 pixels after its start
                xy_end = xy_start + n_points*binning - 1;

                % Upper limits of Pixel (X/Y)Start and n_points X & Y
                xy_start_limit = data_size - binning + 1;
                n_points_limit = floor(data_size/binning);
                
                % Positions for Export ROI
                position = [xy_start, n_points*binning-1];

                notes = "Diffraction Range (in pixels [px])";
                unit_abbreviation = " px";
                binning_text = "binning to ";

            else % "Frames"
                % Frame sampling has slightly different logic to pixel binning
                n_points(source_index) = min(n_points(source_index), ...
                                             floor((data_size(source_index) - xy_start(source_index))/binning) + 1);
                
                % Endpoints of Frame ranges
                xy_start = min(xy_start, data_size - (n_points-1)*binning);
                xy_end = xy_start + (n_points - 1)*binning;
                
                % Upper limits of Frame (X/Y)Start and n_points X & Y
                xy_start_limit = data_size;
                n_points_limit = floor((data_size-1)/binning)+1;
                
                % Positions for Export ROI
                position = [xy_start (n_points-1)*binning];
                
                notes = "Real-space Range (in frames [fr])";
                unit_abbreviation = " fr";
                binning_text = "sampling ";
            end

            % Set (X/Y)Start, n_points X & Y and Binning/Sampling UIs
            set([app.core.component(space+"Partial"+action+"XStart"); ...
                 app.core.component(space+"Partial"+action+"YStart"); ...
                 app.core.component(space+"Partial"+action+"X"); ...
                 app.core.component(space+"Partial"+action+"Y"); ...
                 app.core.component(space+"Partial"+action+unit+"Dist")], ...
                {"Limits"}, ...
                num2cell([xy_start_limit n_points_limit min(data_size)]'.*[0, 1] + [1, 0], 2), ...
                {"Value"}, ...
                num2cell([xy_start n_points binning]'))

            % Try to update Export ROIs
            if action == "Export"
                set(findobj(app.core.ui_groups.(lower(space)+"_axes"), "Tag", "Export "+space+" ROI"), "Position", position)
            end
            
            points_text = n_points + unit_abbreviation;
            
            % If any binning/sampling add text explaining the change in
            % number of points
            if binning > 1
                points_text = binning_text + points_text + " from " + ...
                     (xy_end - xy_start + 1) + unit_abbreviation;
            end
            
            % If not from 1st to last pixel/frame
            source_index = xy_start > 1 | xy_end < data_size;
            points_text(source_index) = n_points(source_index) + unit_abbreviation + ...
                               ", " + (xy_start(source_index)-1) + "/" + ...
                               (data_size(source_index)-xy_end(source_index)) + ...
                               unit_abbreviation + " offset from start/end";

            % Range notes
            notes = sprintf("%s:\n  X = %s–%s (%s)\n  Y = %s–%s (%s)\n", notes, ["" + xy_start; "" + xy_end; points_text]);
        end

    end


    properties (SetAccess = private)
        PreviewRequested (1,1) logical = false
        NonfiniteChoice (1,1) string = ""
        FileKind (1,1) string = "EMPAD"    % "EMPAD" "Medipix" "MRC" "DM34" "HDF5" or "Custom": inferred from the file
    end

    properties (Access = private)
        swapRequested (1,1) logical = false
        firstShow (1,1) logical = true
    end

    methods (Access = public)
        function openImport(app, swap)
            app.core.closeAnalysis()
            if app.Import_Fig.Visible == "on" && ~swap
                figure(app.Import_Fig)
                return
            end
            app.PreviewRequested = false;
            app.NonfiniteChoice = "";
            app.swapRequested = swap;
            main = app.core.MainApp;
            if main.Mode.Value ~= "Preview"
                main.mock_UI_callbacks(main.Mode, "Preview");
            end
            if swap && app.SwapDataset.Enable
                app.SwapDataset.Value = true;
                app.swapRequested = false;
            end
            % every image window out of the way, the masks too (feedback 2026-12-23); the preview
            % comes back below when one was asked for
            set(app.core.ui_groups.image_figures, "Visible", "off")
            main.show_preview_windows()
            main.update_parity_menus()
            app.update_import_buttons()
            app.core.tmp_variables.window_positions.Import = main.center_import_window();
            app.Import_Fig.Visible = "on";
            if app.firstShow
                app.firstShow = false;
                % Let App Designer draw the importer before restoring its
                % position and refreshing the controls' interaction state.
                drawnow nocallbacks
                app.core.tmp_variables.window_positions.Import = main.center_import_window();
                app.ImportPanel.Enable = "off";
                drawnow nocallbacks
                enabled_changed(app)
                drawnow nocallbacks
            end
            figure(app.Import_Fig)
        end

        function showPreview(app)
            if ~app.PreviewRequested
                app.PreviewRequested = true;
                app.core.MainApp.update_parity_menus()
            end
            app.core.MainApp.show_preview_windows()
        end

        function selection = confirm_nonfinite(app, message, titleText)
            if app.NonfiniteChoice == ""
                fig = app.Import_Fig;
                previousVisibility = fig.Visible;
                restore = onCleanup(@() set(fig, "Visible", previousVisibility));
                fig.Visible = "on";
                figure(fig)
                app.NonfiniteChoice = string(uiconfirm(fig, splitlines(replace(message, "\n", newline)), titleText, ...
                    Options=["Continue", "Set NaNs to 0"], DefaultOption=1, CancelOption=1, Icon="warning"));
            end
            selection = app.NonfiniteChoice;
        end

        function update_import_buttons(app)
            neutral = min(1, app.Import_Fig.Color + 0.02);
            highlight = app.core.sys_constants.highlight_color;
            if isfile(app.ImportFilePath.Value)
                app.ImportFileSelect.BackgroundColor = neutral;
                app.ImportData.BackgroundColor = highlight;
            else
                app.ImportFileSelect.BackgroundColor = highlight;
                app.ImportData.BackgroundColor = neutral;
            end
        end

        function select_dataset_file(app, event, filters, remember)
            % Function called when the user clicks Select or updates
            % the file path on the Import UI (`ImportFileSelect` and
            % `ImportFilePath`, respectively)
            %
            % Parameters:
            %    app (Quant4DImport)
            %    event (event.EventData)
            %    filters (cell) : optional file types for the picker
            %    remember (bool) : fill in the settings of an earlier import of the file
            %        (default true)
            %
            % Returns:
            %    None

            debug_time = tic;
            if nargin < 4
                remember = true;
            end

            if event.Source == app.ImportFileSelect
                if nargin < 3
                    filters = {'*.raw;*.mib;*.mrc;*.dm3;*.dm4;*.npy;*.h5;*.hdf5;*.emd;*.hspy', ...
                        'Supported Formats'; '*.*', 'All Files'};
                end
                % Get user to select a file
                % Start in the folder of the last dataset (the app used to cd() there,
                % which changed MATLAB's current folder behind the user's back)
                start_dir = pwd;
                if isfield(app.core.tmp_variables, "last_dir") && isfolder(app.core.tmp_variables.last_dir)
                    start_dir = app.core.tmp_variables.last_dir;
                end
                [fileName, fileDir] = uigetfile(filters, 'Select 4DSTEM Dataset', start_dir);

                if app.Import_Fig.Visible == "on"
                    figure(app.Import_Fig)
                end
                if isequal(fileName, 0)
                    return
                end
                app.ImportFilePath.Value = fullfile(fileDir, fileName);
            end

            % A new file starts uncalibrated; a calibrated file fills the scan step and
            % voltage in (see calibration_notes)
            new_file = ~isfield(app.core.tmp_variables, "calibration_file") ...
                       || ~isequal(app.core.tmp_variables.calibration_file, string(app.ImportFilePath.Value));
            app.core.tmp_variables.calibration_file = string(app.ImportFilePath.Value);
            app.core.tmp_variables.adopt_calibration = new_file;
            if new_file
                app.PreviewRequested = false;
                app.NonfiniteChoice = "";
                app.core.images.Preview = [];
                app.core.MainApp.set_import_scan_step()
            end

            if isfile(app.ImportFilePath.Value)
                % get file directory and extension
                [fileDir, ~, fileExt] = fileparts(app.ImportFilePath.Value);

                % change to directory containing dataset for future saving
                app.core.tmp_variables.last_dir = fileDir;

                % get file size in bytes
                app.core.tmp_variables.FileSize = dir(app.ImportFilePath.Value).bytes;

                % Display actual file size in bytes and GiB
                app.ImportActualFilesize.Text = sprintf('%d bytes (%.2f GiB)',app.core.tmp_variables.FileSize,app.core.tmp_variables.FileSize/1024^3);

                switch lower(fileExt)
                    case ".mib"
                        % Medipix data
                        app.FileKind = "Medipix";

                    case ".mrc"
                        % MRC data
                        app.FileKind = "MRC";

                    case {".dm3"; ".dm4"}
                        % Gatan K2/K3 data
                        app.FileKind = "DM34";

                    case {".h5"; ".hdf5"; ".emd"; ".hspy"}
                        app.FileKind = "HDF5";

                    case {".raw"}
                        app.FileKind = "EMPAD";

                    otherwise
                        app.FileKind = "Custom";
                end

            else
                % if the file doesn't exist, revert to starting point
                app.ImportActualFilesize.Text = "";
                app.core.tmp_variables.FileSize = 0;

            end

            app.core.MainApp.debug_toc(event, "", debug_time)

            % Further file info
            import_file_type(app, event)

            % A file imported before, unchanged since: fill in the settings it was imported with
            % (File > Open Recent; see quant4d.internal.recentFiles)
            if remember && new_file && isfile(app.ImportFilePath.Value)
                try
                    entry = quant4d.internal.recentFiles("remembered", app.ImportFilePath.Value);
                    if ~isempty(entry)
                        apply_import_settings(app, entry.import)
                    end
                catch problem
                    warning("Quant4D:recentFiles", "Could not fill in the last import settings: %s", problem.message)
                end
            end

            app.update_import_buttons()
            if app.core.MainApp.Mode.Value == "Preview"
                app.core.MainApp.show_preview_windows()
                app.core.MainApp.update_parity_menus()
            end
        end
    end

    % Callbacks that handle component events
    methods

        % Code that executes after component creation
        function startup_function(app, core)
            % Register this app with the shared core and prepare its window
            %
            % Parameters:
            %    app (Quant4DImport)
            %    core (quant4d.Session) : shared state of the Quant4D apps
            %
            % Returns:
            %    None

            arguments
                app
                core (1,1) quant4d.Session
            end

            app.core = core;
            core.ImportApp = app;
            app.Import_Fig.Visible = "off";

            % make sure slider ticks are off
            set(findobj(app.Import_Fig,'Type','uirangeslider','-or','Type','uislider'),'MinorTicks',[])
            set(findobj(app.Import_Fig,'Type','uirangeslider','-or','Type','uislider'),'MajorTicks',[])

            quant4d.fixIconPaths(app, fileparts(mfilename('fullpath')), "Quant4DImport.xml")
            app.EnabledListener = addlistener(core, "EnabledChanged", @(~,~) enabled_changed(app));
        end

        % Window key press function: Import_Fig
        function import_key_pressed(app, event)
            if strcmp(event.Key, "escape")
                close_request(app, event)
            else
                app.core.MainApp.shortcut_key(app.Import_Fig, event);
            end
        end

        % Close request function: Import_Fig
        function close_request(app, event)
            % Parameters:
            %    app (Quant4DImport)
            %
            % Returns:
            %    None

            import_callbacks(app, struct("Source", app.CancelImport, "EventName", 'ButtonPushed'));
        end

        % Button pushed function: CancelImport, ImportData
        function import_callbacks(app, event)
            % Function called when the user clicks ImportData,
            % CancelImport, or ShowImportWindow (on the main UI). 
            %
            % Parameters:
            %    app (Quant4DImport)
            %    event (event.EventData)
            %
            % Returns:
            %    None

            switch event.Source
                case app.core.MainApp.ShowImportWindow
                    app.openImport(false)

                case app.CancelImport
                    app.swapRequested = false;
                    app.PreviewRequested = false;
                    app.NonfiniteChoice = "";
                    app.core.figures.Import.Visible = "off";
                    if app.core.MainApp.Mode.Value == "Preview"
                        app.core.MainApp.show_preview_windows()
                        app.core.MainApp.update_parity_menus()
                    end
                    
                    % Try to re-enter previous detector mode from Import Preview Mode
                    if app.core.MainApp.Mode.Value == "Preview" && isfield(app.core.common_parameters,'detector_mode')
                        app.core.MainApp.mock_UI_callbacks(app.core.MainApp.Mode, app.core.common_parameters.detector_mode);
                    end

                case app.core.MainApp.ReimportMenu
                    % Re-import the current dataset, mostly for debugging
                    if ~isfield(app.core.tmp_variables,'prev_D')
                        return;
                    end
                    
                    app.core.MainApp.unload_data()
                    app.core.dataset_parameters = app.core.tmp_variables.prev_D;
                    app.core.MainApp.import_data(event)

                case {app.ImportData app.core.MainApp.PreviewButton}
                    % Preview keeps the current tools open. Import ends the
                    % old analysis session before validating or replacing data.
                    if event.Source == app.ImportData
                        app.core.closeAnalysis()
                    end
                    app.core.tmp_variables.Preview = [];

                    if ~isfile(app.ImportFilePath.Value)
                        app.core.MainApp.notification_dialog(...
                                            "warn", ...
                                            'The entered file path is invalid!', ...
                                            'Invalid File!');
                    
                    elseif app.ImportDataType.Value == "unknown"
                        app.core.MainApp.notification_dialog(...
                                            "warn", ...
                                            'Select the correct data type!', ...
                                            'Select Data Type!');
                    
                    else
                        if event.Source == app.ImportData && app.GPU.Value
                            % a last look at the GPU's free memory (another program may have taken some
                            % since the options were set): turns the GPU off, with a warning, if too little
                            import_box_input(app, struct("Source", app.GPU, "EventName", "ValueChanged"))
                        end
                        if event.Source == app.ImportData
                            % Import data; hide the Import window now so it does not cover
                            % the Preview window and progress dialog during the import
                            app.core.figures.Import.Visible = "off";
                            drawnow
                            
                            % Swap Dataset: the detectors kept are for the axes as they are now
                            turned = app.SwapDataset.Value && ~isempty(app.core.dataset_parameters) && ...
                                quant4d.internal.getfieldOr(app.core.dataset_parameters, "transposed", false);

                            % unload data unless `SwapDataset` is ticked
                            app.core.MainApp.unload_data(app.SwapDataset.Value)
                            
                            % gather all options from the Import UI, preview mode = false
                            app.core.dataset_parameters = gather_import_options(app, false);
                            
                            % Backup current `app.D`
                            app.core.tmp_variables.prev_D = app.core.dataset_parameters;
                            if turned
                                app.core.dataset_parameters.transpose_import = true;
                            end
                            app.core.MainApp.import_data(event)
                        else
                            % gather all options from the Import UI, preview mode = true
                            app.core.tmp_variables.Preview = gather_import_options(app, true);
                        end
                    end

                case {app.core.MainApp.SwapDiffractionXYMenu app.core.MainApp.SwapRealspaceXYMenu}
                    % Refresh axes settings etc when dimensions swapped
                    app.core.MainApp.prepare_data(event)

            end
        end

        % Callback function: ImportFilePath, ImportFileSelect
        function import_select_file(app, event)
            select_dataset_file(app, event)
        end

        % Value changed function: SubDataset
        function import_file_type(app, event)
            % Function called when the user selects a new file type
            % category (`FileKind`, inferred from the file name and size) or selects a new `SubDataset`
            % 
            % Parameters:
            %    app (Quant4DImport)
            %    event (event.EventData)
            %
            % Returns:
            %    None

            % Make an initial guess at the file dimensions (assume ~square field of view: NFrX≈NFrY)
            debug_time = tic;

            % Medipix data are saved as a .mib file of varying bit-depth as unsigned integers of the next highest class
            %   (i.e. 12-bit is saved as a 16-bit unsigned integer) with big-endian ordering.
            % EMPAD data are saved as a .raw file with 32-bit depth with little endian ordering.
            % Fiji/ImageJ tend to save their files with big-endian ordering, though this is also system- and user-dependent.

            notes = "";
            err = 0;
            app.ImportDataType.Items = {'Select Data Type';
                                        '8-bit Signed';
                                        '8-bit Unsigned';
                                        '16-bit Signed';
                                        '16-bit Unsigned';
                                        '32-bit Real';
                                        '32-bit Signed';
                                        '32-bit Unsigned';
                                        '64-bit Real';
                                        '64-bit Signed';
                                        '64-bit Unsigned'};

            app.ImportDataType.ItemsData = {'unknown';
                                            'int8';
                                            'uint8';
                                            'int16';
                                            'uint16';
                                            'single';
                                            'int32';
                                            'uint32';
                                            'double';
                                            'int64';
                                            'uint64'};

            app.core.tmp_variables.dm = [];
            app.core.tmp_variables.h5 = [];
            app.core.tmp_variables.header = [];
            frame_count = 0;            % frames in a header that does not state the scan's shape
            set([app.DatasetOffset app.DataHeader app.DataFooter], "Value",0)
            app.core.tmp_variables.fileTail = 0;
            app.ImportByteOrder.Value = "l";
            app.ImportDataType.Value = "unknown";
            
            if isequal(event.Source, app.ImportFileSelect) || isequal(event.Source, app.ImportFilePath)
                set(app.SubDataset, "Items",{}, "Enable", "off")
            end
            
            if isfile(app.ImportFilePath.Value)
                switch app.FileKind
                    case "EMPAD"
                        file = dir(app.ImportFilePath.Value);
                        [layout, note] = quant4d.detectEmpad(app.ImportFilePath.Value, file.bytes);
                        app.ImportDataType.Value = "single";
                        if isempty(layout)
                            app.FileKind = "Custom";
                            get_dims_from_name(app, app.ImportFilePath.Value)
                            notes = note;
                        else
                            app.DataFooter.Value = layout.footer;
                            set([app.ImportPixelsX, app.ImportPixelsY], "Value", 128)
                            app.ImportFramesX.Value = layout.scan(1);
                            app.ImportFramesY.Value = layout.scan(2);
                            notes = compose("EMPAD v%d, 128 × 128, little-endian float32, %d-byte frame footer.", ...
                                layout.version, layout.footer) + newline + note;
                        end

                    case "Medipix"
                        app.ImportDataType.Items = ["Select Data Type"; ["1 or 6";"12";"24"]+"-bit Padded Unsigned"];
                        app.ImportDataType.ItemsData = {"unknown";"uint8";"uint16";"uint32"};
                        fid = fopen(app.ImportFilePath.Value,"r");
                        fmeta = strsplit(fread(fid, 128, 'uint8=>char')', ',');
                        
                        % Signature character in header
                        if numel(fmeta) >= 7 && ismember(lower(fmeta{7}(1)), ["r", "u"])
                            % Re-read with known header size
                            frewind(fid)
                            fmeta = strsplit(fread(fid, str2double(fmeta{3}), 'uint8=>char')', ',');
                            
                            dtype = lower(fmeta{7});
                            bitsize = str2double(fmeta(end-1));
                            
                            if dtype(1) == 'u'
                                switch bitsize
                                    case {1; 6}, app.ImportDataType.Value = "uint8";
                                    case 12, app.ImportDataType.Value = "uint16";
                                    case 24, app.ImportDataType.Value = "uint32";
                                end
                            end
                            
                            app.DataHeader.Value = str2double(fmeta{3});
                            app.ImportByteOrder.Value = "b";
                            app.ImportPixelsX.Value = str2double(fmeta{5});
                            app.ImportPixelsY.Value = str2double(fmeta{6});
                            notes = sprintf(['Dim: X = %s, Y = %s\nData type: %s\nPixel depth: %d bit\n' ...
                                             'Data header: %s bytes\nBig endian'], fmeta{5}, fmeta{6}, fmeta{7}, bitsize, fmeta{3});
                            guess_frames_from_size(app);
                            if app.ImportDataType.Value ~= "unknown" && isempty(quant4d.parseDimsFromName(app.ImportFilePath.Value))
                                frame_count = floor(app.core.tmp_variables.FileSize/(app.DataHeader.Value + ...
                                    app.ImportPixelsX.Value*app.ImportPixelsY.Value*app.core.byte_size.(app.ImportDataType.Value)));
                            end
                            get_dims_from_name(app, app.ImportFilePath.Value)
                        
                        else
                            notes = 'Unrecognizable as a Medipix/.mib file.';
                            err = -1;
                        end
                        fclose(fid);

                    case "MRC"
                        % Read in MRC header - first 1024 bytes
                        fid = fopen(app.ImportFilePath.Value,"r");
                        fseek(fid,208,'bof');
                        map = fread(fid, [1, 4], 'uint8=>char');
                        
                        % Signature characters
                        if map == "MAP "
                            % Bytes for Endianness
                            e = fread(fid, 2, "uint8");
                            
                            if e(1) == 68 && ismember(e(2), [65, 68])
                                app.ImportByteOrder.Value = "l";
                                bo = 'Little Endian';
                            
                            elseif e(1) == 17 && e(2) == 17
                                app.ImportByteOrder.Value = "b";
                                bo = 'Big Endian';
                            
                            else
                                bo = 'Unknown Endianness';
                            
                            end

                            frewind(fid);
                            
                            % X, Y and Z, only 3D
                            dim = fread(fid,3,"uint32");
                            
                            app.ImportPixelsX.Value = dim(1);
                            app.ImportPixelsY.Value = dim(2);
                            app.ImportFramesX.Value = dim(3);
                            
                            app.core.MainApp.guess_frames_from_dim3(dim(3))
                            if isempty(quant4d.parseDimsFromName(app.ImportFilePath.Value))
                                frame_count = dim(3);
                            end
                            get_dims_from_name(app, app.ImportFilePath.Value)

                            dtype = fread(fid,1,"uint32");
                            
                            switch dtype
                                case 0
                                    app.ImportDataType.Value = "int8";
                                    tnote = "8-bit Signed Integer";
                                
                                case 1
                                    app.ImportDataType.Value = "int16";
                                    tnote = "16-bit Signed Integer";
                                
                                case 2
                                    app.ImportDataType.Value = "single";
                                    tnote = "32-bit Real Float";
                                
                                case 3
                                    tnote = "16-bit Complex Signed Integer, unsupported";
                                
                                case 4
                                    tnote = "32-bit Complex Float, unsupported";
                                
                                case 6
                                    app.ImportDataType.Value = "uint16";
                                    tnote = "16-bit Unsigned Integer";
                                
                                otherwise
                                    tnote = "Uknown data type";
                            end

                            % data start after the 1024-byte header and any extended header (NSYMBT)
                            fseek(fid, 92, 'bof');
                            extended = fread(fid, 1, "int32");
                            app.DatasetOffset.Value = 1024 + max(0, extended);
                            notes = sprintf('Dim: X = %d, Y = %d, Z = %d\n%s, %s\n** The data offset of this MRC file is %d bytes', ...
                                dim, tnote, bo, app.DatasetOffset.Value);
                        else
                            notes = sprintf('Unrecognizable as MRC.\n\n"MAP " word missed.');
                            err = -1;
                        end
                        fclose(fid);

                    case "DM34"
                        % Read .dm3/4 tag values
                        try app.core.tmp_variables.dm = dmInfo(app.ImportFilePath.Value);catch;end
                        
                        if iscell(app.core.tmp_variables.dm) && numel(app.core.tmp_variables.dm) > 1
                            % List all images' names in `app.SubDataset`
                            pdim = zeros(numel(app.core.tmp_variables.dm)-1, 1);
                            app.SubDataset.Enable = "on";
                            for i = 1:numel(pdim)
                                app.SubDataset.Items{i} = char(app.core.tmp_variables.dm{i}.Name);
                                pdim(i) = prod(cell2mat(app.core.tmp_variables.dm{i}.Dimensions));
                            end
                            
                            % Select sub-image with the largest dimension; unless manual selected
                            if event.Source == app.SubDataset
                                app.SubDataset.Value = event.Value;
                            else
                                [~, i] = max(pdim);
                                app.SubDataset.Value = app.SubDataset.Items{i};
                            end
                            
                            % Info of selected sub-image
                            dm = app.core.tmp_variables.dm{[strcmp(app.SubDataset.Items, app.SubDataset.Value), false]};
                            finfo = app.core.tmp_variables.dm{end};
                            
                            % Read dimensions
                            dims = dm.Dimensions;
                            
                            % Fill missing dimensions as 1
                            for i = 1:4
                                if i > numel(dims)
                                    dims{i} = 1;
                                end
                            end

                            set([app.ImportPixelsX, ...
                                 app.ImportPixelsY, ...
                                 app.ImportFramesX, ...
                                 app.ImportFramesY], ...
                                {"Value"}, dims)
                            
                            % Find offset, file tail, data type, byte-order of dataset
                            app.DatasetOffset.Value = dm.Data.offset;
                            try app.ImportDataType.Value = dm.Data.dataType; catch;end
                            app.core.tmp_variables.fileTail = finfo.fileSize - dm.Data.offset - dm.Data.size;
                            
                            % If pixels are not scalars (e.g. complex image)
                            if dm.ImageDataType.pixel ~= "scalar"
                                app.ImportDataType.Value = "unknown";
                            end

                            % Is it little endian?
                            if finfo.liEndian
                                app.ImportByteOrder.Value = "l";
                                bo = 'Little Endian';
                            else
                                app.ImportByteOrder.Value = "b";
                                bo = 'Big Endian';
                            end

                            notes = sprintf("Dim: X = %d, Y = %d, Z = %d, W = %d\nDM%d, %s\nData-type: %s\n" ...
                                +"Selected sub-image's offset is %d bytes.", ...
                                dims{:}, finfo.version, bo, dm.ImageDataType.full, dm.Data.offset);

                            if dims{4} == 1
                                frame_count = dims{3};
                                app.core.MainApp.guess_frames_from_dim3(dims{3});
                            end

                        else
                            notes = "Read DM file error: " + app.core.tmp_variables.dm;
                            err = -1;
                        end

                    case "HDF5"
                        try
                            app.core.tmp_variables.h5 = app.core.MainApp.h5_datasets(app.ImportFilePath.Value);
                        catch
                            notes = 'Read HDF5 file error';
                            err = -1;
                        end

                        if ~err
                            app.SubDataset.Enable = "on";
                            % Select sub-image with the 1st largest dimension; unless manual selected
                            if event.Source ~= app.SubDataset
                                % List all images' names in `app.SubDataset`
                                pdim = zeros(numel(app.core.tmp_variables.h5)-1, 1);
                                for i = 1:numel(pdim)
                                    app.SubDataset.Items{i} = char(app.core.tmp_variables.h5(i).Name);
                                    pdim(i) = prod(app.core.tmp_variables.h5(i).Dataspace.Size);
                                end
                                [~, i] = max(pdim);
                                app.SubDataset.Value = app.SubDataset.Items{i};
                            end
                            
                            % Info of selected sub-image
                            h5i = app.core.tmp_variables.h5([strcmp(app.SubDataset.Items, app.SubDataset.Value), false]);
                            
                            % Read dimensions
                            dims = h5i.Dataspace.Size;
                            
                            % Fill missing dimensions as 1
                            for i = 1:4
                                if i > numel(dims)
                                    dims(i) = 1;
                                end
                            end
                            
                            % set Import UI values
                            set([app.ImportPixelsX; ...
                                 app.ImportPixelsY; ...
                                 app.ImportFramesX; ...
                                 app.ImportFramesY], ...
                                {"Value"},num2cell(dims)')
                            
                            % Find offset, file tail, data type, byte-order of dataset
                            if h5i.offset == -1
                                app.DatasetOffset.Value = 0;
                                noteoffs = 'This dataset is not "contiguous", thus data offset is unknown.';
                            else
                                app.DatasetOffset.Value = h5i.offset;
                                noteoffs = "Selected dataset's offset is "+h5i.offset+" bytes.";
                            end

                            app.core.tmp_variables.fileTail = app.core.tmp_variables.h5(end).size - app.DatasetOffset.Value - h5i.size;
                            
                            % If data type is unknown
                            if ~isempty(h5i.type)
                                app.ImportDataType.Value = h5i.type;
                            end

                            if endsWith(h5i.byte_order, "_BE")
                                app.ImportByteOrder.Value = "b";
                                bo = 'Big Endian';
                            else
                                app.ImportByteOrder.Value = "l";
                                bo = 'Little Endian';
                            end

                            notes = sprintf("Dim: X = %d, Y = %d, Z = %d, W = %d\n%s, %s\n%s", dims, bo, h5i.Datatype.Type, noteoffs);
                            
                            if dims(4) == 1
                                frame_count = dims(3);
                                app.core.MainApp.guess_frames_from_dim3(dims(3));
                            end
                        end

                    otherwise % "Custom"
                        get_dims_from_name(app, app.ImportFilePath.Value)
                        app.ImportDataType.Value = "single";
                        notes = "Custom import";

                end
            else
                notes = "File path is invalid";
                err = -1;
            end

            % Calibration of a DM3/DM4 image or py4DSTEM DataCube; a new file adopts its
            % scan step and voltage
            app.core.tmp_variables.file_notes = string(notes);
            adopt = isfield(app.core.tmp_variables, "adopt_calibration") && app.core.tmp_variables.adopt_calibration;
            app.core.tmp_variables.adopt_calibration = false;
            if err ~= -1
                [text, given] = calibration_notes(app, adopt);
                notes = string(notes) + text;
                if ismember(app.FileKind, ["DM34" "HDF5" "MRC" "Medipix"])     % (a type that is not supported stays "unknown": no import)
                    app.core.tmp_variables.header = struct( ...
                        "data_type", quant4d.internal.stateNames("dtype", "toJson", string(app.ImportDataType.Value)), ...
                        "byte_order", string(app.ImportByteOrder.Value), "offset", app.DatasetOffset.Value, ...
                        "frame_header", app.DataHeader.Value, "frame_footer", app.DataFooter.Value, ...
                        "detector", [app.ImportPixelsX.Value app.ImportPixelsY.Value], ...
                        "scan", [app.ImportFramesX.Value app.ImportFramesY.Value], "frame_count", double(frame_count), ...
                        "ordered", app.FileKind ~= "HDF5", ...
                        "kV", given.kV, "scan_step", given.scan_step, "scan_units", given.scan_units);
                end
            end
            app.ImportFileMetadata.Value = notes;

            if app.ImportDataType.Value == "unknown" &&  err ~= -1
                app.core.MainApp.notification_dialog(...
                                    "warn", ...
                                    "The data type indicated in the file's metadata is not supported/recognized.", ...
                                    "Invalid Data Type!");
            end

            app.core.MainApp.debug_toc(event, "", debug_time)

            % Reset import range selections
            range_import_export(app, struct("Source", app.ImportPixelsX, "EventName", []));
            range_import_export(app, struct("Source", app.ImportFramesX, "EventName", []));
            import_box_input(app, event)
        end

        % Value changed function: DataFooter, DataHeader, DatasetOffset, 
        % ...and 21 other components
        function import_box_input(app, event)
            % Function called when the user interacts with the Import UI
            % 
            % Parameters:
            %    app (Quant4DImport)
            %    event (event.EventData)
            %
            % Returns:
            %    None

            debug_time = tic;
            
            % Decision D1: the Pixels fields are always the detector and the Frames fields
            % always the scan; the axis-order dropdown only tells the reader how the file
            % is laid out, so changing it no longer reorders the size fields.

            % initialize parameters
            app.ImportEstimatedFilesize.Text = "";
            notes = "";
            diffraction_event = event;
            real_event = event;

            if isfile(app.ImportFilePath.Value)
                % Update Diffraction and Real-space import ranges; use dummy event if source is not a range UI
                if ~contains(event.Source.Tag, "Diffraction")
                    diffraction_event = struct("Source",app.DiffractionPartialImportPixelsDist, "Value",app.DiffractionPartialImportPixelsDist.Value);
                end
                if ~contains(event.Source.Tag, "Real")
                    real_event = struct("Source",app.RealPartialImportFramesDist, "Value",app.RealPartialImportFramesDist.Value);
                end

                [diffraction_note, ~, ~, n_pixels, ~] = range_import_export(app, diffraction_event);
                [real_note, ~, ~, n_frames, ~] = range_import_export(app, real_event);
                notes = diffraction_note + real_note;
                
                % Enable/Disable Range UIs
                set(app.DiffractionPartialImportGrid.Children, "Enable", app.ImportPartialPixels.Value)
                set(app.RealPartialImportGrid.Children, "Enable", app.ImportPartialFrames.Value)
                
                % Current dataset dimensions
                irng = [n_pixels n_frames];
                
                % Allow for virtual memory mapping in some situations
                if app.DataHeader.Value == 0 && app.DataFooter.Value == 0 ...
                        && (app.FileKind ~= "HDF5" || app.DatasetOffset.Value) ...
                        && app.ImportAxisOrder.Value == "kr" ...
                        && app.ImportByteOrder.Value == app.core.sys_constants.system_endianness && ~contains(app.ImportDataType.Value,'int') ...
                        && isequal([app.ImportPixelsX.Value app.ImportPixelsY.Value app.ImportFramesX.Value app.ImportFramesY.Value], irng)
                    app.MemoryType.Enable = "on";
                else
                    app.MemoryType.Enable = "off";
                    app.MemoryType.Value = "Physical Memory";
                end

                % Calculate dataset size and memory usage
                if app.ImportDataType.Value ~= "unknown"
                    bytesize = app.core.byte_size.(app.ImportDataType.Value);
                    if startsWith(app.ImportAxisOrder.Value, "kr")
                        app.core.tmp_variables.EstSize = app.DatasetOffset.Value + ...
                                                    app.core.tmp_variables.fileTail + ...
                                                    (app.DataHeader.Value + app.ImportPixelsX.Value*app.ImportPixelsY.Value*bytesize + app.DataFooter.Value) * app.ImportFramesX.Value*app.ImportFramesY.Value;
                    else
                        app.core.tmp_variables.EstSize = app.DatasetOffset.Value + ...
                                                    app.core.tmp_variables.fileTail + ...
                                                    (app.DataHeader.Value + app.ImportFramesX.Value*app.ImportFramesY.Value*bytesize + app.DataFooter.Value) * app.ImportPixelsX.Value*app.ImportPixelsY.Value;
                    end

                    app.ImportEstimatedFilesize.Text = sprintf('%d bytes (%.2f GiB)',app.core.tmp_variables.EstSize,app.core.tmp_variables.EstSize/1024^3);

                    if contains(app.ImportDataType.Value,'int')
                        if bytesize > 4
                            f = "double";
                        else
                            f = "single";
                        end
                        bytesize = app.core.byte_size.(f);
                        notes = notes+"\nDataset will be converted into "+bytesize*8+"-bit Real.";
                    end
                    notes = notes+"\nImport by "+app.MemoryType.Value+"\n"+check_memory(app, event, n_pixels, n_frames, bytesize);
                    notes = notes+"\n\n"+check_GPU_memory(app, n_pixels, n_frames);
                end
                
                % Allow to swap dataset/keep parameters if the dimensions are identical
                app.SwapDataset.Enable = ~isempty(app.core.dataset_parameters) && isequal(irng, [app.core.dataset_parameters.n_pixels(1) app.core.dataset_parameters.n_pixels(2) app.core.dataset_parameters.n_frames(1) app.core.dataset_parameters.n_frames(2)]);
                if ~app.SwapDataset.Enable
                    app.SwapDataset.Value = false;
                elseif app.swapRequested
                    app.SwapDataset.Value = true;
                    app.swapRequested = false;
                end
                
                if app.SwapDataset.Value
                    notes = notes+"\n\nSwapping dataset - keep current setups/alignments etc.";
                end
            else
                % default to GPU off when no file path is present
                app.GPU.Value = 0;
            end

            app.ImportSummary.Value = sprintf(notes);

            if event.Source == app.ImportByteOrder && app.PreviewRequested && ...
                    app.core.MainApp.Mode.Value == "Preview"
                app.core.MainApp.mock_UI_callbacks(app.core.MainApp.PreviewButton)
            end

            app.core.MainApp.debug_toc(event, "", debug_time)
        end

        % Value changed function: ImportScanStep, ImportScanUnits, 
        % ...and 1 other component
        function calibration_callbacks(app, event)
            app.core.SettingsApp.calibration_callbacks(event)
        end
    end

    % App creation
    methods (Access = public)

        % Construct app
        function app = Quant4DImport(varargin)
            app = app@matlab.apps.App(varargin{:});

            if nargout == 0
                clear app
            end
        end
    end
end