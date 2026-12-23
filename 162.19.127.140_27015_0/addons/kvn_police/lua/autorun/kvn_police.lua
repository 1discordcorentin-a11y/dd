-- oink.industries
-- lua source: addons/kvn_police/lua/autorun/kvn_police.lua








KvnPolice = KvnPolice or {}
KvnPolice.Version = "2.0.0"

local D = "kvn_police/"


local PARTAGES = { "sh_config.lua", "sh_reseau.lua", "sh_outils.lua" }


local SERVEUR = {
	"sv_donnees.lua", "sv_service.lua", "sv_carriere.lua", "sv_equipement.lua", "sv_radio.lua", "sv_appels.lua",
	"sv_alertes.lua", "sv_prison.lua", "sv_infirmier.lua", "sv_ordinateur.lua", "sv_placement.lua", "sv_admin.lua",
}






local CLIENT_PREMIERS = { "cl_polices.lua", "cl_dessin.lua" }
local CLIENT_DERNIERS = { "cl_correctifs.lua" }


local function estMorceauWeb(f)
	return string.match(f, "^cl_web_.+_%d+%.lua$") ~= nil
end

local function estImages(f)
	return string.match(f, "^cl_images_%d+%.lua$") ~= nil
end

local function liste(motif)
	local t = file.Find(D .. motif, "LUA") or {}
	table.sort(t)
	return t
end

local function partages()
	local l, vus = {}, {}
	for _, f in ipairs(PARTAGES) do
		l[#l + 1] = f
		vus[f] = true
	end
	for _, f in ipairs(liste("sh_*.lua")) do
		if not vus[f] then l[#l + 1] = f end
	end
	return l
end

local LISTE_PARTAGES = partages()



local DEMOS = D .. "outils/cl_demos.lua"

if SERVER then
	for _, f in ipairs(LISTE_PARTAGES) do AddCSLuaFile(D .. f) end
	for _, f in ipairs(liste("cl_*.lua")) do AddCSLuaFile(D .. f) end
	if file.Exists(DEMOS, "LUA") then AddCSLuaFile(DEMOS) end
end

for _, f in ipairs(LISTE_PARTAGES) do include(D .. f) end

if SERVER then
	local faits = {}
	for _, f in ipairs(SERVEUR) do
		if file.Exists(D .. f, "LUA") then include(D .. f) end
		faits[f] = true
	end
	for _, f in ipairs(liste("sv_*.lua")) do
		if not faits[f] then include(D .. f) end
	end
else
	local faits = {}
	local function charger(f)
		if faits[f] or not file.Exists(D .. f, "LUA") then return end
		faits[f] = true
		include(D .. f)
	end
	for _, f in ipairs(CLIENT_PREMIERS) do charger(f) end

	for _, f in ipairs(liste("cl_images_*.lua")) do
		if estImages(f) then charger(f) end
	end
	local derniers = {}
	for _, f in ipairs(CLIENT_DERNIERS) do derniers[f] = true end
	for _, f in ipairs(liste("cl_*.lua")) do
		if not estMorceauWeb(f) and not derniers[f] then charger(f) end
	end
	for _, f in ipairs(CLIENT_DERNIERS) do charger(f) end
	if file.Exists(DEMOS, "LUA") then include(DEMOS) end
end

MsgC(Color(78, 168, 240), "[Kaven Gendarmerie] ", Color(230, 240, 238), "version " .. KvnPolice.Version .. " chargée (" .. (SERVER and "serveur" or "client") .. ")\n")

