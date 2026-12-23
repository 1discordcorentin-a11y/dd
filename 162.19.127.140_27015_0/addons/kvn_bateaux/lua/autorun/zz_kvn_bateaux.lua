-- oink.industries
-- lua source: addons/kvn_bateaux/lua/autorun/zz_kvn_bateaux.lua












KvnBateaux = KvnBateaux or {}

local D = "kvn_bateaux/"
local PARTAGES = { "sh_config.lua", "sh_rcd.lua" }
local SERVEUR = { "sv_rcd.lua", "sv_glide.lua", "sv_port.lua", "sv_correctifs.lua", "sv_police.lua" }
local CLIENT = { "cl_menu.lua", "cl_hud.lua" }

if SERVER then
	for _, f in ipairs(PARTAGES) do AddCSLuaFile(D .. f) end
	for _, f in ipairs(CLIENT) do AddCSLuaFile(D .. f) end
end

for _, f in ipairs(PARTAGES) do include(D .. f) end

if SERVER then
	for _, f in ipairs(SERVEUR) do include(D .. f) end
else
	for _, f in ipairs(CLIENT) do include(D .. f) end
end

MsgC(Color(34, 201, 190), "[Kaven Bateaux] ", Color(230, 240, 238),
	"version " .. KvnBateaux.Version .. " chargée (" .. (SERVER and "serveur" or "client") .. ")"
	.. (Glide and "" or ", Glide absent : aucun bateau ne sortira") .. ".\n")

