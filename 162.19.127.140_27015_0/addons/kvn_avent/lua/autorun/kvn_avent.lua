-- oink.industries
-- lua source: addons/kvn_avent/lua/autorun/kvn_avent.lua



KvnAvent = KvnAvent or {}

local DOSSIER = "kvn_avent/"

if SERVER then
	AddCSLuaFile(DOSSIER .. "sh_config.lua")
	AddCSLuaFile(DOSSIER .. "cl_avent.lua")
	for _, f in ipairs(file.Find(DOSSIER .. "cl_web_*.lua", "LUA")) do AddCSLuaFile(DOSSIER .. f) end
	for _, f in ipairs(file.Find(DOSSIER .. "cl_images_*.lua", "LUA")) do AddCSLuaFile(DOSSIER .. f) end
	include(DOSSIER .. "sh_config.lua")
	include(DOSSIER .. "sv_recompenses.lua")
	include(DOSSIER .. "sv_avent.lua")
else
	include(DOSSIER .. "sh_config.lua")

	KvnAvent.Web, KvnAvent.Images = {}, {}
	local web = file.Find(DOSSIER .. "cl_web_*.lua", "LUA")
	table.sort(web)
	for _, f in ipairs(web) do include(DOSSIER .. f) end
	for _, f in ipairs(file.Find(DOSSIER .. "cl_images_*.lua", "LUA")) do include(DOSSIER .. f) end
	include(DOSSIER .. "cl_avent.lua")
end

