-- oink.industries
-- lua source: addons/[core][security]_!!!_patches/lua/autorun/client/cl_pac3_no_rce.lua
local function init()
	timer.Simple(0, function()
		pac.PartTemplates["command"] = nil
		pac.registered_parts["command"] = nil
	end)
end

hook.Add("pac_Initialized", "PleaseNoRce", init)

if pac then
	init()
end

