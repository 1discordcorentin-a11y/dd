-- oink.industries
-- lua source: addons/ld_papers/lua/autorun/ld_papers_init.lua
-- LD_Papers · init (after ld_docs alphabetically)
-- Depend: addons/ld_netui · addons/ld_docs · .cursor/DESIGN_NET.md
LD_Papers = LD_Papers or {}

local root = "ld_papers"

local SHARED = {
	"shared/sh_config.lua",
	"shared/sh_register.lua",
}

local CLIENT_FILES = {
	"client/cl_menu.lua",
}

for _, f in ipairs(SHARED) do
	local path = root .. "/" .. f
	if SERVER then AddCSLuaFile(path) end
	include(path)
end

if SERVER then
	for _, f in ipairs(CLIENT_FILES) do
		AddCSLuaFile(root .. "/" .. f)
	end
end

if CLIENT then
	--[[
	Boot client apres ld_netui (ordre alpha: ld_papers < ld_netui).
	]]
	local function loadClient()
		if LD_Papers._clientsLoaded then return true end
		if not LDNet then return false end
		LD_Papers._clientsLoaded = true
		for _, f in ipairs(CLIENT_FILES) do
			include(root .. "/" .. f)
		end
		return true
	end

	if loadClient() then return end

	hook.Add("InitPostEntity", "LD_Papers.Boot", function()
		if loadClient() then
			hook.Remove("InitPostEntity", "LD_Papers.Boot")
			return
		end
		if not LD_Papers._warnedMissing then
			LD_Papers._warnedMissing = true
			ErrorNoHalt("[ld_papers] LDNet missing - enable addon ld_netui.\n")
		end
	end)
	timer.Simple(0, function()
		if loadClient() then
			hook.Remove("InitPostEntity", "LD_Papers.Boot")
		end
	end)
end

