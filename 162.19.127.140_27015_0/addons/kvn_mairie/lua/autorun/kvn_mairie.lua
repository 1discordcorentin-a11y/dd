-- oink.industries
-- lua source: addons/kvn_mairie/lua/autorun/kvn_mairie.lua




KvnMairie = KvnMairie or {}
KvnMairie.Version = "1.0.0"

local D = "kvn_mairie/"
local SERVEUR = {
	"sv_donnees.lua", "sv_election.lua", "sv_regime.lua", "sv_tresor.lua", "sv_braquage.lua",
	"sv_garde.lua", "sv_ordinateur.lua", "sv_placement.lua",
}


local function estMorceauWeb(f)
	return string.match(f, "^cl_web_%d+%.lua$") ~= nil
end



local function partages()
	local liste = { "sh_config.lua" }
	local objets = file.Find(D .. "sh_objets_*.lua", "LUA")
	table.sort(objets)
	for _, f in ipairs(objets) do liste[#liste + 1] = f end
	liste[#liste + 1] = "sh_reseau.lua"
	liste[#liste + 1] = "sh_etat.lua"
	return liste
end

local PARTAGES = partages()

if SERVER then
	for _, f in ipairs(PARTAGES) do AddCSLuaFile(D .. f) end
	for _, f in ipairs(file.Find(D .. "cl_*.lua", "LUA")) do AddCSLuaFile(D .. f) end
end

for _, f in ipairs(PARTAGES) do include(D .. f) end

if SERVER then

	local faits = {}
	for _, f in ipairs(SERVEUR) do
		include(D .. f)
		faits[f] = true
	end
	local autres = file.Find(D .. "sv_*.lua", "LUA")
	table.sort(autres)
	for _, f in ipairs(autres) do
		if not faits[f] then include(D .. f) end
	end
else

	local tous = file.Find(D .. "cl_*.lua", "LUA")
	table.sort(tous)
	for _, f in ipairs(tous) do
		if not estMorceauWeb(f) then include(D .. f) end
	end
end

MsgC(Color(242, 181, 68), "[Kaven Mairie] ", Color(230, 240, 238), "version " .. KvnMairie.Version .. " chargée (" .. (SERVER and "serveur" or "client") .. ")\n")

