-- oink.industries
-- lua source: addons/kvn_entreprises/lua/autorun/kvn_entreprises.lua
















KvnEntreprises = KvnEntreprises or {}
local E = KvnEntreprises

local DOSSIER = "kvn_entreprises/"


local PARTAGES = { "sh_config.lua", "sh_noyau.lua", "sh_domaines.lua", "sh_config_tenues.lua" }
PARTAGES[#PARTAGES + 1] = "sh_config_vehicules.lua"
local SERVEUR = {
	"sv_donnees.lua", "sv_etat.lua", "sv_progression.lua", "sv_argent.lua", "sv_materiel.lua", "sv_employes.lua",
	"sv_quetes.lua", "sv_classements.lua", "sv_missions.lua", "sv_moteur.lua", "sv_net.lua",
	"sv_remboursement_kc.lua", "sv_admin.lua",
}

local DEJA = { ["sh_config_monde.lua"] = true }

local function numero(f) return tonumber(string.match(f, "(%d+)%.lua$")) or 0 end
local function trier(liste)
	table.sort(liste, function(a, b)
		local pa, pb = string.gsub(a, "_?%d+%.lua$", ""), string.gsub(b, "_?%d+%.lua$", "")
		if pa ~= pb then return a < b end
		return numero(a) < numero(b)
	end)
	return liste
end


local function fichiers(dossier, prefixe, premiers)
	local trouves = file.Find(dossier .. prefixe .. "*.lua", "LUA") or {}
	local present, out, vus = {}, {}, {}
	for _, f in ipairs(trouves) do present[f] = true end
	for _, f in ipairs(premiers or {}) do
		if present[f] then out[#out + 1] = f; vus[f] = true end
	end
	local reste = {}
	for _, f in ipairs(trouves) do
		if not vus[f] and not DEJA[f] then reste[#reste + 1] = f end
	end
	for _, f in ipairs(trier(reste)) do out[#out + 1] = f end
	return out
end



local function domaines()
	local vus, l = {}, {}
	for _, d in ipairs(E.Config and E.Config.Ordre or {}) do
		if not vus[d] then vus[d] = true; l[#l + 1] = d end
	end
	local _, dossiers = file.Find(DOSSIER .. "domaines/*", "LUA")
	local plus = {}
	for _, d in ipairs(dossiers or {}) do
		if not vus[d] then vus[d] = true; plus[#plus + 1] = d end
	end
	table.sort(plus)
	for _, d in ipairs(plus) do l[#l + 1] = d end
	return l
end

local function charger(chemin, envoyer, executer)
	if SERVER and envoyer then AddCSLuaFile(chemin) end
	if executer then include(chemin) end
end


for _, f in ipairs(fichiers(DOSSIER, "sh_", PARTAGES)) do charger(DOSSIER .. f, true, true) end
for _, d in ipairs(domaines()) do
	local dd = DOSSIER .. "domaines/" .. d .. "/"
	for _, f in ipairs(fichiers(dd, "sh_")) do charger(dd .. f, true, true) end
end


for _, f in ipairs(fichiers(DOSSIER, "cl_", { "cl_net.lua" })) do charger(DOSSIER .. f, true, CLIENT) end
for _, d in ipairs(domaines()) do
	local dd = DOSSIER .. "domaines/" .. d .. "/"
	for _, f in ipairs(fichiers(dd, "cl_")) do charger(dd .. f, true, CLIENT) end
end


if SERVER then
	for _, f in ipairs(fichiers(DOSSIER, "sv_", SERVEUR)) do include(DOSSIER .. f) end
	for _, d in ipairs(domaines()) do
		local dd = DOSSIER .. "domaines/" .. d .. "/"
		for _, f in ipairs(fichiers(dd, "sv_")) do include(dd .. f) end
	end
	if E.Donnees and E.Donnees.Migrer then E.Donnees.Migrer() end
	if E.Demarrer then E.Demarrer() end
end

MsgC(Color(34, 201, 190), "[Entreprises] ", Color(230, 240, 238),
	string.format("version %s chargée (%s), %d domaine(s)\n", tostring(E.Version), SERVER and "serveur" or "joueur",
		table.Count(E.Domaines or {})))

