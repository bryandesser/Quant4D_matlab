function removeOverlays(main, id, added, restore)
% Undo `add_overlays`
delete(added(isgraphics(added)));
if ~isempty(restore) && isvalid(restore)
    restore.Value = false;
end
if isvalid(main)
    main.draw_scale_bar(id);
end
end
