-- oink.industries
-- lua source: addons/ld_docs/lua/autorun/ld_docs_init.lua
-- LD_Docs · init (loads before ld_netui alphabetically)
-- Depend: addons/ld_netui · .cursor/DESIGN_NET.md
LD_Docs = LD_Docs or {}

local root = "ld_docs"

local SHARED = {
	"shared/sh_schema.lua",
	"shared/sh_registry.lua",
	"shared/sh_workflow.lua",
	"shared/sh_clearance.lua",
	"shared/sh_net.lua",
}

local CLIENT_FILES = {
	"client/cl_cache.lua",
	"client/cl_image.lua",
	"client/cl_rich.lua",
	"client/cl_render.lua",
	"client/cl_editor.lua",
}

local SERVER_FILES = {
	"server/sv_store.lua",
}

for _, f in ipairs(SHARED) do
	local path = root .. "/" .. f
	if SERVER then AddCSLuaFile(path) end
	include(path)
end

if LD_Docs.RegisterBuiltinKinds then
	LD_Docs.RegisterBuiltinKinds()
end

if SERVER then
	for _, f in ipairs(CLIENT_FILES) do
		AddCSLuaFile(root .. "/" .. f)
	end
	for _, f in ipairs(SERVER_FILES) do
		include(root .. "/" .. f)
	end
end

if CLIENT then
	--[[
	Boot client apres ld_netui (ordre alpha: ld_docs < ld_netui).
	Re-include OK (lua_refresh) — evite cl_image manquant si flag sticky.
	]]
	local function loadClient()
		if not LDNet then return false end
		for _, f in ipairs(CLIENT_FILES) do
			include(root .. "/" .. f)
		end
		LD_Docs._clientsLoaded = true
		return true
	end

	--[[
	ld_docs charge avant ld_netui (ordre alpha). Le 1er boot echoue toujours
	pendant l'autorun — ne pas ErrorNoHalt ici (HUD one-shot au join).
	]]
	if loadClient() then return end

	hook.Add("InitPostEntity", "LD_Docs.Boot", function()
		if loadClient() then
			hook.Remove("InitPostEntity", "LD_Docs.Boot")
			return
		end
		if not LD_Docs._warnedMissing then
			LD_Docs._warnedMissing = true
			ErrorNoHalt("[ld_docs] LDNet missing - enable addon ld_netui.\n")
		end
	end)
	timer.Simple(0, function()
		if loadClient() then
			hook.Remove("InitPostEntity", "LD_Docs.Boot")
		end
	end)
end

