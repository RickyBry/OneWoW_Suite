local _, ns = ...

local OneWoW_GUI = OneWoW_GUI

local bind = OneWoW_GUI:DefineUITest("alttracker", 3, function()
    return ns.L["ADDON_TITLE_SHORT"]
end)

function ns.UITest(id, category, label, spec)
    spec = spec or {}
    if not spec.file then
        spec.file = OneWoW_GUI:UITestCallerFile()
    end
    bind(id, category, label, spec)
end

function ns.UITestButton(id, label, options)
    ns.UITest(id, "buttons", label, OneWoW_GUI:UITestButtonSpec(label, options))
end

function ns.UITestCheck(id, label, options)
    ns.UITest(id, "controls", label, OneWoW_GUI:UITestCheckSpec(label, options))
end

function ns.UITestDropdown(id, label, options)
    ns.UITest(id, "controls", label, OneWoW_GUI:UITestDropdownSpec(label, options))
end
