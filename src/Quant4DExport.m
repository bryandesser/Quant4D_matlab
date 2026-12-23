classdef Quant4DExport < matlab.apps.App

    % Used to locate and load the app's XML configuration file
    properties (Access = public, Constant)
        AppConfigFilename = './Quant4DExport.xml'; % File path to the app configuration file containing component layout and settings
    end

    % Properties that correspond to app components
    properties (Access = public)
        Save_Fig                        matlab.ui.Figure
        Save_FigGrid                    matlab.ui.container.GridLayout
        SavePanel                       matlab.ui.container.Panel
        SaveGrid                        matlab.ui.container.GridLayout
        SaveDirectoryGrid               matlab.ui.container.GridLayout
        SaveDirectoryButton             matlab.ui.control.Button
        SaveDirectoryPath               matlab.ui.control.EditField
        SaveTabGroup                    matlab.ui.container.TabGroup
        SaveImagesTab                   matlab.ui.container.Tab
        SaveImagesGrid                  matlab.ui.container.GridLayout
        SaveImagePrefixGrid             matlab.ui.container.GridLayout
        FilenamePrefixLabel             matlab.ui.control.Label
        SaveImagePrefix                 matlab.ui.control.EditField
        SavePrefixAngleGrid             matlab.ui.container.GridLayout
        SavePrefixAngleLabel            matlab.ui.control.Label
        SavePrefixAngleInner            matlab.ui.control.CheckBox
        SavePrefixAngleOuter            matlab.ui.control.CheckBox
        SaveImageListGrid               matlab.ui.container.GridLayout
        ImagestoSaveMultiselectwithCtrlShiftLabel  matlab.ui.control.Label
        SaveImageSelectAll              matlab.ui.control.CheckBox
        SaveImageList                   matlab.ui.control.ListBox
        OverlayPanel                    matlab.ui.container.Panel
        OverlayGrid                     matlab.ui.container.GridLayout
        OverlayScaleBar                 matlab.ui.control.CheckBox
        OverlayWheel                    matlab.ui.control.CheckBox
        OverlayInset                    matlab.ui.control.CheckBox
        AnnotFormat                     matlab.ui.control.DropDown
        OverlayLabel                    matlab.ui.control.CheckBox
        OverlayTemplate                 matlab.ui.control.EditField
        PanelColumnsGrid                matlab.ui.container.GridLayout
        PanelColumnsLabel               matlab.ui.control.Label
        PanelColumns                    matlab.ui.control.Spinner
        SavePanelButton                 matlab.ui.control.Button
        SaveImageFormatGrid             matlab.ui.container.GridLayout
        SaveImageTIFF                   matlab.ui.control.CheckBox
        SaveImagePNGGrid                matlab.ui.container.GridLayout
        SaveImagePNG                    matlab.ui.control.CheckBox
        SaveImageAnnotations            matlab.ui.control.CheckBox
        SaveImgAnnotDPILabel            matlab.ui.control.Label
        SaveImageDPI                    matlab.ui.control.NumericEditField
        ExportDatasetTab                matlab.ui.container.Tab
        ExportGrid                      matlab.ui.container.GridLayout
        ExportFileGrid                  matlab.ui.container.GridLayout
        FilenameLabel                   matlab.ui.control.Label
        ExportFilename                  matlab.ui.control.EditField
        ExportDimensionSuffix           matlab.ui.control.CheckBox
        ExportDataType                  matlab.ui.control.DropDown
        ExportByteOrder                 matlab.ui.control.DropDown
        ExportPartialPixels             matlab.ui.control.CheckBox
        DiffractionPartialExportGrid    matlab.ui.container.GridLayout
        BinningDistanceLabel_2          matlab.ui.control.Label
        DiffractionPartialExportPixelsDist  matlab.ui.control.Spinner
        xsub1Label_3                    matlab.ui.control.Label
        DiffractionPartialExportXStart  matlab.ui.control.Spinner
        ysub1Label_3                    matlab.ui.control.Label
        DiffractionPartialExportYStart  matlab.ui.control.Spinner
        ENPxXl                          matlab.ui.control.Label
        DiffractionPartialExportX       matlab.ui.control.Spinner
        ENPxYl                          matlab.ui.control.Label
        DiffractionPartialExportY       matlab.ui.control.Spinner
        RealPartialExportGrid           matlab.ui.container.GridLayout
        xsub1Label_4                    matlab.ui.control.Label
        RealPartialExportXStart         matlab.ui.control.Spinner
        ysub1Label_4                    matlab.ui.control.Label
        RealPartialExportYStart         matlab.ui.control.Spinner
        ENFrXl                          matlab.ui.control.Label
        RealPartialExportX              matlab.ui.control.Spinner
        ENFrYl                          matlab.ui.control.Label
        RealPartialExportY              matlab.ui.control.Spinner
        SamplingIntervalLabel           matlab.ui.control.Label
        RealPartialExportFramesDist     matlab.ui.control.Spinner
        SummaryLabel                    matlab.ui.control.Label
        ExportNotes                     matlab.ui.control.TextArea
        ExportPartialFrames             matlab.ui.control.CheckBox
        SaveExportButtonGrid            matlab.ui.container.GridLayout
        SaveExport                      matlab.ui.control.Button
        SaveCloseButton                 matlab.ui.control.Button
    end

    % Shared state (see `quant4d.Session`) and the listener that follows its enabled state
    properties (Access = public)
        core                            quant4d.Session
        EnabledListener                 event.listener
        DefaultLabelTemplate string = "{image}: {mode}"
        PhaseImages string = ["CoMPh" "CoMPhMag"]      % coloured by direction: the colour wheel overlay
        PanelOrder string = strings(1, 0)    % the selected images in the order they were clicked
        FileNames string = strings(1, 0)     % the file name of each list item (the labels add the panel letter)
    end

    methods (Access = public)

        function enabled_changed(app)
            % Enable/disable this window like the main window does
            %
            % Parameters:
            %    app (Quant4DExport)
            %
            % Returns:
            %    None

            app.SavePanel.Enable = matlab.lang.OnOffSwitchState(app.core.enabled);
        end

        function err = export_data(app, event)
            % Function to export data as `.h5` or `.raw`
            %
            % Parameters:
            %    app (Quant4DExport)
            %    event (event.EventData)
            %
            % Returns:
            %    err (int | bool) : error code, default: false, -1 if an error has occurred

            err = false;

            % export full file name with directory path
            app.core.tmp_variables.efile = fullfile(app.SaveDirectoryPath.Value, app.ExportFilename.Value+"."+app.core.MainApp.export_extension());

            % notify user and exit if the file already exists
            if isfile(app.core.tmp_variables.efile)
                app.core.MainApp.notification_dialog("warn", "File: '"+app.core.tmp_variables.efile+"' already exists!",'File Exists!');
                return
            end

            % Update export range
            [pixels_dist, pixels_start, n_pixels, pixels_end, frames_dist, frames_start, n_frames] = update_export_range(app, event);

            % Local variables
            data_type = app.core.dataset_parameters.data_type;
            frame_size = n_pixels(1) * n_pixels(2) * app.core.dataset_parameters.byte_size;
            byte_order = app.ExportByteOrder.Value;

            % Progress window with per-second-updating `timer`
            [app.core.tmp_variables.progress_dialog, app.core.tmp_variables.tmr] = app.core.MainApp.import_export_progress("Export", n_frames(1)*n_frames(2), frame_size);

            % Make dataset 4D
            app.core.data = reshape(app.core.data, [app.core.dataset_parameters.n_pixels, app.core.dataset_parameters.n_frames]);

            if ismember(app.ExportDataType.Value, ["h5" "emd"])
                % Sort out the h5 data type string; e.g. H5T_IEEE_F32LE, H5T_IEEE_F32BE, H5T_IEEE_F64LE, H5T_IEEE_F64BE
                h5dt = "H5T_IEEE_F" + app.core.byte_size.(data_type)*8 + upper(byte_order) + "E";

                % C-like array indices for H5 low-level APIs
                property_list = H5P.create('H5P_DATASET_CREATE');
                if app.ExportDataType.Value == "emd"
                    % py4DSTEM DataCube, as the Python version: contiguous, so Quant4D can
                    % import the file again by offset
                    [file_id, dataset_path] = quant4d.emdCreate(app.core.tmp_variables.efile);
                else
                    file_id = H5F.create(app.core.tmp_variables.efile);
                    dataset_path = '/data';
                    H5P.set_chunk(property_list, [1, 1, n_pixels(2), n_pixels(1)]);
                end
                type_id = H5T.copy(h5dt);
                file_space_id = H5S.create_simple(4, [n_frames(2), n_frames(1), n_pixels(2), n_pixels(1)], []);
                memory_space_id = H5S.create_simple(2, [n_pixels(2), n_pixels(1)], []);
                dataset_id = H5D.create(file_id, dataset_path, type_id, file_space_id, property_list);
                quant4d.internal.h5put(dataset_id, "attr", "units", "pixel intensity");

                % Whole data in one go
                %         H5D.write(dset_id,'H5ML_DEFAULT','H5S_ALL','H5S_ALL','H5P_DEFAULT', ...
                %           data(pixels_start(1):pixels_end(1), pixels_start(2):pixels_end(2), frames_start(1):frames_end(1), frames_start(2):frames_end(2)));

                % One frame at a time
                for frame_y = 0 : n_frames(2) - 1
                    for frame_x = 0 : n_frames(1) - 1
                        % Break when Cancel pressed in the progress dialog
                        if ~isvalid(app.core.tmp_variables.progress_dialog) || app.core.tmp_variables.progress_dialog.Cancelled
                            err = -1;
                            break;
                        end

                        % Update processed Frame Number for progress update
                        app.core.tmp_variables.frame_number(1) = frame_y*n_frames(1) + frame_x + 1;
                        H5S.select_hyperslab(file_space_id, 'H5S_SELECT_SET', [frame_y, frame_x, 0, 0], [], [], [1, 1, n_pixels(2), n_pixels(1)]);

                        % Selected frame
                        frame = gather(app.core.data(pixels_start(1):pixels_end(1), ...
                            pixels_start(2):pixels_end(2), ...
                            frames_start(1)+frame_x*frames_dist, ...
                            frames_start(2)+frame_y*frames_dist));

                        % Pixel Binning
                        if pixels_dist > 1
                            frame = squeeze(sum(reshape(frame, [pixels_dist, n_pixels(1), pixels_dist, n_pixels(2)]), [1 3],'omitnan'));
                        end

                        H5D.write(dataset_id, 'H5ML_DEFAULT', memory_space_id, file_space_id, 'H5P_DEFAULT', frame);
                    end

                    if err == -1
                        break;
                    end
                end

                % Close created handles
                H5D.close(dataset_id);
                H5S.close(memory_space_id);
                H5S.close(file_space_id);
                H5T.close(type_id);
                H5P.close(property_list);
                H5F.close(file_id);

                % What is known about the dataset and the export (the Python version's /metadata);
                % an EMD file also gets py4DSTEM's calibration and the selected images
                if err ~= -1 && app.ExportDataType.Value == "emd"
                    meta = app.core.MainApp.export_metadata(pixels_dist, pixels_start, n_pixels, frames_dist, frames_start, n_frames);
                    images = app.core.MainApp.export_images(pixels_dist, pixels_start, n_pixels, frames_dist, frames_start, n_frames);
                    quant4d.emdFinish(app.core.tmp_variables.efile, app.core.MainApp.export_calibration(meta), n_frames, images, meta);
                elseif err ~= -1
                    app.core.MainApp.write_export_metadata(app.core.tmp_variables.efile, pixels_dist, pixels_start, n_pixels, frames_dist, frames_start, n_frames)
                end

            elseif app.ExportDataType.Value == "raw"
                file_id = fopen(app.core.tmp_variables.efile,"w");
                % One frame at a time
                for frame_y = 0 : n_frames(2)-1
                    for frame_x = 0 : n_frames(1)-1
                        % Break when Cancel pressed in the progress dialog
                        if ~isvalid(app.core.tmp_variables.progress_dialog) || app.core.tmp_variables.progress_dialog.Cancelled
                            err = -1;
                            break;
                        end

                        % Update processed Frame # for progress update
                        app.core.tmp_variables.frame_number(1) = frame_y*n_frames(1) + frame_x + 1;

                        % Selected frame
                        frame = gather(app.core.data(pixels_start(1):pixels_end(1), pixels_start(2):pixels_end(2), frames_start(1)+frame_x*frames_dist, frames_start(2)+frame_y*frames_dist));

                        % Pixel binning
                        if pixels_dist > 1
                            frame = squeeze(sum(reshape(frame, [pixels_dist, n_pixels(1), pixels_dist, n_pixels(2)]), [1 3],'omitnan'));
                        end

                        fwrite(file_id, frame, data_type, byte_order);
                    end
                    if err == -1
                        break;
                    end
                end

                fclose(file_id);
            end

            % Close progress window
            delete(app.core.tmp_variables.progress_dialog);

            % Make dataset 2D again
            app.core.data = reshape(app.core.data, prod(app.core.dataset_parameters.n_pixels), []);

            if err
                app.core.tmp_variables.progress_dialog = app.core.MainApp.progress_dialog("Deleting the canceled export file ...", "Export Canceled");

                % Delete created file, if export canceled
                delete(app.core.tmp_variables.efile);
                delete(app.core.tmp_variables.progress_dialog)
            else
                app.core.MainApp.notification_dialog("help", "Export to '"+app.core.tmp_variables.efile+"' finished!",'Export Finished!');
            end

            app.core.MainApp.enable_windows(true)
        end

        function [pixels_dist, pixels_start, n_pixels, pixels_end, frames_dist, frames_start, n_frames] = update_export_range(app, event)
            % Save images based on the user selections on the Save/Export UI
            %
            % Parameters:
            %    app (Quant4DExport)
            %    event (event.EventData)
            %
            % Returns:
            %    pixels_dist (int) : binning distance in diffraction space
            %    pixels_start ([int int]) : starting pixel index in diffraction space (default: 1, unless cropping)
            %    n_pixels ([int int]) : number of pixels to be exported in diffraction space
            %    pixels_end ([int int]) :final pixel index in diffraction space (default: n_pixels, unless cropping)
            %    frames_dist (int) : sub-sampling distance in real space
            %    frames_start ([int int]) : starting frame index in real space (default: 1, unless sub-sampling)
            %    n_frames ([int int]) : number of frames to be exported in real space

            % initialize parameters
            diffraction_event = event;
            real_event = event;

            % Update Diffraction and Real-space export ranges; use dummy event if source is not a range UI
            if ~contains(event.Source.Tag, "Diffraction")
                diffraction_event = struct("Source", app.DiffractionPartialExportPixelsDist, ...
                    "Value", app.DiffractionPartialExportPixelsDist.Value);
            end

            if ~contains(event.Source.Tag, "Real")
                real_event = struct("Source", app.RealPartialExportFramesDist, ...
                    "Value", app.RealPartialExportFramesDist.Value);
            end

            %notes, binning, xy_start, n_points, xy_end
            [diffraction_note, pixels_dist, pixels_start, n_pixels, pixels_end] = app.core.ImportApp.range_import_export(diffraction_event);
            [real_note, frames_dist, frames_start, n_frames,  ~] = app.core.ImportApp.range_import_export(real_event);

            % Add dimension suffix and Remove old suffix
            app.ExportFilename.Value = regexprep(app.ExportFilename.Value, '_\d*x\d*x\d*x\d*$', "");
            if app.ExportDimensionSuffix.Value
                app.ExportFilename.Value = sprintf('%s_%dx%dx%dx%d', app.ExportFilename.Value, n_pixels, n_frames);
            end

            % Export summary notes
            filenote = sprintf("Directory: '%s'\nFilename: '%s.%s'", app.SaveDirectoryPath.Value, app.ExportFilename.Value, app.core.MainApp.export_extension());

            if app.ExportDataType.Value == "h5"
                filenote = filenote + sprintf("\nDataset: '/data'");
            elseif app.ExportDataType.Value == "emd"
                % what the py4DSTEM file will hold, as the Python version's export notes
                meta = app.core.MainApp.export_metadata(pixels_dist, pixels_start, n_pixels, frames_dist, frames_start, n_frames);
                cal = app.core.MainApp.export_calibration(meta);
                [images, skipped] = app.core.MainApp.export_images(pixels_dist, pixels_start, n_pixels, frames_dist, frames_start, n_frames);
                filenote = filenote + sprintf("\npy4DSTEM DataCube: '/quant4d_root/datacube/data'");
                if isempty(cal.beam_xy)
                    filenote = filenote + sprintf("\npy4DSTEM calibration: none (transmitted beam not set)");
                else
                    filenote = filenote + sprintf("\npy4DSTEM calibration: beam (x, y) = (%.2f, %.2f) px, %g %s/px, semi-angle %g mrad", ...
                                                  cal.beam_xy, cal.q_pixel_size, cal.q_units, cal.probe_semiangle_mrad);
                end
                names = "none";
                if ~isempty(images)
                    names = strjoin([images.name], ", ");
                end
                filenote = filenote + sprintf("\nImages (selected on the Save Images tab): %s", names);
                if ~isempty(skipped)
                    filenote = filenote + sprintf("\nNot embedded (not computed yet, or not a scan or detector image): %s", strjoin(skipped, ", "));
                end
                filenote = filenote + sprintf("\nScan step: %g %s", cal.r_pixel_size, cal.r_units);
            end

            notes = diffraction_note + real_note ...
                + "\nData Type: " + app.core.dataset_parameters.data_type + " (was " + app.core.tmp_variables.prev_D.data_type + " in original file)" ...
                + "\nByte Order: " + app.core.sys_constants.endian_text.(app.ExportByteOrder.Value) + " (was " + app.core.sys_constants.endian_text.(app.core.tmp_variables.prev_D.byte_orer) + " in original file)" ...
                + "\nSystem Byte Order: " + app.core.sys_constants.endian_text.(app.core.sys_constants.system_endianness) ...
                + sprintf('\nEstimated file size: %.3f GiB', prod([n_pixels n_frames])*app.core.dataset_parameters.byte_size/1024^3) ...
                + sprintf('\nAvailable space: %.3f GiB', quant4d.freeSpace(app.SaveDirectoryPath.Value)/1024^3);

            app.ExportNotes.Value = filenote+sprintf("\n\n"+notes);
        end

        function update_prefix(app, event)
            % Update image name prefix on the Save/Export UI
            %
            % Parameters:
            %    app (Quant4DExport)
            %    event (event.EventData) 
            %
            % Returns:
            %    None

            if app.core.MainApp.is_static_event(event)
                % If not in any annular mode, disable the inner/outer radii prefix
                set([app.SavePrefixAngleInner; ...
                    app.SavePrefixAngleOuter], ...
                    "Enable", ismember(app.core.MainApp.Mode.Value,["Annular" "CoM" "DPC"]))

                if ~app.SavePrefixAngleInner.Enable
                    set([app.SavePrefixAngleInner app.SavePrefixAngleOuter], "Value",0);
                end

                % Include inner and outer annular radii
                ang = "";
                inner_radius = "";
                outer_radius = "";
                if app.SavePrefixAngleInner.Value
                    inner_radius = "" + round(app.core.MainApp.InnerAnnularRadiusSpinner.Value,2);
                end

                if app.SavePrefixAngleOuter.Value
                    outer_radius = ""+round(app.core.MainApp.OuterAnnularRadiusSpinner.Value,2);
                end

                if all([inner_radius outer_radius] ~= "")
                    ang = "-";
                end

                ang = inner_radius + ang + outer_radius;

                if ang ~= ""
                    ang = ang + app.core.SettingsApp.detector_coordinate_unit() + "_";
                end

                names = app.SaveImagePrefix.Value + ang + string(app.SaveImageList.ItemsData);
                if app.core.MainApp.Mode.Value == "DPC"
                    names = replace(names, "CoM", "DPC");
                end
                app.FileNames = reshape(names, 1, []);
                refresh_panel_letters(app)
            end
        end

        function save_images(app)
            % Save images based on the user selections on the Save/Export UI
            %
            % Parameters:
            %    app (Quant4DExport)
            %
            % Returns:
            %    None

            % Give the user a progress bar in case it takes some time to save
            app.core.tmp_variables.progress_dialog = app.core.MainApp.progress_dialog('Saving image(s) ...', "Image Saving");

            % Save as 32-bit unscaled, uncompressed Tiff images
            tagstruct = struct('PlanarConfiguration',Tiff.PlanarConfiguration.Chunky,'Compression',Tiff.Compression.None, ...
                'SampleFormat',Tiff.SampleFormat.IEEEFP,'Photometric',Tiff.Photometric.MinIsBlack,'BitsPerSample',32);

            % The analysis that made the images, written into each file (PNG text chunk "Quant4D",
            % TIFF ImageDescription), as in Python Quant4D
            state = state_text(app);
            description = {};
            if strlength(state) > 0
                tagstruct.ImageDescription = char(state);
                description = {'Description', char(state)};
            end

            % Any error must still close the progress dialog, which re-enables the windows
            try
                for id = reshape(string(app.SaveImageList.Value),1,[])
                    % char: the extensions below are joined with [ ]
                    imgfile = char(fullfile(app.SaveDirectoryPath.Value, ...
                        app.FileNames(string(app.SaveImageList.ItemsData) == id)));

                    if app.SaveImagePNG.Value
                        if app.SaveImageAnnotations.Value
                            % The axes with their overlays and colorbar, plus the overlays chosen
                            % in the Annotated export box, as PNG, SVG or PDF
                            save_annotated(app, id, [imgfile '.' char(app.AnnotFormat.Value)], ...
                                app.SaveImageDPI.Value, export_options(app));
                        else
                            meta = png_metadata(app, id, state);
                            imwrite(displayed_rgb(app, id), [imgfile '.png'], meta{:})
                        end
                    end

                    if app.SaveImageTIFF.Value
                        if id == "DiffractionMask" && app.core.MainApp.Mode.Value == "DPC"
                            % Save all mask segments into a TIFF stack; start a new file, as
                            % 'append' would add to the stack left by a previous save
                            if isfile([imgfile '.tif'])
                                delete([imgfile '.tif']);
                            end
                            for j = 1:app.core.MainApp.NRung.Value
                                for i = 1:app.core.MainApp.NSeg.Value
                                    im = uint8(reshape(app.core.masks.Seg(app.core.MainApp.NSeg.Value*(j-1)+i, :), app.core.dataset_parameters.n_pixels))';
                                    imwrite(im, [imgfile '.tif'], 'WriteMode','append', description{:});
                                end
                            end
                        elseif id == "DiffractionMask" && app.core.MainApp.Mode.Value == "CoM"
                            im = uint8(app.core.masks.annular)';
                            imwrite(im, [imgfile '.tif'], description{:});
                        else
                            % Other images (and "DiffractionMask" from `app.images.DiffractionMask` for other Detector Modes)
                            t = Tiff([imgfile '.tif'], "w");
                            im = app.core.images.(id)';
                            [tagstruct.ImageLength, tagstruct.ImageWidth] = size(im);
                            tagstruct.SamplesPerPixel = size(im,3);
                            t.setTag(tagstruct);
                            t.write(single(im));
                            t.close();
                        end
                    end
                end
            catch err
                delete(app.core.tmp_variables.progress_dialog);
                app.core.MainApp.notification_dialog("error", sprintf("Saving images failed:\n%s", err.message), "Image Saving");
                return
            end

            delete(app.core.tmp_variables.progress_dialog);
        end


        %% Annotated export: overlays, the analysis in the saved files, figure panels (as Python
        % Quant4D's callbacks/figure_export.py)
        function build_annotated_controls(app)
            % The Annotated export box (declared in Quant4DExport.xml) with the choices kept in the
            % Quant4D preferences: overlays, label template, format, panel columns
            pref = @(name, default) logical(getpref("Quant4D", "Export" + name, default));
            app.OverlayScaleBar.Value = pref("ScaleBar", true);
            app.OverlayWheel.Value = pref("Wheel", true);
            app.OverlayInset.Value = pref("Inset", false);
            app.OverlayLabel.Value = pref("Label", false);
            fmt = string(getpref("Quant4D", "ExportFormat", "png"));
            if ismember(fmt, string(app.AnnotFormat.ItemsData))
                app.AnnotFormat.Value = char(fmt);
            end
            app.OverlayTemplate.Value = string(getpref("Quant4D", "ExportTemplate", char(app.DefaultLabelTemplate)));
            app.OverlayTemplate.Placeholder = app.DefaultLabelTemplate;
            panel = last_panel(app);
            app.PanelColumns.Value = panel.columns;
            enable_annotated_controls(app);
        end

        function enable_annotated_controls(app)
            % The overlay choices apply to annotated PNG output only
            if isempty(app.OverlayScaleBar) || ~isvalid(app.OverlayScaleBar)
                return
            end
            on = app.SaveImagePNG.Value && app.SaveImageAnnotations.Value;
            set([app.OverlayScaleBar app.OverlayWheel app.OverlayInset app.OverlayLabel ...
                 app.OverlayTemplate app.AnnotFormat], "Enable", on)
        end

        function o = export_options(app)
            % The overlay choices of the Save window (see `save_annotated`)
            o = struct("scale_bar", app.OverlayScaleBar.Value, "wheel", app.OverlayWheel.Value, ...
                       "inset", app.OverlayInset.Value, "label", app.OverlayLabel.Value, ...
                       "template", string(app.OverlayTemplate.Value));
        end

        function f = label_fields(app, id)
            % The fields of a label template for image `id` (see quant4d.formatLabel)
            main = app.core.MainApp;
            f = struct("image", string(app.core.figures.(id).Name), "id", string(id), ...
                       "mode", string(main.Mode.Value), "date", string(datetime("today", "Format", "yyyy-MM-dd")));
            [per_pixel, units] = main.space_scale("Diffraction");
            if isempty(per_pixel)
                per_pixel = 1;
            end
            r = main.AnnularRadiusRange.Value * per_pixel;
            f.inner = string(num2str(r(1), "%g"));
            f.outer = string(num2str(r(2), "%g"));
            f.unit = string(units);
            d = app.core.dataset_parameters;
            if ~isempty(d)
                if isfield(d, "kV") && ~isempty(d.kV)
                    f.voltage = string(num2str(d.kV, "%g"));
                end
                if isfield(d, "scan_step") && ~isempty(d.scan_step)
                    f.scan_step = string(num2str(d.scan_step, "%g"));
                end
                if isfield(d, "scan_units") && ~isempty(d.scan_units)
                    f.scan_units = string(d.scan_units);
                end
                if isfield(d, "file_path") && ~isempty(d.file_path)
                    [~, name, ext] = fileparts(d.file_path);
                    f.file = string(name) + string(ext);
                end
            end
            f.mrad_per_px = string(num2str(main.mradPx.Value, "%g"));
        end

        function text = state_text(app)
            % The analysis state as JSON text, for an image's metadata ("" without a dataset)
            text = "";
            try
                if isempty(app.core.dataset_parameters) || isempty(app.core.data)
                    return
                end
                state = app.core.MainApp.capture_state(["calibration" "mode" "annular" "virtual" "roi" "display"]);
                text = quant4d.internal.asciiJson(quant4d.internal.stateJson("encode", state));
            catch
                text = "";
            end
        end

        function meta = png_metadata(app, id, state)
            % imwrite name-value pairs: Software, Title and the analysis in a "Quant4D" text chunk
            if nargin < 3
                state = state_text(app);
            end
            meta = {'Software', char("Quant4D " + app.core.MainApp.app_version()), ...
                    'Title', char(app.core.figures.(id).Name)};
            if strlength(state) > 0
                meta = [meta {'Quant4D', char(state)}];
            end
        end

        function rgb = displayed_rgb(app, id)
            % Image `id` as displayed: colormap, contrast and mask opacity applied, one pixel per
            % image pixel (rows = y)
            imgd = app.core.image_displays.(id);
            if size(imgd.CData, 3) == 3
                % already colour (CoM phase, colour wheel, masks): ind2rgb took it for indices and
                % failed, "Number of elements must not change" (feedback 2026-12-23)
                rgb = im2double(imgd.CData) .* imgd.AlphaData;
            else
                rgb = ind2rgb(round(255*imgd.CData)+1, app.core.image_axes.(id).Colormap) .* imgd.AlphaData;
            end
        end

        function path = save_annotated(app, id, path, dpi, options)
            % Save image window `id`'s axes with the overlays in `options` (see `export_options`)
            % to `path`; the format follows the extension (png, svg, pdf). PNGs carry the analysis.
            arguments
                app
                id (1,1) string
                path {mustBeTextScalar}
                dpi (1,1) double = 150
                options (1,1) struct = struct()
            end
            ax = app.core.image_axes.(id);
            cleanup = add_overlays(app, id, options); %#ok<NASGU>  removes them again on return
            [~, ~, ext] = fileparts(path);
            fmt = lower(erase(string(ext), "."));
            switch fmt
                case "svg"
                    % exportgraphics cannot write SVG in every release: print a copy of the axes
                    f = figure("Visible", "off", "Color", "w", "Colormap", ax.Colormap);
                    c = onCleanup(@() delete(f));
                    copy = copyobj(ax, f);
                    copy.Units = "normalized";
                    copy.Position = [0.05 0.05 0.9 0.9];
                    print(f, path, "-dsvg");
                case "pdf"
                    exportgraphics(ax, path, "ContentType", "vector");
                otherwise
                    % print() refuses figures that hold UI components (R2025a+): export the axes
                    exportgraphics(ax, path, "Resolution", dpi);
                    if fmt == "png"
                        meta = png_metadata(app, id);
                        imwrite(imread(path), path, meta{:});
                    end
            end
        end

        function cleanup = add_overlays(app, id, options)
            % Draw the chosen overlays on image window `id`; they go when `cleanup` is deleted
            o = struct("scale_bar", false, "wheel", false, "inset", false, "label", false, "template", "");
            for name = string(fieldnames(options))'
                o.(name) = options.(name);
            end
            main = app.core.MainApp;
            ax = app.core.image_axes.(id);
            added = gobjects(0);
            restore = [];
            space = string(ax.UserData.space);
            if o.scale_bar && ismember(space, ["Diffraction" "Real"])
                box = app.core.component(space + "ScaleBar");
                if ~box.Value
                    box.Value = true;
                    restore = box;
                end
                main.draw_scale_bar(id);
            end
            if o.wheel && ismember(id, app.PhaseImages)
                added(end+1) = quant4d.internal.cornerImage(ax, wheel_rgb(app, ax), [0.02 0.2]);
            end
            if o.inset && space == "Real" && id ~= "RealMask"
                rgb = mask_rgb(app, ax);
                if ~isempty(rgb)
                    added(end+1) = quant4d.internal.cornerImage(ax, rgb, [0.78 0.98]);
                end
            end
            if o.label && strlength(o.template) > 0
                label = quant4d.formatLabel(o.template, label_fields(app, id));
                added(end+1) = text(ax, 0.02, 0.98, label, "Units", "normalized", "Color", "w", ...
                    "FontWeight", "bold", "FontSize", 10, "BackgroundColor", "k", "Margin", 2, ...
                    "HorizontalAlignment", "left", "VerticalAlignment", "top", "Interpreter", "none", ...
                    "Tag", "ExportOverlay");
            end
            cleanup = onCleanup(@() quant4d.internal.removeOverlays(main, id, added, restore));
        end

        function rgb = wheel_rgb(app, ax)
            % The colour wheel as displayed, turned to `ax`'s axis directions
            rgb = [];
            if isfield(app.core.image_displays, "ColorWheel") && isvalid(app.core.image_displays.ColorWheel) ...
                    && ~isempty(app.core.image_displays.ColorWheel.CData)
                rgb = displayed_rgb(app, "ColorWheel");
                rgb = quant4d.internal.matchDirections(rgb, app.core.image_axes.ColorWheel, ax);
            end
            if isempty(rgb)
                [x, y] = meshgrid(-127:128);
                a = mod(atan2(y, x), 2*pi) / (2*pi);
                rgb = ind2rgb(round(255*a)+1, hsv(256)) .* (x.^2 + y.^2 < 128^2);
            end
        end

        function rgb = mask_rgb(app, ax)
            % The diffraction mask, grey, turned to `ax`'s axis directions ([] if none)
            rgb = [];
            if ~isfield(app.core.images, "DiffractionMask") || isempty(app.core.images.DiffractionMask)
                return
            end
            m = double(app.core.images.DiffractionMask).';
            if ~any(isfinite(m(:)))
                return
            end
            lo = min(m(:));
            hi = max(m(:));
            g = zeros(size(m));
            if hi > lo
                g = (m - lo) / (hi - lo);
            end
            rgb = repmat(fillmissing(g, "constant", 0), 1, 1, 3);
            rgb = quant4d.internal.matchDirections(rgb, app.core.image_axes.Diffraction, ax);
        end

        function path = save_panel(app, path, spec)
            % Save figure panel `spec` (see quant4d.panelSpec) to `path` (png, tif, pdf, svg) and
            % remember it as the last panel
            spec = quant4d.panelSpec(spec);
            f = build_panel(app, spec);
            c = onCleanup(@() delete(f));
            [~, ~, ext] = fileparts(path);
            fmt = lower(erase(string(ext), "."));
            switch fmt
                case "svg"
                    print(f, path, "-dsvg");
                case "pdf"
                    exportgraphics(f, path, "ContentType", "vector");
                otherwise
                    exportgraphics(f, path, "Resolution", spec.dpi);
                    if fmt == "png"
                        meta = {'Software', char("Quant4D " + app.core.MainApp.app_version()), ...
                                'Quant4DPanel', char(quant4d.internal.asciiJson(jsonencode(quant4d.internal.panelJson(spec))))};
                        state = state_text(app);
                        if strlength(state) > 0
                            meta = [meta {'Quant4D', char(state)}];
                        end
                        imwrite(imread(path), path, meta{:});
                    end
            end
            setpref("Quant4D", "ExportPanel", char(jsonencode(quant4d.internal.panelJson(spec))));
        end

        function f = build_panel(app, spec)
            % The (invisible) figure of panel `spec`: one image per tile, as displayed
            spec = quant4d.panelSpec(spec);
            ids = spec.ids(arrayfun(@(i) isfield(app.core.image_displays, i) && isfield(app.core.images, i) ...
                                         && ~isempty(app.core.images.(i)), spec.ids));
            if isempty(ids)
                error("Quant4D:panel", "None of the panel's images has been computed");
            end
            cols = min(spec.columns, numel(ids));
            rows = ceil(numel(ids) / cols);
            f = figure("Visible", "off", "Color", "w", "Units", "pixels", ...
                       "Position", [100 100 300*cols 300*rows + 30*spec.titles]);
            tl = tiledlayout(f, rows, cols, "TileSpacing", "compact", "Padding", "compact");
            main = app.core.MainApp;
            scales = strings(1, numel(ids));
            for k = 1:numel(ids)
                space = string(app.core.image_axes.(ids(k)).UserData.space);
                if ismember(space, ["Diffraction" "Real"])
                    [p, u] = main.space_scale(space);
                    if ~isempty(p)
                        scales(k) = string(num2str(p, "%.12g")) + " " + string(u);
                    end
                end
            end
            shared = all(scales == scales(1)) && strlength(scales(1)) > 0;
            for k = 1:numel(ids)
                id = ids(k);
                src = app.core.image_axes.(id);
                img = app.core.image_displays.(id);
                ax = nexttile(tl);
                image(ax, "XData", img.XData, "YData", img.YData, "CData", displayed_rgb(app, id));
                set(ax, "XLim", src.XLim, "YLim", src.YLim, "XDir", src.XDir, "YDir", src.YDir, ...
                        "View", src.View, "DataAspectRatio", [1 1 1], "Visible", "off");
                if spec.titles
                    title(ax, app.core.figures.(id).Name, "Visible", "on", "FontSize", 9, "Interpreter", "none");
                end
                if spec.labels
                    text(ax, 0.03, 0.97, char('a' + k - 1), "Units", "normalized", "Color", "w", ...
                         "FontWeight", "bold", "FontSize", 12, "BackgroundColor", "k", "Margin", 1, ...
                         "HorizontalAlignment", "left", "VerticalAlignment", "top");
                end
                if strlength(scales(k)) > 0 && (~shared || k == numel(ids))
                    [p, u] = main.space_scale(string(src.UserData.space));
                    px = getpixelposition(ax);
                    g = quant4d.scaleBarGeometry(ax.XLim, ax.YLim, ax.XDir, ax.YDir, ax.View(1), px(3:4), p, u);
                    if ~isempty(g)
                        rectangle(ax, "Position", g.rect, "FaceColor", "w", "EdgeColor", "k", "Tag", "ScaleBar");
                        text(ax, g.text(1), g.text(2), g.label, "Color", "w", "FontWeight", "bold", ...
                             "FontSize", 9, "HorizontalAlignment", "center", "VerticalAlignment", "bottom", ...
                             "BackgroundColor", "k", "Margin", 1, "Tag", "ScaleBarText");
                    end
                end
            end
        end

        function spec = last_panel(~)
            % The last panel saved (quant4d.panelSpec defaults before the first)
            spec = struct();
            try
                spec = jsondecode(char(getpref("Quant4D", "ExportPanel", "{}")));
            catch
            end
            spec = quant4d.panelSpec(spec);
        end

        function follow_panel_order(app)
            % The selected images in the order they were clicked (as the Python version): ones
            % still selected keep their place, newly selected ones go to the end
            selected = reshape(string(app.SaveImageList.Value), 1, []);
            order = app.PanelOrder(ismember(app.PanelOrder, selected));
            app.PanelOrder = [order selected(~ismember(selected, order))];
            refresh_panel_letters(app)
        end

        function refresh_panel_letters(app)
            % Each selected image's label ends with its letter in the panel: "Real  (a)"
            ids = reshape(string(app.SaveImageList.ItemsData), 1, []);
            labels = app.FileNames;
            if numel(labels) ~= numel(ids)
                labels = ids;
            end
            app.PanelOrder = app.PanelOrder(ismember(app.PanelOrder, ids));
            for k = 1:numel(app.PanelOrder)
                i = find(ids == app.PanelOrder(k), 1);
                labels(i) = labels(i) + "  (" + quant4d.internal.panelLetter(k) + ")";
            end
            if ~isequal(string(app.SaveImageList.Items), labels)
                app.SaveImageList.Items = cellstr(labels);
            end
        end

        function panel_dialog(app)
            % Save Figure Panel: the images selected in the list, in the order they were clicked
            % (each shows its letter in the list), to a file the user picks
            follow_panel_order(app)
            ids = app.PanelOrder;
            if isempty(ids)
                app.core.MainApp.notification_dialog("warn", "Select the images for the panel in the list.", "Nothing Selected");
                return
            end
            spec = last_panel(app);
            spec.ids = reshape(ids, 1, []);
            spec.columns = app.PanelColumns.Value;
            spec.dpi = app.SaveImageDPI.Value;
            % start in the format chosen for annotated images, listed first (uiputfile selects the
            % first filter: PDF or SVG chosen still started as PNG, feedback 2026-12-23)
            fmt = string(app.AnnotFormat.Value);
            filters = {'*.png', 'PNG'; '*.pdf', 'PDF'; '*.svg', 'SVG'; '*.tif', 'TIFF'};
            first = find(strcmp(filters(:, 1), char("*." + fmt)), 1);
            if isempty(first)
                first = 1;
                fmt = "png";
            end
            filters = filters([first, setdiff(1:size(filters, 1), first)], :);
            start = fullfile(app.SaveDirectoryPath.Value, app.SaveImagePrefix.Value + "panel." + fmt);
            [file, folder] = uiputfile(filters, "Save Figure Panel", char(start));
            app.core.MainApp.raise_windows(app.core.figures.Save);
            if isequal(file, 0)
                return
            end
            try
                save_panel(app, fullfile(folder, file), spec);
            catch err
                app.core.MainApp.notification_dialog("warn", sprintf("The panel could not be saved:\n%s", err.message), "Save Figure Panel");
                return
            end
            app.core.MainApp.notification_dialog("none", "Saved " + string(file), "Figure Panel Saved");
        end
    end


    % Callbacks that handle component events
    methods

        % Code that executes after component creation
        function startup_function(app, core)
            % Register this app with the shared core and prepare its window
            %
            % Parameters:
            %    app (Quant4DExport)
            %    core (quant4d.Session) : shared state of the Quant4D apps
            %
            % Returns:
            %    None

            arguments
                app
                core (1,1) quant4d.Session
            end

            app.core = core;
            core.ExportApp = app;
            app.Save_Fig.Visible = "off";

            % make sure slider ticks are off
            set(findobj(app.Save_Fig,'Type','uirangeslider','-or','Type','uislider'),'MinorTicks',[])
            set(findobj(app.Save_Fig,'Type','uirangeslider','-or','Type','uislider'),'MajorTicks',[])

            quant4d.fixIconPaths(app, fileparts(mfilename('fullpath')), "Quant4DExport.xml")
            app.EnabledListener = addlistener(core, "EnabledChanged", @(~,~) enabled_changed(app));
            build_annotated_controls(app);
        end

        % Close request function: Save_Fig
        function close_request(app, event)
            % Parameters:
            %    app (Quant4DExport)
            %
            % Returns:
            %    None

            export_callbacks(app, struct("Source", app.SaveCloseButton, "EventName", 'ButtonPushed'));
        end

        % Callback function: AnnotFormat, OverlayInset, OverlayLabel, 
        % ...and 5 other components
        function annotated_export_callbacks(app, event)
            % The Annotated export box: choices are remembered; Save Figure Panel asks for a file
            source = event.Source;
            switch source
                case app.SavePanelButton
                    panel_dialog(app);
                case app.OverlayScaleBar
                    setpref("Quant4D", "ExportScaleBar", source.Value);
                case app.OverlayWheel
                    setpref("Quant4D", "ExportWheel", source.Value);
                case app.OverlayInset
                    setpref("Quant4D", "ExportInset", source.Value);
                case app.OverlayLabel
                    setpref("Quant4D", "ExportLabel", source.Value);
                case app.OverlayTemplate
                    setpref("Quant4D", "ExportTemplate", char(source.Value));
                case app.AnnotFormat
                    setpref("Quant4D", "ExportFormat", char(source.Value));
            end
        end

        % Callback function: SaveDirectoryButton, SaveDirectoryPath, 
        % ...and 10 other components
        function save_callbacks(app, event)
            % Function called when the user interacts with the Save/Export UI
            % 
            % Parameters:
            %    app (Quant4DExport)
            %    event (event.EventData)
            %
            % Returns:
            %    None

            debug_time = tic;
            
            % Try to update image name prefix
            update_prefix(app, event)

            switch event.Source
                case app.core.MainApp.ShowSaveWindow
                    figure(app.core.figures.Save)
                    % Trigger tab change callbacks defined in `@app.export_callbacks()`
                    app.core.MainApp.mock_UI_callbacks(app.SaveTabGroup);
                
                case app.SaveDirectoryButton
                    directory = uigetdir(app.SaveDirectoryPath.Value, 'Select Directory to Save Images');
                    app.core.MainApp.raise_windows(app.core.figures.Save);
                    if directory
                        app.SaveDirectoryPath.Value = quant4d.internal.cleanPath(directory);
                    end

                case app.SaveDirectoryPath
                    app.SaveDirectoryPath.Value = quant4d.internal.cleanPath(app.SaveDirectoryPath.Value);
                
                case {app.SaveImagePrefix app.SavePrefixAngleInner app.SavePrefixAngleOuter}
                
                case app.SaveImageList % Save image list selection change
                    % If user selects all of the images in the list, tick the "Save All" checkbox
                    app.SaveImageSelectAll.Value = numel(app.SaveImageList.Value) == numel(app.SaveImageList.Items);
                    follow_panel_order(app)

                    % ... and it is what an EMD export embeds
                    if app.ExportDataType.Value == "emd"
                        update_export_range(app, event);
                    end
                
                case {app.core.MainApp.AutoSaveImage app.SaveExport} % Save images/Auto-save images or Export data
                    if app.SaveDirectoryPath.Value == "" || isempty(app.SaveDirectoryPath.Value)
                        app.core.MainApp.notification_dialog("warn",sprintf("Please specify the directory!"),'Directory Missing');
                    else
                        % Create directory if not exists
                        [success, error_message] = mkdir(app.SaveDirectoryPath.Value);
                        if ~success
                            app.core.MainApp.notification_dialog("warn",sprintf("Failed to create directory!\n\n"+error_message),'Directory Error');
                        else
                            % Save images if called from `app.AutoSaveImage` or currently the `app.SaveImagesTab` is selected
                            if app.SaveTabGroup.SelectedTab == app.SaveImagesTab || event.Source == app.core.MainApp.AutoSaveImage
                                % Save images
                                save_images(app);
                            else
                                % Export data
                                export_callbacks(app, event)
                            end
                        end
                    end
                
                case app.SaveImageSelectAll % Select all/none
                    if event.Value
                        app.SaveImageList.Value = app.SaveImageList.ItemsData;
                    else
                        app.SaveImageList.Value = {};
                    end
                    follow_panel_order(app)
                
                case {app.SaveImagePNG app.SaveImageAnnotations}
                    % Enable/Disable PNG options
                    app.SaveImageAnnotations.Enable = app.SaveImagePNG.Value;
                    set([app.SaveImageDPI app.SaveImgAnnotDPILabel], ...
                        "Enable", ...
                        app.SaveImageAnnotations.Value && app.SaveImagePNG.Value)
                    enable_annotated_controls(app);
            end

            app.core.MainApp.debug_toc(event, "", debug_time)
        end

        % Callback function: DiffractionPartialExportPixelsDist, 
        % ...and 17 other components
        function export_callbacks(app, event)
            % Function called when the user interacts with the Save/Export UI
            % 
            % Parameters:
            %    app (Quant4DExport)
            %    event (event.EventData)
            %
            % Returns:
            %    None

            debug_time = tic;

            switch event.Source
                case app.SaveCloseButton % Close button on Save/Export Window
                     % Try to remove Export ROIs
                    delete(findobj(app.core.ui_groups.image_axes,'-regexp', "Tag",'Export .* ROI'))
                    
                    % hide save window
                    app.core.figures.Save.Visible = "off";

                case {app.SaveTabGroup, app.ExportPartialPixels, app.ExportPartialFrames} % Tab change or enable/disable partial export
                    % Try to delete old ROIs
                    delete(findobj(app.core.ui_groups.image_axes,'-regexp', "Tag",'Export .* ROI'))

                    % Try to update export range
                    if ~isempty(app.core.dataset_parameters)
                        update_export_range(app, event);
                    end
                    
                    % (not while the Export Dataset tab is greyed out, in Import/Preview mode)
                    if app.SaveTabGroup.SelectedTab == app.ExportDatasetTab && app.core.figures.Save.Visible && ...
                       ~isappdata(app.ExportDatasetTab, "Quant4D_disabled_controls")
                        % To start Export Data Mode
                        app.SaveExport.Text = "Export Dataset";

                        % Draw ROIs & add listening functions for live updates on all Real and Diffraction space images
                        for id = app.core.ui_groups.image_id(app.core.ui_groups.image_space ~= "ColorWheel" & app.core.ui_groups.image_type ~= "Mask")'
                            app.core.annotations.Export.(id) = drawrectangle(app.core.image_axes.(id), ...
                                                                        "Position", [1 1 0 0], ...
                                                                        "Color", "y", ...
                                                                        "Deletable", 0, ...
                                                                        'FaceAlpha', 0, ...
                                                                        'FaceSelectable', 0);
                            app.core.annotations.Export.(id).Tag = "Export " + app.core.image_axes.(id).UserData.space + " ROI";
                            
                            % add listeners for ROI annotation movement
                            app.core.annotations.Export.(id).UserData.Move = addlistener(app.core.annotations.Export.(id), "MovingROI", @(varargin) app.core.MainApp.move_export_annotation(varargin{:}));
                            addlistener(app.core.annotations.Export.(id), "ROIMoved", @(varargin) app.core.MainApp.move_export_annotation(varargin{:}));
                        end

                        % Force ROIs to update
                        export_callbacks(app, struct("Source", app.DiffractionPartialExportXStart, ...
                                                     "EventName", "ValueChanged", ...
                                                     "Value", app.DiffractionPartialExportXStart.Value))

                        export_callbacks(app, struct("Source", app.RealPartialExportXStart, ...
                                                     "EventName", "ValueChanged", ...
                                                     "Value", app.RealPartialExportXStart.Value))
                        
                        % Show/Hide ROIs and enable/disable UIs if (not) selecting whole ranges
                        set(findobj(app.core.ui_groups.diffraction_axes, "Tag",'Export Diffraction ROI'), "Visible", app.ExportPartialPixels.Value)
                        set(findobj(app.core.ui_groups.real_axes, "Tag",'Export Real ROI'), "Visible", app.ExportPartialFrames.Value)
                        set(app.RealPartialExportGrid.Children, "Enable", app.ExportPartialFrames.Value)
                        set(app.DiffractionPartialExportGrid.Children, "Enable", app.ExportPartialPixels.Value)


                    else % For "Save Images"
                        app.SaveExport.Text = "Save Images";
                    end

                case {app.ExportDimensionSuffix app.ExportDataType app.ExportByteOrder}
                    update_export_range(app, event);
                
                case app.SaveExport % Export Button
                    try
                        export_data(app, event);
                    catch ME
                        % delete the progress dialog and export file
                        try delete(app.core.tmp_variables.progress_dialog); catch; end
                        try delete(app.core.tmp_variables.efile); catch; end
                        
                        % Reshape dataset to 2D
                        try app.core.data = reshape(app.core.data, prod(app.core.dataset_parameters.n_pixels), []);  catch; end
                        app.core.MainApp.enable_windows(true)

                        % pass along error message
                        rethrow(ME)
                    end
                
                case {app.DiffractionPartialExportXStart,...
                      app.DiffractionPartialExportYStart,...
                      app.DiffractionPartialExportX,...
                      app.DiffractionPartialExportY}

                    if ismember(event.Source, [app.DiffractionPartialExportXStart, app.DiffractionPartialExportYStart])
                        % limit the number of export frames based on number
                        % of total frames and starting frame number
                        app.DiffractionPartialExportX.Value = clip(app.DiffractionPartialExportX.Value, 1, app.core.dataset_parameters.n_pixels(1) - app.DiffractionPartialExportXStart.Value + 1);
                        app.DiffractionPartialExportY.Value = clip(app.DiffractionPartialExportY.Value, 1, app.core.dataset_parameters.n_pixels(2) - app.DiffractionPartialExportYStart.Value + 1);
                    elseif app.DiffractionPartialExportX.Value + app.DiffractionPartialExportXStart.Value > app.core.dataset_parameters.n_pixels(1) + 1
                        app.DiffractionPartialExportXStart.Value = app.core.dataset_parameters.n_pixels(1) - app.DiffractionPartialExportX.Value + 1;
                    elseif app.DiffractionPartialExportY.Value + app.DiffractionPartialExportYStart.Value > app.core.dataset_parameters.n_pixels(2) + 1
                        app.DiffractionPartialExportYStart.Value = app.core.dataset_parameters.n_pixels(2) - app.DiffractionPartialExportY.Value + 1;
                    end

                    pos = [app.DiffractionPartialExportXStart.Value,...
                           app.DiffractionPartialExportYStart.Value,...
                           app.DiffractionPartialExportX.Value * app.DiffractionPartialExportPixelsDist.Value,...
                           app.DiffractionPartialExportY.Value * app.DiffractionPartialExportPixelsDist.Value];

                    app.core.annotations.Export.Diffraction.Position  = pos;

                
                case {app.RealPartialExportXStart,...
                      app.RealPartialExportYStart,...
                      app.RealPartialExportX,...
                      app.RealPartialExportY}
                    
                    if ismember(event.Source, [app.RealPartialExportXStart, app.RealPartialExportYStart])
                        % limit the number of export frames based on number
                        % of total frames and starting frame number
                        app.RealPartialExportX.Value = clip(app.RealPartialExportX.Value, 1, app.core.dataset_parameters.n_frames(1) - app.RealPartialExportXStart.Value + 1);
                        app.RealPartialExportY.Value = clip(app.RealPartialExportY.Value, 1, app.core.dataset_parameters.n_frames(2) - app.RealPartialExportYStart.Value + 1);
                    elseif app.RealPartialExportX.Value + app.RealPartialExportXStart.Value > app.core.dataset_parameters.n_frames(1)
                        app.RealPartialExportXStart.Value = app.core.dataset_parameters.n_frames(1) - app.RealPartialExportX.Value + 1;
                    elseif app.RealPartialExportY.Value + app.RealPartialExportYStart.Value > app.core.dataset_parameters.n_frames(2)
                        app.RealPartialExportYStart.Value = app.core.dataset_parameters.n_frames(2) - app.RealPartialExportY.Value + 1;
                    end

                    pos = [app.RealPartialExportXStart.Value,...
                           app.RealPartialExportYStart.Value,...
                           app.RealPartialExportX.Value * app.RealPartialExportFramesDist.Value,...
                           app.RealPartialExportY.Value * app.RealPartialExportFramesDist.Value];

                    app.core.annotations.Export.Real.Position  = pos;
                    
                case {app.RealPartialExportFramesDist, ...
                      app.DiffractionPartialExportPixelsDist}

                    % Try to update export range
                    if ~isempty(app.core.dataset_parameters)
                        update_export_range(app, event);
                    end

                otherwise % An export ROI dragged on one of the image windows
                    roi = event.Source;
                    if contains(roi.Tag, "Real")
                        space = "Real";
                        dist = app.RealPartialExportFramesDist.Value;
                        n_max = app.core.dataset_parameters.n_frames;
                        same_space_axes = app.core.ui_groups.real_axes;
                    else % diffraction-sized windows (Diffraction, Preview)
                        space = "Diffraction";
                        dist = app.DiffractionPartialExportPixelsDist.Value;
                        n_max = app.core.dataset_parameters.n_pixels;
                        same_space_axes = app.core.ui_groups.diffraction_axes;
                    end

                    pos = round(roi.Position);
                    pos(3:4) = round(pos(3:4) / dist);
                    pos = clip(pos,1,repmat(n_max,1,2));
                    app.(space+"PartialExportXStart").Value = pos(1);
                    app.(space+"PartialExportYStart").Value = pos(2);
                    app.(space+"PartialExportX").Value = pos(3);
                    app.(space+"PartialExportY").Value = pos(4);

                    % The same rectangle on every other window of this space, while dragging
                    others = findobj(same_space_axes, "Tag", roi.Tag);
                    set(others(others ~= roi), "Position", roi.Position)

                    % Drag finished: snap the rectangles to the export grid and update the details
                    if isprop(event, "EventName") && event.EventName == "ROIMoved"
                        update_export_range(app, struct("Source", app.(space+"PartialExportXStart"), ...
                                                        "EventName", "ValueChanged", ...
                                                        "Value", pos(1)));
                    end

            end

            app.core.MainApp.debug_toc(event, "", debug_time)
        end
    end

    % App creation
    methods (Access = public)

        % Construct app
        function app = Quant4DExport(varargin)
            app = app@matlab.apps.App(varargin{:});

            if nargout == 0
                clear app
            end
        end
    end
end
