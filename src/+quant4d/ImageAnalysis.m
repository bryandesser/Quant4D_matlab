classdef ImageAnalysis < handle
    % Own one analysis ROI and one live results window on a source image.
    properties (SetAccess = private)
        Mode
        ROI
        Figure
    end

    properties (Access = private)
        Source
        SourceImage
        ReadScale
        ReadMetadata
        ReadVoltage
        ReadFFTScale = []          % FFT: @() [pixel size, units], [] size when not calibrated
        OpenCalibration = []       % FFT: opens where the calibration is set
        FullLimits = []            % the whole plot's limits [x x y y], to keep a zoom when redrawn
        ZoomXOnly = false          % the line profile: the wheel zooms along the line only
        ScaleDrag = []             % Ctrl+drag scaling the axes: the press and the limits then
        SourceShape
        Listeners = event.listener.empty
        Plot
        Axes
        Controls
        Spectrum
        Result
        LastUpdate = []
        Closing = false
        Adjusting = false
        DisplaySamples
        ProfileBand
        ProfileArrow
    end

    methods
        function tool = ImageAnalysis(ax, mode, image, readScale, readMetadata, readVoltage, options)
            % mode: "Line Profile", "FFT of Region", "Measure" or "Region Statistics"
            arguments
                ax
                mode (1,1) string
                image
                readScale
                readMetadata
                readVoltage = @() []
                options.ReadFFTScale = []
                options.OpenCalibration = []
            end
            tool.Mode = mode;
            tool.ReadVoltage = readVoltage;
            tool.ReadFFTScale = options.ReadFFTScale;
            tool.OpenCalibration = options.OpenCalibration;
            tool.Source = ancestor(ax, "figure");
            tool.ReadScale = readScale;
            tool.ReadMetadata = readMetadata;
            tool.SourceImage = image;
            tool.SourceShape = size(image);
            try
                tool.buildWindow()
                tool.createROI(ax)
                tool.Listeners(end+1) = addlistener(tool.ROI, "MovingROI", @(~,event) tool.roiMoved(event, false));
                tool.Listeners(end+1) = addlistener(tool.ROI, "ROIMoved", @(~,event) tool.roiMoved(event, true));
                tool.Listeners(end+1) = addlistener(tool.ROI, "DeletingROI", @(~,~) tool.roiDeleted());
                tool.Listeners(end+1) = addlistener(tool.Source, "ObjectBeingDestroyed", @(~,~) delete(tool));
                tool.update(true)
                tool.Figure.Visible = "on";
            catch exception
                delete(tool)
                rethrow(exception)
            end
        end

        function refresh(tool, image, force)
            if isempty(image) || ~isequal(size(image), tool.SourceShape)
                delete(tool)
            elseif force || ~isequaln(image, tool.SourceImage)
                tool.SourceImage = image;
                tool.update(true)
            end
        end

        function handled = windowKey(tool, event)
            % Keys that work wherever the focus is in the window (feedback 2026-12-23): Delete
            % closes it and removes its line or rectangle from the image, Home shows the whole
            % plot. Not while a number is being edited: there they belong to its text.
            handled = false;
            if ~isvalid(tool) || tool.Closing || ~isempty(event.Modifier) || ...
                    isa(tool.Figure.CurrentObject, "matlab.ui.control.Spinner")
                return
            end
            switch string(event.Key)
                case "delete"
                    delete(tool)
                    handled = true;
                case "home"
                    if ~tool.isMeasure()
                        tool.resetView()
                        handled = true;
                    end
            end
        end

        function resetView(tool)
            % The whole profile or FFT (Home, a double-click, the toolbar's restore button)
            if ~isempty(tool.FullLimits)
                tool.Axes.XLim = tool.FullLimits(1:2);
                tool.Axes.YLim = tool.FullLimits(3:4);
            end
        end

        function zoomAt(tool, centre, steps)
            % Zoom in by `steps` wheel steps (negative: out) about `centre` [x y] of the plot
            if isempty(tool.FullLimits)
                return
            end
            factor = 1.25^steps;
            tool.Axes.XLim = quant4d.internal.zoomLimits(tool.Axes.XLim, tool.FullLimits(1:2), centre(1), factor);
            if ~tool.ZoomXOnly
                tool.Axes.YLim = quant4d.internal.zoomLimits(tool.Axes.YLim, tool.FullLimits(3:4), centre(2), factor);
            end
        end

        function handled = key(tool, event)
            handled = false;
            if ~isvalid(tool)              % the window's own key function has just closed it
                return
            end
            handled = true;
            if strcmp(event.Key, "escape")
                delete(tool)
            elseif tool.Mode == "Line Profile" && ...
                    (isempty(event.Modifier) || all(ismember(string(event.Modifier), "shift")))
                switch string(event.Character)
                    case {"+", "="}
                        tool.Controls.Width.Value = min(tool.Controls.Width.Value + 1, tool.Controls.Width.Limits(2));
                        tool.update(true)
                    case {"-", "_"}
                        tool.Controls.Width.Value = max(1, tool.Controls.Width.Value - 1);
                        tool.update(true)
                    otherwise
                        handled = false;
                end
            else
                handled = false;
            end
        end

        function r = result(tool)
            % The last result: the profile, the FFT, or the measurement / statistics and their rows
            r = tool.Result;
        end

        function text = tableText(tool, sep)
            % Measure / Region Statistics: the table as text, one "quantity<sep>value" per line
            rows = tool.Result.rows;
            text = strjoin(rows(:,1) + sep + rows(:,2), newline) + newline;
        end

        function copyTable(tool)
            clipboard("copy", char(tool.tableText(sprintf('\t'))))
        end

        function exportTable(tool, path)
            if nargin < 2
                [file, folder] = uiputfile('*.csv', "Save " + tool.Mode);
                if isequal(file, 0) || ~isvalid(tool)
                    return
                end
                path = fullfile(folder, file);
            end
            fid = fopen(path, "w", "n", "UTF-8");
            if fid < 0
                uialert(tool.Figure, "Cannot write " + path, "Export failed")
                return
            end
            closer = onCleanup(@() fclose(fid));
            fprintf(fid, '# Quant4D %s of %s\n', lower(tool.Mode), tool.Source.Name);
            fprintf(fid, '%s', tool.tableText(","));
        end

        function delete(tool)
            if tool.Closing
                return
            end
            tool.Closing = true;
            delete(tool.Listeners(isvalid(tool.Listeners)))
            if ~isempty(tool.ROI) && isvalid(tool.ROI)
                delete(tool.ROI)
            end
            if isgraphics(tool.ProfileBand)
                delete(tool.ProfileBand)
            end
            if isgraphics(tool.ProfileArrow)
                delete(tool.ProfileArrow)
            end
            if ~isempty(tool.Figure) && isvalid(tool.Figure)
                delete(tool.Figure)
            end
        end
    end

    methods (Access = private)
        function roiDeleted(tool)
            tool.ROI = [];
            delete(tool)
        end

        function buildWindow(tool)
            tool.Figure = uifigure(Name=tool.Mode + " — " + tool.Source.Name, ...
                Position=[120 120 680 440], Visible="off", ...
                CloseRequestFcn=@(~,~) delete(tool), DeleteFcn=@(~,~) delete(tool), ...
                KeyPressFcn=@(~,event) tool.key(event));
            view = uigridlayout(tool.Figure, [3 1]);
            view.RowHeight = {'1x', 26, 25};
            if tool.isMeasure()
                % a table of quantities (Measure, Region Statistics)
                tool.Figure.Position(3:4) = [380 330];
                tool.Plot = uitable(view, ColumnName={'Quantity', 'Value'}, RowName={}, ...
                    ColumnWidth={'1x', 150}, Tag="MeasureTable");
                bar = uigridlayout(view, [1 3], Padding=[0 0 0 0], ColumnWidth={'1x' 70 80});
                uilabel(bar, Text="");
                uibutton(bar, Text="Copy", ButtonPushedFcn=@(~,~) tool.copyTable(), ...
                    Tooltip="Copy the table to the clipboard (tab-separated)");
                uibutton(bar, Text="CSV…", ButtonPushedFcn=@(~,~) tool.exportTable());
                tool.Controls.Info = uilabel(view, Text="");
                return
            end
            tool.Axes = uiaxes(view);
            if tool.Mode == "Line Profile"
                bar = uigridlayout(view, [1 6], Padding=[0 0 0 0], ...
                    ColumnWidth={50 66 124 70 70 '1x'});
                uilabel(bar, Text="Width");
                tool.Controls.Width = uispinner(bar, Limits=[1 1000000], ...
                    RoundFractionalValues="on", Value=1, ValueChangedFcn=@(~,~) tool.update(true), ...
                    Tooltip="Pixels averaged across the line.  + / - change it too (Ctrl+ / Ctrl- zoom).");
                tool.Controls.Units = uicheckbox(bar, Text="Calibrated units", Value=true, ...
                    ValueChangedFcn=@(~,~) tool.update(true), ...
                    Tooltip="Distance in the calibrated units (off: pixels)");
                uibutton(bar, Text="Copy", ButtonPushedFcn=@(~,~) tool.copyProfile(), ...
                    Tooltip="Copy the profile to the clipboard (tab-separated)");
                uibutton(bar, Text="Export…", ButtonPushedFcn=@(~,~) tool.export());
                tool.Plot = plot(tool.Axes, NaN, NaN, LineWidth=1.2);
                ylabel(tool.Axes, "Intensity")
                grid(tool.Axes, "on")
                tool.enableZoom(true)   % along the line only: the y limits stay (feedback 2026-12-23)
            else
                view.RowHeight = {'1x', 55, 25};
                bar = uigridlayout(view, [2 7], Padding=[0 0 0 0], ...
                    RowHeight={24 24}, RowSpacing=5, ColumnWidth={102 73 105 74 66 73 '1x'});
                tool.Controls.Mode = uidropdown(bar, Items=["Magnitude", "Phase"], ...
                    ValueChangedFcn=@(~,~) tool.renderFFT());
                tool.Controls.Hann = uicheckbox(bar, Text="Hann", Value=true, ...
                    ValueChangedFcn=@(~,~) tool.update(true), ...
                    Tooltip="Apply a Hann window before the FFT (removes the streaks from the region's edges)");
                % linear, with the mean kept, first (feedback 2026-12-22)
                tool.Controls.Mean = uicheckbox(bar, Text="Subtract mean", Value=false, ...
                    ValueChangedFcn=@(~,~) tool.update(true), ...
                    Tooltip="Remove the region's mean first (no bright centre pixel)");
                tool.Controls.Log = uicheckbox(bar, Text="Log", Value=false, ...
                    ValueChangedFcn=@(~,~) tool.renderFFT());
                tool.Controls.Units = uicheckbox(bar, Text="Calibrate", Value=true, ...
                    ValueChangedFcn=@(~,~) tool.renderFFT(), ...
                    Tooltip="Frequencies in the image's calibrated units (off: cycles per pixel)");
                uibutton(bar, Text="Export…", ButtonPushedFcn=@(~,~) tool.export());
                uibutton(bar, Text="PNG…", ButtonPushedFcn=@(~,~) tool.exportPNG());
                uilabel(bar, Text="Clip percentiles");
                tool.Controls.Low = uispinner(bar, Limits=[0 100], Value=1, ...
                    ValueChangedFcn=@(~,~) tool.renderFFT(), ...
                    Tooltip="Percentile of the shown values that is black (left) and white (right)");
                tool.Controls.High = uispinner(bar, Limits=[0 100], Value=99, ...
                    ValueChangedFcn=@(~,~) tool.renderFFT(), ...
                    Tooltip="Percentile of the shown values that is black (left) and white (right)");
                uilabel(bar, Text="Bin width");
                tool.Controls.Bin = uispinner(bar, Limits=[1 min(64,min(tool.SourceShape))], ...
                    RoundFractionalValues="on", Value=1, ValueChangedFcn=@(~,~) tool.renderFFT(), ...
                    Tooltip="Combine n x n pixels of the FFT to make weak spots visible");
                tool.Controls.Binning = uidropdown(bar, Items=["mean", "max"], ...
                    ValueChangedFcn=@(~,~) tool.renderFFT());
                tool.Plot = imagesc(tool.Axes, 0, 0, 0, ButtonDownFcn=@(~,~) tool.readFFT());
                tool.Axes.CLim = [0 1];
                colormap(tool.Axes, "gray")
                daspect(tool.Axes, [1 1 1])
                tool.enableZoom()
            end
            tool.Controls.Info = uilabel(view);
            if tool.Mode == "FFT of Region"
                % not calibrated: a button to where the calibration is set
                view.RowHeight{end+1} = 24;
                tool.Controls.Calibrate = uibutton(view, Text="Not calibrated: set the calibration…", ...
                    Visible="off", ButtonPushedFcn=@(~,~) tool.openCalibration(), Tag="FFTCalibrate");
            end
        end

        function enableZoom(tool, xOnly)
            % wheel zoom about the cursor, drag pan and a restore-view button, as on the image windows
            % (feedback 2026-12-22); `xOnly` (the line profile): along x only, the y limits stay.
            % Ctrl+drag scales the axes about the press: right / up zooms x / y in (feedback
            % 2026-12-23).
            arguments
                tool
                xOnly (1,1) logical = false
            end
            % The wheel is handled here, as on the image windows: the axes' own zoomInteraction did
            % not react to it (feedback 2026-12-23).
            tool.ZoomXOnly = xOnly;
            try
                bar = axtoolbar(tool.Axes, {'pan', 'zoomin', 'zoomout', 'restoreview'});
                if xOnly
                    tool.Axes.Interactions = panInteraction(Dimensions="x");
                else
                    tool.Axes.Interactions = panInteraction;
                end
                enableDefaultInteractivity(tool.Axes)
                set(findobj(bar.Children, "Tag", "restoreview"), "ButtonPushedFcn", @(~,~) tool.resetView())
            catch
            end
            tool.Figure.WindowScrollWheelFcn = @(~,event) tool.wheel(event);
            set(tool.Figure, WindowButtonDownFcn=@(~,~) tool.scaleStart(), ...
                WindowButtonMotionFcn=@(~,~) tool.scaleMove(), WindowButtonUpFcn=@(~,~) tool.scaleStop())
        end

        function wheel(tool, event)
            c = tool.Axes.CurrentPoint(1, 1:2);
            if tool.onPlot(c)
                tool.zoomAt(c, -event.VerticalScrollCount)      % up (negative): in
            end
        end

        function tf = onPlot(tool, c)
            tf = c(1) >= tool.Axes.XLim(1) && c(1) <= tool.Axes.XLim(2) && ...
                c(2) >= tool.Axes.YLim(1) && c(2) <= tool.Axes.YLim(2);
        end

        function scaleStart(tool)
            % Ctrl+click (SelectionType "alt") on the plot starts scaling its axes; a double-click
            % shows the whole plot
            tool.ScaleDrag = [];
            c = tool.Axes.CurrentPoint(1, 1:2);
            if ~tool.onPlot(c)
                return
            end
            if tool.Figure.SelectionType == "open"
                tool.resetView()
                return
            end
            if tool.Figure.SelectionType ~= "alt" || ...
                    ~any(string(tool.Figure.CurrentModifier) == "control")
                return
            end
            tool.ScaleDrag = struct("press", tool.Figure.CurrentPoint, "centre", c, ...
                "xlim", tool.Axes.XLim, "ylim", tool.Axes.YLim);
        end

        function scaleMove(tool)
            s = tool.ScaleDrag;
            if isempty(s)
                return
            end
            d = tool.Figure.CurrentPoint - s.press;            % pixels: right, up
            f = exp(d/120);
            tool.Axes.XLim = s.centre(1) + (s.xlim - s.centre(1))/f(1);
            tool.Axes.YLim = s.centre(2) + (s.ylim - s.centre(2))/f(2);
        end

        function scaleStop(tool)
            tool.ScaleDrag = [];
        end

        function openCalibration(tool)
            if ~isempty(tool.OpenCalibration)
                tool.OpenCalibration()
            end
        end

        function createROI(tool, ax)
            extent = fliplr(tool.SourceShape);
            center = (extent + 1)/2;
            if tool.Mode == "Line Profile"
                halfLength = max(0.5, extent(1)/4);
                endpoints = center + [-halfLength 0; halfLength 0];
                color = [1 0.7 0];
                tool.ProfileBand = patch(ax, NaN(1,4), NaN(1,4), color, ...
                    FaceAlpha=0.22, EdgeColor="none", PickableParts="none", ...
                    HitTest="off", Tag="LineProfileBand");
                tool.ROI = drawline(ax, Position=endpoints, Color=color, Tag="LineProfileROI");
                tool.ProfileArrow = patch(ax, NaN(1,3), NaN(1,3), color, ...
                    EdgeColor="none", PickableParts="none", HitTest="off", Tag="LineProfileArrow");
            elseif tool.Mode == "Measure"
                halfLength = max(0.5, extent(1)/4);
                tool.ROI = drawline(ax, Position=center + [-halfLength 0; halfLength 0], ...
                    Color=[1 0.84 0.31], Tag="MeasureROI");
            elseif tool.Mode == "Region Statistics"
                roiSize = max(2, floor(min(extent)/4))*[1 1];
                tool.ROI = drawrectangle(ax, Position=[center-roiSize/2 roiSize], ...
                    Rotatable=true, Color=[1 0.84 0.31], Tag="RegionStatsROI");
            else
                roiSize = min(extent, max(8, floor(extent/2)));
                tool.ROI = drawrectangle(ax, Position=[center-roiSize/2 roiSize], ...
                    Rotatable=true, Color=[1 0.7 0], Tag="RegionFFTROI");
            end
        end

        function roiMoved(tool, event, final)
            if tool.Closing || tool.Adjusting
                return
            end
            if ismember(tool.Mode, ["Line Profile" "Measure"]) && any(string(tool.Source.CurrentModifier) == "shift") && ...
                    ~isempty(event.PreviousPosition) && ~isempty(event.CurrentPosition)
                position = event.CurrentPosition;
                unchanged = all(position == event.PreviousPosition, 2);
                if nnz(unchanged) == 1
                    pivot = position(unchanged, :);
                    vector = position(~unchanged, :) - pivot;
                    angle = 45*quant4d.internal.roundEven(atan2d(vector(2), vector(1))/45);
                    lengthPx = max(1, hypot(vector(1), vector(2)));
                    position(~unchanged, :) = pivot + lengthPx*[cosd(angle) sind(angle)];
                    tool.Adjusting = true;
                    release = onCleanup(@() tool.finishAdjusting()); %#ok<NASGU>
                    tool.ROI.Position = position;
                end
            end
            tool.update(final)
        end

        function finishAdjusting(tool)
            tool.Adjusting = false;
        end

        function update(tool, final)
            if tool.Closing || isempty(tool.ROI) || ~isvalid(tool.ROI)
                return
            end
            if ~final && ~isempty(tool.LastUpdate) && toc(tool.LastUpdate) < 0.08
                return
            end
            tool.LastUpdate = tic;
            position = tool.ROI.Position;
            if isempty(position)
                delete(tool)
                return
            end
            if tool.isMeasure()
                tool.updateMeasure(position)
            elseif tool.Mode == "Line Profile"
                if final
                    delta = position(2,:) - position(1,:);
                    lengthPx = hypot(delta(1), delta(2));
                    if lengthPx < 1
                        if lengthPx == 0
                            delta = [1 0];
                        else
                            delta = delta/lengthPx;
                        end
                        position(2,:) = position(1,:) + delta;
                        tool.ROI.Position = position;
                    end
                end
                width = tool.Controls.Width.Value;
                tool.updateProfileAnnotation(position, width)
                [distance, intensity] = quant4d.lineProfile(tool.SourceImage, ...
                    position(1,:)-1, position(2,:)-1, width);
                [scale, units] = tool.scale();
                distance = distance*scale;
                set(tool.Plot, XData=distance, YData=intensity)
                tool.showLimits(quant4d.internal.profileLimits(distance, intensity))
                [~, unitText] = quant4d.scanUnits(units);       % shown as Å; the metadata keeps the code
                xlabel(tool.Axes, "Distance (" + unitText + ")")
                tool.Result = struct("distance", distance, "intensity", intensity, ...
                    "metadata", struct("source", tool.Source.Name, "endpoints_xy", position-1, ...
                    "width_px", width, "distance_units", units, "pixel_size", scale));
                tool.Controls.Info.Text = sprintf('%d samples', numel(intensity));
            else
                extent = fliplr(tool.SourceShape);
                center = position(1:2) + position(3:4)/2 - 1;
                regionSize = min(extent, max(min(extent, 8), position(3:4)));
                rotation = -tool.ROI.RotationAngle;
                if final && ~isequal(regionSize, position(3:4))
                    tool.ROI.Position = [center+1-regionSize/2 regionSize];
                end
                crop = quant4d.fftCrop(tool.SourceImage, center, regionSize, rotation);
                hann = tool.Controls.Hann.Value;
                removeMean = tool.Controls.Mean.Value;
                tool.Spectrum = quant4d.regionFFT(crop, Window=hann, SubtractMean=removeMean);
                tool.Result = struct("spectrum", tool.Spectrum, "metadata", ...
                    struct("source", tool.Source.Name, "center_xy", center, "size_xy", regionSize, ...
                    "rotation_deg", rotation, "periodic_hann", hann, "subtract_mean", removeMean));
                tool.renderFFT()
            end
        end

        function tf = isMeasure(tool)
            tf = ismember(tool.Mode, ["Measure" "Region Statistics"]);
        end

        function updateMeasure(tool, position)
            % The table of Measure (a line) or Region Statistics (a rectangle); positions are shown
            % 0-based, as in the Python version and the session files
            [scale, units] = tool.ReadScale();
            if isempty(scale) || string(units) == "px"
                scale = 1;
                units = "px";
            end
            [~, units] = quant4d.scanUnits(units);     % shown as Å and µm
            fmt = @(v) string(sprintf('%.6g', v));
            if tool.Mode == "Measure"
                p = position - 1;
                r = quant4d.measureLine(p(1,:), p(2,:), scale, units, tool.ReadVoltage());
                rows = ["Start x, y (px)", sprintf('%.2f, %.2f', p(1,1), p(1,2));
                        "End x, y (px)",   sprintf('%.2f, %.2f', p(2,1), p(2,2));
                        "Δx (px)", fmt(r.dx); "Δy (px)", fmt(r.dy); "Length (px)", fmt(r.length_px)];
                if isfield(r, "length")
                    rows = [rows; "Length (" + units + ")", fmt(r.length);
                            "Δx, Δy (" + units + ")", fmt(r.dx*scale) + ", " + fmt(r.dy*scale)];
                end
                rows = [rows; "Angle (°, from +x towards +y)", fmt(r.angle_deg)];
                if isfield(r, "d_A")
                    rows = [rows; "d = λ/θ (Å)", fmt(r.d_A)];
                end
                tool.Result = struct("measure", r, "rows", rows);
            else
                center = position(1:2) + position(3:4)/2 - 1;
                rotation = -tool.ROI.RotationAngle;
                mask = quant4d.rectMask(tool.SourceShape, center, position(3:4), rotation);
                st = quant4d.regionStats(tool.SourceImage, mask);
                rows = ["Centre x, y (px)", sprintf('%.2f, %.2f', center(1), center(2));
                        "Width × height (px)", sprintf('%.2f × %.2f', position(3), position(4));
                        "Rotation (°)", fmt(rotation); "Pixels", fmt(st.pixels)];
                if units ~= "px"
                    rows = [rows; "Area (" + units + "²)", fmt(st.pixels*scale^2)];
                end
                for name = ["sum" "mean" "std" "median" "min" "max"]
                    rows = [rows; upper(extractBefore(name, 2)) + extractAfter(name, 1), fmt(st.(name))]; %#ok<AGROW>
                end
                tool.Result = struct("stats", st, "rows", rows);
            end
            tool.Plot.Data = table(rows(:,1), rows(:,2), 'VariableNames', {'Quantity', 'Value'});
        end

        function updateProfileAnnotation(tool, position, width)
            direction = position(2,:) - position(1,:);
            lengthPx = hypot(direction(1), direction(2));
            normal = [0 1];
            if lengthPx > 0
                normal = [-direction(2) direction(1)]/lengthPx;
            end
            offset = normal*max(1, quant4d.internal.roundEven(width))/2;
            corners = [position+offset; flipud(position-offset)];
            set(tool.ProfileBand, XData=corners(:,1), YData=corners(:,2))

            ax = tool.ProfileArrow.Parent;
            headLength = min(lengthPx/3, 0.04*max(diff(ax.XLim), diff(ax.YLim)));
            tip = position(2,:);
            base = tip - headLength*direction/max(lengthPx, eps);
            wing = 0.55*headLength*normal;
            arrow = [tip; base+wing; base-wing];
            set(tool.ProfileArrow, XData=arrow(:,1), YData=arrow(:,2))
        end

        function [scale, units] = scale(tool)
            if tool.Mode == "FFT of Region" && ~isempty(tool.ReadFFTScale)
                % a diffraction pattern is calibrated too: 1/mrad, or Å with the scale in 1/Å
                [scale, units] = tool.ReadFFTScale();
                usable = ~isempty(scale) && string(units) ~= "px";
            else
                [scale, units] = tool.ReadScale();
                usable = ~isempty(scale) && string(units) ~= "px" && ...
                    (tool.Mode == "Line Profile" || tool.Source.UserData.space == "Real");
            end
            tool.Controls.Units.Enable = usable;
            if isfield(tool.Controls, "Calibrate")
                tool.Controls.Calibrate.Visible = ~usable;
            end
            if ~usable || ~tool.Controls.Units.Value
                scale = 1;
                units = "px";
            end
        end

        function renderFFT(tool)
            if isempty(tool.Spectrum)
                return
            end
            [scale, units] = tool.scale();
            n = min(tool.Controls.Bin.Value, min(size(tool.Spectrum)));
            [im, kx, ky, ~, ~, amplitude] = quant4d.fftDisplay(tool.Spectrum, Mode=tool.Controls.Mode.Value, ...
                Log=tool.Controls.Log.Value, Clip=[tool.Controls.Low.Value tool.Controls.High.Value], ...
                Bin=n, Binning=tool.Controls.Binning.Value, PixelSize=scale);
            set(tool.Plot, CData=im, XData=[kx(1) kx(end)], YData=[ky(1) ky(end)])
            [ny, nx] = size(tool.Spectrum);
            dx = n/(nx*scale);
            dy = n/(ny*scale);
            full = [kx(1)-dx/2 kx(end)+dx/2 ky(1)-dy/2 ky(end)+dy/2];
            tool.showLimits(full)
            tool.DisplaySamples = struct("amplitude", amplitude, "x", kx, "y", ky);
            if units == "px"
                freqUnits = "cycles/px";
            elseif startsWith(units, "1/")
                freqUnits = extractAfter(units, 2);     % the FFT of 1/Å is in Å
            else
                freqUnits = "1/" + units;
            end
            freqText = tool.frequencyText(freqUnits);
            xlabel(tool.Axes, "kx (" + freqText + ")")
            ylabel(tool.Axes, "ky (" + freqText + ")")
            [tool.Result.kx, tool.Result.ky] = quant4d.fftAxes(tool.Spectrum, scale);
            tool.Result.metadata.frequency_units = freqUnits;
            tool.Result.metadata.spacing_units = units;
            tool.Result.metadata.pixel_size = scale;
            tool.Result.metadata.display = struct("mode", tool.Controls.Mode.Value, ...
                "log", tool.Controls.Log.Value, "clip", [tool.Controls.Low.Value tool.Controls.High.Value], ...
                "bin", n, "binning", tool.Controls.Binning.Value);
            tool.Controls.Info.Text = sprintf('%d × %d FFT', nx, ny);
        end

        function showLimits(tool, full)
            % The plot's limits are now `full` [x x y y]: show it all, or keep a zoom in proportion
            % (while the line or region moves)
            if isempty(tool.FullLimits) || isequal([tool.Axes.XLim tool.Axes.YLim], tool.FullLimits)
                tool.Axes.XLim = full(1:2);
                tool.Axes.YLim = full(3:4);
            else
                old = tool.FullLimits;
                fx = (tool.Axes.XLim - old(1))/max(diff(old(1:2)), eps);
                fy = (tool.Axes.YLim - old(3))/max(diff(old(3:4)), eps);
                tool.Axes.XLim = full(1) + fx*diff(full(1:2));
                tool.Axes.YLim = full(3) + fy*diff(full(3:4));
            end
            tool.FullLimits = full;
        end

        function text = frequencyText(~, units)
            % Frequency units as shown: 1/A as 1/Å, 1/um as 1/µm (the metadata keeps the codes)
            text = string(units);
            if startsWith(text, "1/")
                [~, inverse] = quant4d.scanUnits(extractAfter(text, 2));
                text = "1/" + inverse;
            end
        end

        function readFFT(tool)
            k = tool.Axes.CurrentPoint(1,1:2);
            radius = hypot(k(1), k(2));
            spacing = "—";
            [~, row] = min(abs(tool.DisplaySamples.y-k(2)));
            [~, column] = min(abs(tool.DisplaySamples.x-k(1)));
            amplitude = tool.DisplaySamples.amplitude;
            usable = amplitude(row,column) > 16*eps(max(amplitude, [], "all"));
            if radius > 0 && usable
                [~, unitText] = quant4d.scanUnits(tool.Result.metadata.spacing_units);
                spacing = sprintf('%.4g %s', 1/radius, unitText);
            end
            tool.Controls.Info.Text = sprintf('kx %.4g, ky %.4g %s   |k| %.4g   d %s   angle %.1f°', ...
                k(1), k(2), tool.frequencyText(tool.Result.metadata.frequency_units), radius, spacing, atan2d(k(2), k(1)));
        end

        function copyProfile(tool)
            values = [tool.Result.distance(:) tool.Result.intensity(:)].';
            clipboard("copy", sprintf('distance\tintensity\n%s', sprintf('%.17g\t%.17g\n', values)))
        end

        function export(tool)
            [file, folder] = uiputfile({'*.csv', 'CSV'; '*.mat', 'MATLAB MAT'; '*.npy', 'NumPy NPY'}, ...
                "Export " + tool.Mode);
            if isequal(file, 0) || ~isvalid(tool)
                return
            end
            try
                result = tool.Result;
                result.metadata.provenance = tool.ReadMetadata();
                quant4d.exportAnalysis(fullfile(folder, file), result)
            catch exception
                uialert(tool.Figure, exception.message, "Export failed")
            end
        end

        function exportPNG(tool)
            [file, folder] = uiputfile('*.png', "Export FFT image");
            if ~isequal(file, 0) && isvalid(tool)
                exportgraphics(tool.Axes, fullfile(folder, file), Resolution=150)
            end
        end
    end
end
