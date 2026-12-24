-- oink.industries
-- lua source: addons/scp_career/lua/autorun/scpc_init.lua
SCPC = SCPC or {}

local function Shared(f)
	f = "scp_career/" .. f
	if SERVER then AddCSLuaFile(f) end
	include(f)
end

local function Client(f)
	f = "scp_career/" .. f
	if SERVER then AddCSLuaFile(f) else include(f) end
end

Shared("sh_config.lua")
Shared("sh_core.lua")
Client("cl_core.lua")
Client("cl_science_icons.lua")
Client("cl_menu.lua")
if SERVER then
	for _, division in ipairs(SCPC.ScienceDivisions) do
		resource.AddFile("materials/" .. division.material)
	end
	include("scp_career/sv_core.lua")
end

