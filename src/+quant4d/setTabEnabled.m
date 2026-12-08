function setTabEnabled(tabs, state)
%SETTABENABLED  Grey out (or restore) everything on one or more tabs, without moving the tabs.
%
%   Tabs of the App Designer windows stop working once taken out of their tab group and put
%   back (Parent = [] or another tab group): their controls no longer fire callbacks. So
%   instead of removing a tab, this disables its controls, and if the tab is the selected
%   one, selects the first other usable tab of its group. Enabling turns back on exactly the
%   controls that this function turned off.
%
% Parameters:
%    tabs (matlab.ui.container.Tab) : one or more tabs
%    state (bool) : true to enable, false to disable
%
% Returns:
%    None

    arguments
        tabs
        state (1,1) logical
    end

    key = "Quant4D_disabled_controls";
    for tab = reshape(tabs, 1, [])
        if state
            if isappdata(tab, key)
                turned_off = getappdata(tab, key);
                set(turned_off(isvalid(turned_off)), "Enable", "on")
                rmappdata(tab, key);
            end
        elseif ~isappdata(tab, key)
            controls = findall(tab, "-property", "Enable");
            controls = controls(controls ~= tab);
            turned_off = controls(arrayfun(@(c) c.Enable == "on", controls));
            set(turned_off, "Enable", "off")
            setappdata(tab, key, turned_off);

            % Move off the tab if it is the one showing
            group = tab.Parent;
            if ~isempty(group) && isequal(group.SelectedTab, tab)
                others = group.Children(group.Children ~= tab);
                usable = others(arrayfun(@(t) ~isappdata(t, key), others));
                if ~isempty(usable)
                    group.SelectedTab = usable(1);
                end
            end
        end
    end
end
