-- oink.industries
-- lua source: addons/ld_menu_idle/lua/autorun/ld_menu_idle_init.lua
-- LD Menu Idle · AFK overlays when menus / Esc are open (no player animation)
LD_MenuIdle = LD_MenuIdle or {}

-- Purge leftover hooks / timers from older anim builds (pose, gesture, freeze)
do
	local hooks = {
		{"Think", "LD.MenuIdle.Pose"},
		{"EntityRemoved", "LD.MenuIdle.Pose"},
		{"CalcMainActivity", "LD.MenuIdle"},
		{"UpdateAnimation", "LD.MenuIdle"},
		{"SetupMove", "LD.MenuIdle"},
		{"DoAnimationEvent", "LD.MenuIdle"},
	}
	for i = 1, #hooks do
		hook.Remove(hooks[i][1], hooks[i][2])
	end
	timer.Remove("LD.MenuIdle.AnimFallback")
end

local root = "ld_menu_idle"

if SERVER then
	AddCSLuaFile(root .. "/shared/sh_config.lua")
	AddCSLuaFile(root .. "/shared/sh_state.lua")
	AddCSLuaFile(root .. "/client/cl_idle.lua")
end

include(root .. "/shared/sh_config.lua")
include(root .. "/shared/sh_state.lua")

if SERVER then
	include(root .. "/server/sv_idle.lua")
end

if CLIENT then
	include(root .. "/client/cl_idle.lua")
end

