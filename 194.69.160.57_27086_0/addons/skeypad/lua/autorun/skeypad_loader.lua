-- oink.industries
-- lua source: addons/skeypad/lua/autorun/skeypad_loader.lua
local loaded = false

local function loadsKeypad()
    if loaded then return end
    loaded = true
    
    slib.loadFolder("s_keypad/", true, {{"s_keypad/", "sh_skeypad_config.lua"}, {"s_keypad/client/", "imgui.lua"}}, {{"s_keypad/client/", "cl_skeypad.lua"}, {"s_keypad/", "sh_skeypad.lua"}})
    
    if CLIENT then
        language.Add("undone_s_keypad", slib.getLang("skeypad", sKeypad.config.Language, "undone_keypad"))
        language.Add("tool.skeypad.name", slib.getLang("skeypad", sKeypad.config.Language, "tool_name"))
        language.Add("tool.skeypad.desc", slib.getLang("skeypad", sKeypad.config.Language, "tool_desc"))
        language.Add("tool.skeypad.0", slib.getLang("skeypad", sKeypad.config.Language, "tooltip"))
    end
end

if slib and slib.loadFolder then loadsKeypad() end

hook.Add("slib:loadedUtils", "eP:Init_sKeypad", function()
    loadsKeypad()
end)
