-- oink.industries
-- lua source: addons/ld_3descape/lua/autorun/ld_3descape_init.lua
-- LD 3D Escape · menu Escape monde · dépend addons/ld_ui · .cursor/DESIGN.md
LD_3DEscape = LD_3DEscape or {}

local root = "ld_3descape"

if SERVER then
	AddCSLuaFile(root .. "/shared/sh_config.lua")
	AddCSLuaFile(root .. "/client/cl_menu.lua")
end

include(root .. "/shared/sh_config.lua")

if CLIENT then
	include(root .. "/client/cl_menu.lua")
end

