-- oink.industries
-- lua source: addons/ld_armurerie/lua/autorun/ld_armurerie_init.lua
-- LockDown Armurerie - bootstrap
-- Config JSON : data/ld_armurerie/config.json (cree au premier demarrage)
LDArmory = LDArmory or {}

local root = "ld_armurerie"

local CLIENT_FILES = {
	"/client/cl_armurerie.lua",
	"/client/cl_boutique.lua",
	"/client/cl_shop.lua",
	"/client/cl_editor.lua",
	"/client/cl_lockpick.lua",
}

if SERVER then
	AddCSLuaFile(root .. "/sh_armurerie.lua")
	AddCSLuaFile(root .. "/sh_dump_models.lua") -- TEMP
	for _, path in ipairs(CLIENT_FILES) do AddCSLuaFile(root .. path) end
end

include(root .. "/sh_armurerie.lua")
include(root .. "/sh_dump_models.lua") -- TEMP: ld_armurerie_dump_models

if SERVER then
	include(root .. "/server/sv_db.lua")
	include(root .. "/server/sv_config.lua")
	include(root .. "/server/sv_armurerie.lua")
	include(root .. "/server/sv_inventory.lua")
end

if CLIENT then
	local function hasKit()
		return LDUI ~= nil and LDUI.C ~= nil and LDUI.Frame ~= nil
	end

	-- Autorun runs alphabetically: ld_armurerie_init loads before ld_ui_init.
	-- @return boolean true when the client files are loaded
	local function loadClient()
		if LDArmory._clientLoaded then return true end
		if not hasKit() then return false end
		LDArmory._clientLoaded = true
		for _, path in ipairs(CLIENT_FILES) do include(root .. path) end
		return true
	end

	if not loadClient() then
		hook.Add("Initialize", "LDArmory.LoadClient", loadClient)
		hook.Add("InitPostEntity", "LDArmory.LoadClient", function()
			if not loadClient() then
				MsgN("[LDArmory] ERREUR - addon ld_ui introuvable : interface armurerie non chargee")
			end
		end)
	end
end

