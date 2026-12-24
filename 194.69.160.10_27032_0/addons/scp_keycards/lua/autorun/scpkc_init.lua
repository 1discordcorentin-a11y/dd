-- oink.industries
-- lua source: addons/scp_keycards/lua/autorun/scpkc_init.lua
SCPKC = SCPKC or {}

local function Shared(f)
	f = "scp_keycards/" .. f
	if SERVER then AddCSLuaFile(f) end
	include(f)
end

Shared("sh_config.lua")
Shared("sh_core.lua")
Shared("sh_card_entities.lua")

if SERVER then
	AddCSLuaFile("scp_keycards/cl_core.lua")
	include("scp_keycards/sv_core.lua")
	include("scp_keycards/sv_card_persistence.lua")
	util.PrecacheModel(SCPKC.Config.Model)
	util.PrecacheModel("models/arsen/cihackingdevice.mdl")

	local res = {
		"models/arsen/cihackingdevice.mdl",
		"models/arsen/cihackingdevice.dx80.vtx",
		"models/arsen/cihackingdevice.dx90.vtx",
		"models/arsen/cihackingdevice.phy",
		"models/arsen/cihackingdevice.vvd",
		"materials/arsen/cihackingdevice.vmt",
		"materials/arsen/cihackingdevice.vtf",
		"materials/arsen/cihackingdevice_n.vtf",
		"sound/buttons/blip2.wav",
	}
	for _, f in ipairs(res) do
		resource.AddFile(f)
	end
else
	include("scp_keycards/cl_core.lua")
end

