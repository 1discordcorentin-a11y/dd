-- oink.industries
-- lua source: addons/kvn_urssaf/lua/autorun/kvn_urssaf.lua




KvnUrssaf = KvnUrssaf or {}
KvnUrssaf.Version = "1.0.0"

local D = "kvn_urssaf/"


local SERVEUR = {
	"sv_donnees.lua", "sv_mairie.lua", "sv_comptes.lua", "sv_carriere.lua", "sv_dossiers.lua",
	"sv_scelles.lua", "sv_controle.lua", "sv_kaven_capital.lua",
}


local function estMorceauWeb(f)
	return string.match(f, "^cl_web_%d+%.lua$") ~= nil
end


local function partages()
	local liste = { "sh_config.lua" }
	local objets = file.Find(D .. "sh_objets_*.lua", "LUA") or {}
	table.sort(objets)
	for _, f in ipairs(objets) do liste[#liste + 1] = f end
	liste[#liste + 1] = "sh_reseau.lua"
	return liste
end

local PARTAGES = partages()

if SERVER then
	for _, f in ipairs(PARTAGES) do AddCSLuaFile(D .. f) end
	for _, f in ipairs(file.Find(D .. "cl_*.lua", "LUA") or {}) do AddCSLuaFile(D .. f) end
end

for _, f in ipairs(PARTAGES) do include(D .. f) end

if SERVER then
	local faits = {}
	for _, f in ipairs(SERVEUR) do
		include(D .. f)
		faits[f] = true
	end
	local autres = file.Find(D .. "sv_*.lua", "LUA") or {}
	table.sort(autres)
	for _, f in ipairs(autres) do
		if not faits[f] then include(D .. f) end
	end
else
	local tous = file.Find(D .. "cl_*.lua", "LUA") or {}
	table.sort(tous)
	for _, f in ipairs(tous) do
		if not estMorceauWeb(f) then include(D .. f) end
	end
end

MsgC(Color(242, 181, 68), "[Kaven URSSAF] ", Color(230, 240, 238), "version " .. KvnUrssaf.Version .. " chargée (" .. (SERVER and "serveur" or "client") .. ")\n")

