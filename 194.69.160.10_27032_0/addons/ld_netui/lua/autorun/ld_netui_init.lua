-- oink.industries
-- lua source: addons/ld_netui/lua/autorun/ld_netui_init.lua
-- LDNet · kit UI intranet A.R.O.S. · .cursor/DESIGN_NET.md
-- Namespace: LDNet · fonts: LDN.* · commande demo: ldnet (showcase)
LDNet = LDNet or {}

local root = "ld_netui"

if SERVER then
	AddCSLuaFile(root .. "/client/cl_theme.lua")
	AddCSLuaFile(root .. "/client/cl_fonts.lua")
	AddCSLuaFile(root .. "/client/cl_components.lua")
	AddCSLuaFile(root .. "/client/cl_home.lua")
	AddCSLuaFile(root .. "/client/cl_layout.lua")
	AddCSLuaFile(root .. "/client/cl_frame.lua")
end

if CLIENT then
	include(root .. "/client/cl_theme.lua")
	include(root .. "/client/cl_fonts.lua")
	include(root .. "/client/cl_components.lua")
	include(root .. "/client/cl_home.lua")
	include(root .. "/client/cl_layout.lua")
	include(root .. "/client/cl_frame.lua")
end

