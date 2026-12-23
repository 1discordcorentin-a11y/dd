-- oink.industries
-- lua source: addons/sreport/lua/autorun/sreports_loader.lua
if slib and slib.loadFolder then slib.loadFolder("s_report/", true) end
hook.Add("slib:loadedUtils", "sR:Initialize", function() slib.loadFolder("s_report/", true) end)
