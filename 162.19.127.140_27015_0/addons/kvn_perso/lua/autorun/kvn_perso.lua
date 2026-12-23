-- oink.industries
-- lua source: addons/kvn_perso/lua/autorun/kvn_perso.lua





KvnPerso = KvnPerso or {}
KvnPerso.Version = "1.2.0"

local D = "kvn_perso/"
local PARTAGES = { "sh_config.lua", "sh_regles.lua" }
local CLIENT_FICHIERS = { "cl_scene.lua", "cl_carte.lua", "cl_interface.lua", "cl_dessin.lua", "cl_ecran.lua", "cl_perso.lua" }


local function images()
	local t = file.Find(D .. "cl_images_*.lua", "LUA") or {}
	table.sort(t, function(a, b) return (tonumber(string.match(a, "(%d+)")) or 0) < (tonumber(string.match(b, "(%d+)")) or 0) end)
	return t
end

if SERVER then
	for _, f in ipairs(PARTAGES) do AddCSLuaFile(D .. f) end
	for _, f in ipairs(images()) do AddCSLuaFile(D .. f) end
	for _, f in ipairs(CLIENT_FICHIERS) do AddCSLuaFile(D .. f) end
	for _, f in ipairs(PARTAGES) do include(D .. f) end
	include(D .. "sv_perso.lua")
else
	for _, f in ipairs(PARTAGES) do include(D .. f) end
	for _, f in ipairs(images()) do include(D .. f) end
	for _, f in ipairs(CLIENT_FICHIERS) do include(D .. f) end
end

MsgC(Color(34, 201, 190), "[Kaven Perso] ", Color(230, 240, 238), "version " .. KvnPerso.Version .. " chargée (" .. (SERVER and "serveur" or "client") .. ")\n")

