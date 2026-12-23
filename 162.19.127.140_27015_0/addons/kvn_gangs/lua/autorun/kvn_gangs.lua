-- oink.industries
-- lua source: addons/kvn_gangs/lua/autorun/kvn_gangs.lua







KvnGangs = KvnGangs or {}
KvnGangs.Version = "1.0.0"

local D = "kvn_gangs/"


local PARTAGES = { "sh_config.lua", "sh_outils.lua", "sh_reseau.lua", "sh_orgas.lua" }


local SERVEUR = { "sv_donnees.lua", "sv_orgas.lua", "sv_guerres.lua", "sv_lieux.lua", "sv_casses.lua",
	"sv_tablette.lua", "sv_staff.lua" }



local CLIENT_D = { "cl_dessin.lua", "cl_etat.lua", "cl_tablette.lua" }

local function liste(motif)
	local t = file.Find(D .. motif, "LUA") or {}
	table.sort(t)
	return t
end

local function ordonner(premiers, motif, exclure)
	local l, vus = {}, {}
	for _, f in ipairs(premiers) do
		if file.Exists(D .. f, "LUA") then l[#l + 1] = f end
		vus[f] = true
	end
	for _, f in ipairs(liste(motif)) do
		if not vus[f] and not (exclure and exclure(f)) then l[#l + 1] = f end
	end
	return l
end

local function estImage(f) return string.match(f, "^cl_images_%d+%.lua$") ~= nil end

local LISTE_PARTAGES = ordonner(PARTAGES, "sh_*.lua")

if SERVER then
	for _, f in ipairs(LISTE_PARTAGES) do AddCSLuaFile(D .. f) end
	for _, f in ipairs(liste("cl_*.lua")) do AddCSLuaFile(D .. f) end
end

for _, f in ipairs(LISTE_PARTAGES) do include(D .. f) end

if SERVER then
	for _, f in ipairs(ordonner(SERVEUR, "sv_*.lua")) do include(D .. f) end
else

	include(D .. "cl_dessin.lua")
	local morceaux = {}
	for _, f in ipairs(liste("cl_images_*.lua")) do
		local n = tonumber(string.match(f, "^cl_images_(%d+)%.lua$"))
		if n then morceaux[#morceaux + 1] = { n = n, f = f } end
	end
	table.sort(morceaux, function(a, b) return a.n < b.n end)
	for _, m in ipairs(morceaux) do include(D .. m.f) end
	for _, f in ipairs(ordonner(CLIENT_D, "cl_*.lua", estImage)) do
		if f ~= "cl_dessin.lua" then include(D .. f) end
	end
end

MsgC(Color(240, 106, 90), "[Kaven Gangs] ", Color(230, 240, 238), "version " .. KvnGangs.Version .. " chargée (" .. (SERVER and "serveur" or "client") .. ")\n")

