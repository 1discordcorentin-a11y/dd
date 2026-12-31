-- oink.industries
-- lua source: lua/autorun/bspp_tenue_menu.lua
-- Tenue BSPP : page du menu Q et liste des modèles de joueur.
AddCSLuaFile()

local TITRE = "Sapeurs-Pompiers de Paris"
local NUMEROS = {"01", "02", "03", "04", "05", "06", "07", "08", "09", "11"}

local modeles = {}
for i, numero in ipairs(NUMEROS) do
	modeles[i] = "models/jim/bspp/sdf/male_" .. numero .. ".mdl"
	player_manager.AddValidModel(TITRE .. " " .. i, modeles[i])
end

if CLIENT then
	hook.Add("PopulatePropMenu", "bspp/tenue/menu-q", function()
		local contenu = {{type = "header", text = TITRE .. " (tenue, casque, grade : C > clic droit > Bodygroups)"}}
		for _, modele in ipairs(modeles) do
			contenu[#contenu + 1] = {type = "model", model = modele}
		end

		spawnmenu.AddPropCategory("bspp_tenue", TITRE, contenu, "icon16/user_red.png")
	end)
end

