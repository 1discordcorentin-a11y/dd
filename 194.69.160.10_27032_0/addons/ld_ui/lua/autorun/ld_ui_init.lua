-- oink.industries
-- lua source: addons/ld_ui/lua/autorun/ld_ui_init.lua
-- LDUI · kit partagé LockDown · .cursor/DESIGN.md
-- Namespace: LDUI · fonts globales: LD.* · commande démo: ldui (showcase)
LDUI = LDUI or {}

local root = "ld_ui"

if SERVER then
	AddCSLuaFile(root .. "/client/cl_theme.lua")
	AddCSLuaFile(root .. "/client/cl_fonts.lua")
	AddCSLuaFile(root .. "/client/cl_components.lua")
	AddCSLuaFile(root .. "/client/cl_frame.lua")
	AddCSLuaFile(root .. "/client/cl_profiler.lua")
end

if CLIENT then
	include(root .. "/client/cl_theme.lua")
	include(root .. "/client/cl_fonts.lua")
	include(root .. "/client/cl_components.lua")
	include(root .. "/client/cl_frame.lua")
	include(root .. "/client/cl_profiler.lua")
end

