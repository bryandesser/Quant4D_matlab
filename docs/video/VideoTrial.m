classdef VideoTrial < q4dtest.AppTestCase
    %VIDEOTRIAL  Trial: record a short tutorial of the real app, driven by the real mouse pointer.
    %   Started by .github/workflows/video-trial.yml on a virtual display (Xvfb, 1920 x 1080).
    methods (Test)
        function annularAndRoi(tc)
            app = tc.App;
            data = VideoTrial.alloy();
            sz = size(data);
            file = q4dtest.writeRaw(fullfile(tc.TempDir, "alloy.bin"), data);
            tc.importFile(file, Dims=sz);
            figs = app.core.figures;
            app.Quant4D_Fig.Position(1:2) = [15 1080-60-app.Quant4D_Fig.Position(4)];
            left = 15 + app.Quant4D_Fig.Position(3) + 20;
            figs.Diffraction.Visible = "on";  figs.Real.Visible = "on";
            figs.Diffraction.Position = [left 400 600 620];
            figs.Real.Position = [left+620 400 600 620];
            figure(figs.Diffraction); figure(figs.Real); figure(app.Quant4D_Fig)
            VideoTrial.wait(4)
            VideoTrial.shot("1_start")
            VideoTrial.sh("ffmpeg -y -v error -f x11grab -framerate 30 -video_size 1920x760 -i :99 " + ...
                "-c:v libx264 -preset ultrafast -crf 14 results/raw.mkv < /dev/null > results/ffmpeg.log 2>&1 &");
            stop = onCleanup(@() VideoTrial.sh("pkill -INT ffmpeg; sleep 2"));
            VideoTrial.wait(2)

            tc.pick(app.Mode, "Annular");                       VideoTrial.shot("2_mode")
            report("mode", app.Mode.Value)
            for k = 1:2
                roi = app.core.annotations.outer_annulus;  if k == 2, roi = app.core.annotations.inner_annulus; end
                before = roi.Radius;
                p = VideoTrial.onAxes(roi.Parent, roi.Center + [before 0]);
                q = VideoTrial.onAxes(roi.Parent, roi.Center + [30 - 10*k, 0]);
                VideoTrial.mouse("drag", p, q);
                report("radius " + before + " ->", roi.Radius)
            end
            VideoTrial.shot("3_annulus")

            tc.pick(app.RealROIShape, "Ellipse");               VideoTrial.shot("4_ellipse")
            report("roi", app.RealROIShape.Value)
            roi = app.core.annotations.RealROI.Real;
            for to = {[12 12], [34 20], [20 34]}
                before = roi.Center;
                VideoTrial.mouse("drag", VideoTrial.onAxes(roi.Parent, before), VideoTrial.onAxes(roi.Parent, to{1}));
                report("roi centre " + mat2str(before, 4) + " ->", mat2str(roi.Center, 4))
            end
            VideoTrial.shot("5_moved")
            VideoTrial.wait(1)

            function report(what, value)
                fprintf("VIDEO %s %s\n", what, string(value));
            end
        end
    end

    methods
        function pick(tc, dropdown, label)
            % open the list with the mouse and choose with the keyboard: the position of an item
            % in a drop-down's list is not available in MATLAB
            wanted = string(dropdown.ItemsData(string(dropdown.Items) == label));
            steps = find(string(dropdown.Items) == label) - find(string(dropdown.ItemsData) == string(dropdown.Value));
            fig = ancestor(dropdown, "figure");
            fprintf("VIDEO click %s; figure %s; component %s; screen %s\n", mat2str(VideoTrial.onComponent(dropdown)), ...
                mat2str(fig.InnerPosition), mat2str(round(getpixelposition(dropdown, true))), mat2str(get(groot, "ScreenSize")))
            VideoTrial.mouse("click", VideoTrial.onComponent(dropdown));
            VideoTrial.wait(.5)
            VideoTrial.shot("open_" + label)
            key = "Down"; if steps < 0, key = "Up"; end
            VideoTrial.runMouse("keys " + join([repmat(key, 1, abs(steps)) "Return"]));
            VideoTrial.wait(1.5)
            if string(dropdown.Value) ~= wanted      % trial: note it and carry on, to see the rest
                fprintf("VIDEO MISSED %s\n", label)
                tc.uiChoose(dropdown, char(label));
            end
        end
    end

    methods (Static)
        function p = onComponent(c)
            box = getpixelposition(c, true);
            p = VideoTrial.toScreen(ancestor(c, "figure"), box(1:2) + box(3:4)/2);
        end
        function p = onAxes(ax, xy)
            % data -> pixels of the image, which is fitted into the axes box with square pixels
            box = getpixelposition(ax, true);
            span = [diff(ax.XLim) diff(ax.YLim)];
            scale = min(box(3:4)./span);
            f = (xy - [ax.XLim(1) ax.YLim(1)] - span/2)*scale;
            if ax.YDir == "reverse", f(2) = -f(2); end
            p = VideoTrial.toScreen(ancestor(ax, "figure"), box(1:2) + box(3:4)/2 + f);
        end
        function p = toScreen(fig, xy)
            inner = fig.InnerPosition;
            screen = get(groot, "ScreenSize");
            p = round([inner(1) + xy(1) - 1, screen(4) - (inner(2) + xy(2) - 1)]);
        end
        function mouse(what, varargin)
            VideoTrial.runMouse(what + " " + join(string([varargin{:}])));
            VideoTrial.wait(.8)
        end
        function runMouse(arguments_)
            % in the background: MATLAB must keep processing events while the pointer moves
            done = tempname;
            VideoTrial.sh("(bash docs/video/mouse.sh " + arguments_ + "; touch " + done + ") > /dev/null 2>&1 &");
            limit = tic;
            while ~isfile(done) && toc(limit) < 40, pause(.02), end
        end
        function shot(name)
            VideoTrial.sh("ffmpeg -y -v error -f x11grab -video_size 1920x1080 -i :99 -frames:v 1 results/" + name + ".png < /dev/null");
        end
        function sh(command)
            system("unset LD_LIBRARY_PATH; " + command);
        end
        function wait(s)
            t = tic; while toc(t) < s, pause(.02), end
        end
        function data = alloy()
            % ordered precipitates in a matrix: only they give the weak spots in between
            rng(1, "twister");
            n = 48; d = 96; [x, y] = ndgrid(1:d);
            [rx, ry] = ndgrid(1:n);
            inside = max(abs(mod(rx, 16) - 8), abs(mod(ry, 16) - 8)) < 5.5;
            strong = zeros(d); weak = zeros(d); a = 17;
            turn = [cosd(a) -sind(a); sind(a) cosd(a)]*15;
            for h = -3:3
                for k = -3:3
                    c = [49 48] + [h k]*turn';
                    disk = double(hypot(x - c(1), y - c(2)) < 4);
                    if h == 0 && k == 0, strong = strong + disk;
                    elseif mod(h, 2) == 0 && mod(k, 2) == 0, strong = strong + .15*disk;
                    else, weak = weak + .04*disk;
                    end
                end
            end
            strong = strong + .01*exp(-hypot(x - 49, y - 48)/18);
            data = zeros(d, d, n, n, "single");
            for i = 1:n*n
                mean_counts = 40*(strong + weak*inside(i));
                data(:, :, i) = max(0, mean_counts + sqrt(mean_counts).*randn(d));
            end
        end
    end
end
