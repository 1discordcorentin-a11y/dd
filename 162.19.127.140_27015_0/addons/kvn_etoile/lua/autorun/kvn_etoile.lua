-- oink.industries
-- lua source: addons/kvn_etoile/lua/autorun/kvn_etoile.lua







KvnEtoile = KvnEtoile or {}

local DOSSIER = "kvn_etoile/"

local PARTAGES = { "sh_config.lua", "sh_lieux.lua", "sh_lieux_provisoire.lua", "sh_textes.lua", "sh_voix.lua", "sh_etat.lua",
	"sh_entites.lua", "sh_mouvement.lua", "sh_page.lua" }
local SERVEUR = { "sv_reseau.lua", "sv_coffre.lua", "sv_monde.lua", "sv_interactions.lua", "sv_casse.lua",
	"sv_equipe.lua", "sv_butin.lua", "sv_police.lua", "sv_helico.lua", "sv_admin.lua" }
local CLIENT = { "cl_reseau.lua", "cl_dessin.lua", "cl_sons.lua", "cl_hud.lua", "cl_casino.lua", "cl_cinema.lua",
	"cl_ecrans.lua", "cl_equipe.lua", "cl_cerveau.lua", "cl_negociation.lua", "cl_porte.lua", "cl_page.lua", "cl_garde.lua" }

local function existe(nom) return file.Exists(DOSSIER .. nom, "LUA") end

for _, nom in ipairs(PARTAGES) do
	if existe(nom) then
		if SERVER then AddCSLuaFile(DOSSIER .. nom) end
		include(DOSSIER .. nom)
	end




	if nom == "sh_lieux_provisoire.lua" and KvnEtoile.Lieux and KvnEtoile.Lieux.provisoire
		and not (KvnEtoile.Config and KvnEtoile.Config.Provisoire) then
		MsgN("[KAVEN] Étoile : casse coupé, la carte n'a pas le sous-sol (révision "
			.. tostring(game.GetMapVersion and game.GetMapVersion() or "?") .. ")")
		return
	end
end

if SERVER then
	for _, nom in ipairs(CLIENT) do
		if existe(nom) then AddCSLuaFile(DOSSIER .. nom) end
	end


	local n = 1
	while existe("cl_web_" .. n .. ".lua") do
		AddCSLuaFile(DOSSIER .. "cl_web_" .. n .. ".lua")
		n = n + 1
	end
	for _, nom in ipairs(SERVEUR) do
		if existe(nom) then include(DOSSIER .. nom) end
	end
else
	for _, nom in ipairs(CLIENT) do
		if existe(nom) then include(DOSSIER .. nom) end
	end
end

