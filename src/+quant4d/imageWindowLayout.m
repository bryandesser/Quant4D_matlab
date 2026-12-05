function positions = imageWindowLayout(avail, settings, imageSize, titleHeight, decorWidth)
%IMAGEWINDOWLAYOUT  First layout of the image windows, as the Python version.
%   positions = quant4d.imageWindowLayout(avail, settings, imageSize, titleHeight, decorWidth)
%   returns a struct with a figure Position ([left bottom width height], the client area) for
%   each image window:
%
%     * the diffraction windows in a column beside the Settings window (whose Position is
%       SETTINGS), the real-space windows in the next column; on a screen too narrow for
%       both, the real-space column overlaps the diffraction one rather than leave the screen;
%     * each column starts at the top of the screen, the primary image at the corner and the
%       others staggered behind it by a title bar's height (right if there is room, else
%       left; down as far as fits), so they can all be seen and picked;
%     * the Settings window at the right edge of the screen: the columns start at the left.
%
%   AVAIL is the available screen area [left bottom width height]; window sizes are
%   IMAGESIZE x IMAGESIZE; TITLEHEIGHT and DECORWIDTH are the window decorations.

arguments
    avail (1,4) double
    settings (1,4) double
    imageSize (1,1) double {mustBePositive}
    titleHeight (1,1) double {mustBeNonnegative}
    decorWidth (1,1) double {mustBeNonnegative}
end

columns = {["Diffraction" "DiffractionMask"], ...
           ["Real" "RealMask" "CoMPhMag" "iCoM" "dCoM" "CoMX" "CoMY" "CoMMag" "CoMPh"]};

pad = decorWidth/2;                         % each side of a window
step = max(titleHeight + pad, 24);
frameWidth = imageSize + 2*pad;
left = avail(1);
right = avail(1) + avail(3);                % first pixel past the screen
bottom = avail(2);
top = avail(2) + avail(4);

x0 = settings(1) + settings(3) + pad;       % right of the Settings window's frame
if x0 + frameWidth > right
    x0 = left;
end
xReal = max(x0, min(x0 + frameWidth, right - frameWidth));

positions = struct();
for c = 1:2
    ids = columns{c};
    column = [x0 xReal];
    column = column(c);
    n = numel(ids) - 1;
    if column + frameWidth + n*step <= right
        dx = step;
    else
        dx = -step;
    end
    for k = 0:n
        frameLeft = max(left, column + k*dx);
        clientBottom = max(bottom, top - k*step - titleHeight - imageSize);
        positions.(ids(k+1)) = [frameLeft + pad, clientBottom, imageSize, imageSize];
    end
end
positions.Preview = positions.Diffraction;
end
