-- oink.industries
-- lua source: addons/kvn_carte/lua/autorun/kvn_carte.lua





KvnCarte = KvnCarte or {}
KvnCarte.Version = "1.0.0"

local D = "kvn_carte/"
local SERVEUR = { "sv_carte.lua", "sv_gendarmerie.lua" }
local CLIENT = { "cl_textures_1.lua", "cl_textures_2.lua", "cl_textures_3.lua", "cl_modele.lua", "cl_fabrique.lua", "cl_gendarmerie.lua", "cl_main.lua", "cl_vue.lua" }

if SERVER then
	AddCSLuaFile(D .. "sh_config.lua")
	for _, f in ipairs(CLIENT) do AddCSLuaFile(D .. f) end
end

include(D .. "sh_config.lua")

if SERVER then
	for _, f in ipairs(SERVEUR) do include(D .. f) end
else
	for _, f in ipairs(CLIENT) do include(D .. f) end
end

MsgC(Color(34, 201, 190), "[Kaven Carte] ", Color(230, 240, 238), "version " .. KvnCarte.Version .. " chargée (" .. (SERVER and "serveur" or "client") .. ")\n")

