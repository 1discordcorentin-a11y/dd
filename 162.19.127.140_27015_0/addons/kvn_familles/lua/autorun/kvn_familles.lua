-- oink.industries
-- lua source: addons/kvn_familles/lua/autorun/kvn_familles.lua













KvnFamilles = KvnFamilles or {}
KvnFamilles.Version = "1.0.0"

local D = "kvn_familles/"

local PARTAGES = { "sh_config.lua", "sh_familles.lua" }
local SERVEUR = { "sv_donnees.lua", "sv_gestion.lua" }
local CLIENT = { "cl_famille.lua", "cl_scene3d.lua", "cl_page_accueil.lua", "cl_page_membres.lua" }

if SERVER then
	for _, f in ipairs(PARTAGES) do AddCSLuaFile(D .. f) end
	for _, f in ipairs(CLIENT) do AddCSLuaFile(D .. f) end
end

local function charger()
	hook.Remove("PostGamemodeLoaded", "KvnFamilles_Charger")
	local G = KvnGangs
	if not (G and G.Orga and G.Envoyer and G.Recevoir) then
		MsgC(Color(240, 106, 90), "[Kaven Familles] ", Color(230, 240, 238), "kvn_gangs absent : rien n'est chargé\n")
		return
	end
	for _, f in ipairs(PARTAGES) do include(D .. f) end
	if SERVER then
		for _, f in ipairs(SERVEUR) do include(D .. f) end
	else
		for _, f in ipairs(CLIENT) do include(D .. f) end
	end
	if KvnFamilles.Brancher then KvnFamilles.Brancher() end
	MsgC(Color(240, 106, 90), "[Kaven Familles] ", Color(230, 240, 238), "version " .. KvnFamilles.Version
		.. " chargée (" .. (SERVER and "serveur" or "client") .. ")\n")
end

if GAMEMODE and KvnGangs and KvnGangs.Orga then
	charger()
else
	hook.Add("PostGamemodeLoaded", "KvnFamilles_Charger", function() charger() end)
end

