-- oink.industries
-- lua source: addons/kvn_tpe/lua/autorun/kvn_tpe.lua


















KvnTPE = KvnTPE or {}
KvnTPE.Version = "1.0.0"

local PARTAGE = { "kvn_tpe/sh_config.lua" }
local JOUEUR = { "kvn_tpe/cl_style.lua", "kvn_tpe/cl_tpe.lua", "kvn_tpe/cl_fenetres.lua" }
local SERVEUR = { "kvn_tpe/sv_base.lua", "kvn_tpe/sv_banque.lua", "kvn_tpe/sv_tpe.lua" }

if SERVER then
	for _, f in ipairs(PARTAGE) do AddCSLuaFile(f) include(f) end
	for _, f in ipairs(JOUEUR) do AddCSLuaFile(f) end
	for _, f in ipairs(SERVEUR) do include(f) end
else
	for _, f in ipairs(PARTAGE) do include(f) end
	for _, f in ipairs(JOUEUR) do include(f) end
end

