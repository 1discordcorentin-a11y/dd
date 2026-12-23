-- oink.industries
-- lua source: addons/kvn_combat/lua/autorun/kvn_combat.lua



KvnCombat = KvnCombat or {}

local D = "kvn_combat/"
local PARTAGES = { "sh_config.lua", "sh_reseau.lua", "sh_outils.lua", "sh_ring.lua", "sh_armes.lua" }
local SERVEUR = { "sv_donnees.lua", "sv_paris.lua", "sv_ring.lua", "sv_combat.lua", "sv_metier.lua", "sv_telephone.lua" }
local PREMIER_CLIENT = "cl_etat.lua"


local function estMorceau(f) return string.match(f, "^cl_web_.+_%d+%.lua$") ~= nil end

if SERVER then
	for _, f in ipairs(PARTAGES) do AddCSLuaFile(D .. f) end
	for _, f in ipairs(file.Find(D .. "cl_*.lua", "LUA")) do AddCSLuaFile(D .. f) end
end

for _, f in ipairs(PARTAGES) do
	if file.Exists(D .. f, "LUA") then include(D .. f) end
end

if SERVER then
	for _, f in ipairs(SERVEUR) do
		if file.Exists(D .. f, "LUA") then include(D .. f) end
	end
else
	if file.Exists(D .. PREMIER_CLIENT, "LUA") then include(D .. PREMIER_CLIENT) end
	local autres = file.Find(D .. "cl_*.lua", "LUA")
	table.sort(autres)
	for _, f in ipairs(autres) do
		if f ~= PREMIER_CLIENT and not estMorceau(f) then include(D .. f) end
	end
end

