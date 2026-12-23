-- oink.industries
-- lua source: addons/kvn_cosmetiques/lua/autorun/kvn_cosmetiques.lua








KvnCosm = KvnCosm or {}
KvnCosm.Version = "1.0.0"

local D = "kvn_cosmetiques/"




local SOCLE = { sh = { "sh_config.lua" }, sv = { "sv_cosmetiques.lua" }, cl = { "cl_cosmetiques.lua", "cl_peau.lua" } }
local function fichiers(genre)
	local liste = file.Find(D .. genre .. "_*.lua", "LUA")
	table.sort(liste)
	local socle = SOCLE[genre]
	for k = #socle, 1, -1 do
		for i, f in ipairs(liste) do
			if f == socle[k] then table.remove(liste, i) table.insert(liste, 1, f) break end
		end
	end
	return liste
end

local partages = fichiers("sh")

if SERVER then
	for _, f in ipairs(partages) do AddCSLuaFile(D .. f) end
	for _, f in ipairs(fichiers("cl")) do AddCSLuaFile(D .. f) end
end

for _, f in ipairs(partages) do include(D .. f) end

if SERVER then
	for _, f in ipairs(fichiers("sv")) do include(D .. f) end
else
	for _, f in ipairs(fichiers("cl")) do include(D .. f) end
end

