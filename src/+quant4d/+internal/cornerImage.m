function h = cornerImage(ax, rgb, span)
% An RGB image in a corner of `ax`, over `span` (fractions of the axes limits, the same in x and
% y), that does not change the limits
xl = ax.XLim;
yl = ax.YLim;
x = xl(1) + span * diff(xl);
y = yl(1) + span * diff(yl);
h = image("Parent", ax, "XData", x, "YData", y, "CData", rgb, "Tag", "ExportOverlay", ...
          "PickableParts", "none", "HitTest", "off");
try set(h, "XLimInclude", "off", "YLimInclude", "off"); catch; end
end
