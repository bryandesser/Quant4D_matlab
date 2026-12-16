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
        function tool = ImageAnalysis(ax, mode, image, readScale, readMetadata)
            tool.Mode = mode;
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

        function handled = key(tool, event)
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
            tool.Axes = uiaxes(view);
            if tool.Mode == "Line Profile"
                bar = uigridlayout(view, [1 6], Padding=[0 0 0 0], ...
                    ColumnWidth={50 66 124 70 70 '1x'});
                uilabel(bar, Text="Width");
                tool.Controls.Width = uispinner(bar, Limits=[1 1000000], ...
                    RoundFractionalValues="on", Value=1, ValueChangedFcn=@(~,~) tool.update(true));
                tool.Controls.Units = uicheckbox(bar, Text="Calibrated units", Value=true, ...
                    ValueChangedFcn=@(~,~) tool.update(true));
                uibutton(bar, Text="Copy", ButtonPushedFcn=@(~,~) tool.copyProfile());
                uibutton(bar, Text="Export…", ButtonPushedFcn=@(~,~) tool.export());
                tool.Plot = plot(tool.Axes, NaN, NaN, LineWidth=1.2);
                ylabel(tool.Axes, "Intensity")
                grid(tool.Axes, "on")
            else
                view.RowHeight = {'1x', 55, 25};
                bar = uigridlayout(view, [2 7], Padding=[0 0 0 0], ...
                    RowHeight={24 24}, RowSpacing=5, ColumnWidth={102 73 105 74 66 73 '1x'});
                tool.Controls.Mode = uidropdown(bar, Items=["Magnitude", "Phase"], ...
                    ValueChangedFcn=@(~,~) tool.renderFFT());
                tool.Controls.Hann = uicheckbox(bar, Text="Hann", Value=true, ...
                    ValueChangedFcn=@(~,~) tool.update(true));
                tool.Controls.Mean = uicheckbox(bar, Text="Subtract mean", Value=true, ...
                    ValueChangedFcn=@(~,~) tool.update(true));
                tool.Controls.Log = uicheckbox(bar, Text="Log", Value=true, ...
                    ValueChangedFcn=@(~,~) tool.renderFFT());
                tool.Controls.Units = uicheckbox(bar, Text="Calibrate", Value=true, ...
                    ValueChangedFcn=@(~,~) tool.renderFFT());
                uibutton(bar, Text="Export…", ButtonPushedFcn=@(~,~) tool.export());
                uibutton(bar, Text="PNG…", ButtonPushedFcn=@(~,~) tool.exportPNG());
                uilabel(bar, Text="Clip percentiles");
                tool.Controls.Low = uispinner(bar, Limits=[0 100], Value=1, ...
                    ValueChangedFcn=@(~,~) tool.renderFFT());
                tool.Controls.High = uispinner(bar, Limits=[0 100], Value=99, ...
                    ValueChangedFcn=@(~,~) tool.renderFFT());
                uilabel(bar, Text="Bin width");
                tool.Controls.Bin = uispinner(bar, Limits=[1 min(64,min(tool.SourceShape))], ...
                    RoundFractionalValues="on", Value=1, ValueChangedFcn=@(~,~) tool.renderFFT());
                tool.Controls.Binning = uidropdown(bar, Items=["mean", "max"], ...
                    ValueChangedFcn=@(~,~) tool.renderFFT());
                tool.Plot = imagesc(tool.Axes, 0, 0, 0, ButtonDownFcn=@(~,~) tool.readFFT());
                tool.Axes.CLim = [0 1];
                colormap(tool.Axes, "gray")
                daspect(tool.Axes, [1 1 1])
            end
            tool.Controls.Info = uilabel(view);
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
            if tool.Mode == "Line Profile" && any(string(tool.Source.CurrentModifier) == "shift") && ...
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
            if tool.Mode == "Line Profile"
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
                xlabel(tool.Axes, "Distance (" + units + ")")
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
            [scale, units] = tool.ReadScale();
            usable = ~isempty(scale) && string(units) ~= "px" && ...
                (tool.Mode == "Line Profile" || tool.Source.UserData.space == "Real");
            tool.Controls.Units.Enable = usable;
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
            tool.Axes.XLim = [kx(1)-dx/2 kx(end)+dx/2];
            tool.Axes.YLim = [ky(1)-dy/2 ky(end)+dy/2];
            tool.DisplaySamples = struct("amplitude", amplitude, "x", kx, "y", ky);
            freqUnits = "cycles/" + units;
            xlabel(tool.Axes, "kx (" + freqUnits + ")")
            ylabel(tool.Axes, "ky (" + freqUnits + ")")
            [tool.Result.kx, tool.Result.ky] = quant4d.fftAxes(tool.Spectrum, scale);
            tool.Result.metadata.frequency_units = freqUnits;
            tool.Result.metadata.spacing_units = units;
            tool.Result.metadata.pixel_size = scale;
            tool.Result.metadata.display = struct("mode", tool.Controls.Mode.Value, ...
                "log", tool.Controls.Log.Value, "clip", [tool.Controls.Low.Value tool.Controls.High.Value], ...
                "bin", n, "binning", tool.Controls.Binning.Value);
            tool.Controls.Info.Text = sprintf('%d × %d FFT', nx, ny);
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
                spacing = sprintf('%.4g %s', 1/radius, tool.Result.metadata.spacing_units);
            end
            tool.Controls.Info.Text = sprintf('kx %.4g, ky %.4g %s   |k| %.4g   d %s   angle %.1f°', ...
                k(1), k(2), tool.Result.metadata.frequency_units, radius, spacing, atan2d(k(2), k(1)));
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
