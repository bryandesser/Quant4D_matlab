function info = screenInfo()
%SCREENINFO Screen size, usable work area and window-decoration sizes, without needing Java.
%
% Replaces the Java (java.awt / javax.swing) calls in the app's get_screen_info,
% which fail in MATLAB releases that ship without a Java runtime (R2026b by
% default). Prefers .NET on Windows, then Java where available, and fixed
% defaults as a last resort. All sizes are in MATLAB pixels.
%
% Usage::
%
%     info = quant4d.screenInfo()
%
% Returns:
%     info (struct) : fields screen_size, monitor_positions, screen_pixel_scale,
%         title_height, menu_height, decor_height, decor_width and screen_avail
%         ([left bottom width height] of the main screen excluding the taskbar),
%         work_areas (the same for every monitor, one row per row of monitor_positions),
%         plus source ("java", "dotnet" or "default")

info.screen_size = get(groot, 'ScreenSize');
info.monitor_positions = get(groot, 'MonitorPositions');

% Defaults: typical Windows 10/11 title bar and resize border at 100 % scaling
info.screen_pixel_scale = 1;
info.title_height = 31;
info.menu_height = 22 * ~ismac;
info.decor_height = 39;
info.decor_width = 16;
info.screen_avail = info.screen_size;
info.source = "default";

info.work_areas = zeros(0, 4);

done = false;
if ispc
    try
        info = fromDotNet(info);
        done = true;
    catch
    end
end
if ~done && usejava('awt')
    try
        info = fromJava(info);
        done = true;
    catch
    end
end
if ~done && ismac
    % Menu bar at the top; the Dock is ignored
    info.title_height = 28;
    info.decor_height = 28;
    info.decor_width = 0;
    info.screen_avail = [1 1 info.screen_size(3) info.screen_size(4) - 25];
end
if size(info.work_areas, 1) ~= size(info.monitor_positions, 1)
    info.work_areas = quant4d.internal.monitorWorkAreas(info.monitor_positions, info.screen_avail);
end
end

function info = fromJava(info)
tk = java.awt.Toolkit.getDefaultToolkit();
scale = info.screen_size(4) / tk.getScreenSize().height;
jf = javax.swing.JFrame('Test');
jf.setDefaultCloseOperation(javax.swing.JFrame.DISPOSE_ON_CLOSE);
jf.pack();
ins = jf.getInsets();   % not accurate on Windows, due to the transparent shadow
info.title_height = ins.top * scale;
info.decor_height = info.title_height + ins.bottom * scale;
info.decor_width = (ins.left + ins.right) * scale;
ins = tk.getScreenInsets(jf.getGraphicsConfiguration());
jf.dispose();
ins = [ins.left, ins.bottom, ins.right + ins.left, ins.top + ins.bottom] * scale;
info.screen_avail = [ins(1:2) + 1, info.screen_size(3:4) - ins(3:4)];
info.screen_pixel_scale = scale;
info.source = "java";
end

function info = fromDotNet(info)
NET.addAssembly('System.Windows.Forms');
scr = System.Windows.Forms.Screen.PrimaryScreen;
b = scr.Bounds;
a = scr.WorkingArea;
scale = info.screen_size(4) / double(b.Height);
si = System.Windows.Forms.SystemInformation;
caption = double(si.CaptionHeight);
border = double(si.FrameBorderSize.Height) + double(si.BorderSize.Height);
info.title_height = (caption + border) * scale;
info.menu_height = double(si.MenuHeight) * scale;
info.decor_height = (caption + 2 * border) * scale;
info.decor_width = 2 * (double(si.FrameBorderSize.Width) + double(si.BorderSize.Width)) * scale;
% .NET measures from the top left; MATLAB from the bottom left
left = double(a.X - b.X);
bottom = double((b.Y + b.Height) - (a.Y + a.Height));
info.screen_avail = [[left bottom] * scale + 1, [double(a.Width) double(a.Height)] * scale];
info.screen_pixel_scale = scale;
info.source = "dotnet";
% every monitor's work area, in MATLAB's coordinates (from the primary's bottom left), in the
% order of MonitorPositions (matched by their rectangles)
try
    screens = System.Windows.Forms.Screen.AllScreens;
    n = double(screens.Length);
    bounds = zeros(n, 4);
    works = zeros(n, 4);
    toMatlab = @(r) [double(r.X - b.X) * scale + 1, ...
        double((b.Y + b.Height) - (r.Y + r.Height)) * scale + 1, ...
        double(r.Width) * scale, double(r.Height) * scale];
    for k = 1:n
        s = screens.Get(k - 1);
        bounds(k, :) = toMatlab(s.Bounds);
        works(k, :) = toMatlab(s.WorkingArea);
    end
    monitors = info.monitor_positions;
    areas = zeros(size(monitors, 1), 4);
    for k = 1:size(monitors, 1)
        [~, j] = min(sum(abs(bounds - monitors(k, :)), 2));
        % in MonitorPositions' rectangle, inset as .NET reports for that screen
        inset = works(j, :) - bounds(j, :);
        areas(k, :) = monitors(k, :) + inset;
    end
    info.work_areas = areas;
catch
end
end
