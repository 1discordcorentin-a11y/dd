-- oink.industries
-- lua source: addons/ld_netui_demo/lua/autorun/ld_netui_demo_init.lua
-- LDNet kit demo · commande ldnet · depend addons/ld_netui · .cursor/DESIGN_NET.md
LD_NetDemo = LD_NetDemo or {}

local root = "ld_netui_demo"

if SERVER then
	AddCSLuaFile(root .. "/shared/sh_config.lua")
	AddCSLuaFile(root .. "/client/cl_pages.lua")
	AddCSLuaFile(root .. "/client/cl_menu.lua")
end

include(root .. "/shared/sh_config.lua")

if CLIENT then
	--[[
	Charge pages puis menu. Re-include OK (lua_refresh) — pas de garde _clientBooted
	qui bloquait cl_pages apres un premier boot sans ce fichier.
	]]
	local function loadClient()
		if not LDNet then return false end
		include(root .. "/client/cl_pages.lua")
		include(root .. "/client/cl_menu.lua")
		return true
	end

	if loadClient() then return end

	hook.Add("InitPostEntity", "LD_NetDemo.Boot", function()
		if loadClient() then
			hook.Remove("InitPostEntity", "LD_NetDemo.Boot")
			return
		end
		if not LD_NetDemo._warnedMissing then
			LD_NetDemo._warnedMissing = true
			ErrorNoHalt("[ld_netui_demo] LDNet missing - enable addon ld_netui.\n")
		end
	end)
	timer.Simple(0, function()
		if loadClient() then
			hook.Remove("InitPostEntity", "LD_NetDemo.Boot")
		end
	end)
end

