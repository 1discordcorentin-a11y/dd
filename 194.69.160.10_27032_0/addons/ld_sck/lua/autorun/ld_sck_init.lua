-- oink.industries
-- lua source: addons/ld_sck/lua/autorun/ld_sck_init.lua
-- LD SCK Pose · editeur gizmo V/W elements · depend ld_ui
LDSck = LDSck or {}

local root = "ld_sck"

if SERVER then
	AddCSLuaFile(root .. "/shared/sh_config.lua")
	AddCSLuaFile(root .. "/client/cl_math.lua")
	AddCSLuaFile(root .. "/client/cl_gizmo.lua")
	AddCSLuaFile(root .. "/client/cl_editor.lua")
end

include(root .. "/shared/sh_config.lua")

if CLIENT then
	local function boot()
		if LDSck._booted then return end
		if not LDUI then
			ErrorNoHalt("[ld_sck] LDUI missing - enable addon ld_ui.\n")
			return
		end
		LDSck._booted = true
		include(root .. "/client/cl_math.lua")
		include(root .. "/client/cl_gizmo.lua")
		include(root .. "/client/cl_editor.lua")
	end

	if LDUI then
		boot()
	else
		hook.Add("InitPostEntity", "LDSck.Boot", boot)
		timer.Simple(0, boot)
	end
end

