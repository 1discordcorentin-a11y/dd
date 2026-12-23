-- oink.industries
-- lua source: addons/scp_radio/lua/autorun/scpr_init.lua
SCPR = SCPR or {}

local function Shared(f)
	f = "scp_radio/" .. f
	if SERVER then AddCSLuaFile(f) end
	include(f)
end

Shared("sh_config.lua")
Shared("sh_core.lua")
if SERVER then
	AddCSLuaFile("scp_radio/cl_options.lua")
	AddCSLuaFile("scp_radio/cl_core.lua")
	include("scp_radio/sv_core.lua")
	include("scp_radio/sv_jammer.lua")
else
	include("scp_radio/cl_options.lua")
	include("scp_radio/cl_core.lua")
end

