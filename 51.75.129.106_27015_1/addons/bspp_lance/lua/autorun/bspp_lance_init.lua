-- oink.industries
-- lua source: addons/bspp_lance/lua/autorun/bspp_lance_init.lua
BsppLance = BsppLance or {}

local SHARED_FILES = {"sh_config", "sh_camions", "sh_outils"}
local SERVER_FILES = {"sv_bornes", "sv_donnees", "sv_actions", "sv_jet", "sv_extincteur"}
local CLIENT_FILES = {"cl_theme", "cl_sons", "cl_maillage", "cl_tuyau", "cl_mains", "cl_jet", "cl_panneau", "cl_extincteur", "cl_hud", "cl_menu"}

for _, name in ipairs(SHARED_FILES) do
	local path = "bspp_lance/" .. name .. ".lua"

	if SERVER then AddCSLuaFile(path) end
	include(path)
end

for _, name in ipairs(CLIENT_FILES) do
	local path = "bspp_lance/" .. name .. ".lua"

	if SERVER then AddCSLuaFile(path) else include(path) end
end

if SERVER then
	for _, name in ipairs(file.Find("bspp_lance/modeles/*.lua", "LUA")) do
		AddCSLuaFile("bspp_lance/modeles/" .. name)
	end

	for _, name in ipairs(SERVER_FILES) do
		include("bspp_lance/" .. name .. ".lua")
	end
end

