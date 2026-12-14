function position = fitWindowToWorkArea(position, workArea, titleHeight, decorationHeight, decorationWidth, top)
%FITWINDOWTOWORKAREA Keep a window's entire frame inside the usable screen.
% Position is the client rectangle. Leave room for the native frame, menu
% bar, and rounding at fractional display scaling.
side = max(4, ceil(decorationWidth/2));
if nargin < 6
    top = max(48, ceil(titleHeight)+20);
end
bottom = max(4, ceil(decorationHeight-titleHeight));
lower = workArea(1:2) + [side bottom];
upper = workArea(1:2) + workArea(3:4) - [side top];
position(3:4) = min(position(3:4), max(1, upper-lower));
position(1:2) = max(lower, min(position(1:2), upper-position(3:4)));
end
